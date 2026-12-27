module advisor_population_windows

require population_graphs

enum Graph {
    history
    census
    society
}

let GRAPH_COUNT = 3
let HOUSE_LEVELS = 20
let CENSUS_AGES = 100
let INFO_WIDTH = 512

struct HistoryRange {
    months : int
    bar : int
}

function history_range(recorded : int) : HistoryRange {
    return (
        recorded <= 20 ? HistoryRange(months = 20, bar = 0)
        : recorded <= 40 ? HistoryRange(months = 40, bar = 1)
        : recorded <= 100 ? HistoryRange(months = 100, bar = 2)
        : recorded <= 200 ? HistoryRange(months = 200, bar = 3)
        : HistoryRange(months = 400, bar = 3)
    )
}

[window(kind=advisor_window)]
struct AdvisorPopulationWindow : AdvisorWindow {
    graph : int
    lines : string[4]

    function config(var ui : WindowParams) {
        ui {
            self.add_advisor(ui, Advisor.population, 5, "message_overseer_granaries")

            Label title {
                pos = (60, 17)
                font = Font.large_black_on_light
            }

            Image bgimage {
                pos = (56, 60)
                pack = Pack.unloaded
                id = 21
                offset = 14
            }

            Label population {
                pos = (450, 25)
                font = Font.normal_black_on_dark
            }

            TextCenter housing {
                pos = (545, 315)
                text = loc("#TR_HEADER_HOUSING")
                font = Font.normal_black_on_dark
            }

            ImageButton housing_button {
                pos = (545, 260)
                pack = Pack.general
                id = 29
                composite = true
                border = 3
                tooltip = loc(68, 106)
            }

            self.add_preview(ui, "top", "next_graph", 44)
            self.add_preview(ui, "bot", "prev_graph", 144)

            Label big_text {
                pos = (60, 44)
                font = Font.normal_black_on_dark
            }

            Label big_graph_tx {
                pos = (65, 65)
                size = GRAPH_AREA
                ondraw_event = "draw_graph"
            }

            ScrollableList info_lines_list {
                pos = (48, 336)
                size = (34, 5)
                view_items = 4
                buttons_size_y = 18
                buttons_margin_x = 0
                buttons_margin_y = 4
                text_padding_x = 0
                text_padding_y = 0
                onrender_item = "on_row"
                onclick_event = "info_line_click"
            }

            HelpButton button_help {}
        }
    }

    function add_preview(var ui : WindowParams; name, button : string; y : int) {
        ui {
            Text "{name}_text" {
                pos = (503, y)
                font = Font.normal_black_on_dark
            }

            Button "{button}" {
                pos = (503, y + 17)
                size = (104, 55)
                tooltip = loc(68, 106)
                ondraw_event = "draw_{button}"
            }
        }
    }

    function init() {
        super.init()
        w.population.text = "{loc("#TR_ADVISOR_TOTAL_POPULATION")} {city_population()}"
        self.show_graph(graph)
    }

    function show_graph(shown : int) {
        graph = shown
        w.title.text = loc(55, graph)
        w.big_text.text = loc(55, 6 + graph)
        w.top_text.text = loc(55, 3 + (graph + 1) % GRAPH_COUNT)
        w.bot_text.text = loc(55, 3 + (graph + 2) % GRAPH_COUNT)
        if (graph == int(Graph.census)) {
            self.show_census_info()
        } elif (graph == int(Graph.society)) {
            self.show_society_info()
        } else {
            self.show_history_info()
        }
        w.info_lines_list.clear_items()
        for (line, i in lines, count()) {
            w.info_lines_list.add_item(line, i)
        }
    }

    function on_housing_button() {
        show_advisor(Advisor.housing)
    }

    function on_next_graph() {
        self.show_graph((graph + 1) % GRAPH_COUNT)
    }

    function on_prev_graph() {
        self.show_graph((graph + 2) % GRAPH_COUNT)
    }

    function values_of(shown : int; months : int) : array<int> {
        var values : array<int>
        if (shown == int(Graph.census)) {
            for (age in 0..CENSUS_AGES) {
                values.push(city_population_at_age(age))
            }
        } elif (shown == int(Graph.society)) {
            for (level in 0..HOUSE_LEVELS) {
                values.push(city_population_at_level(level))
            }
        } else {
            for (month in 0..clamp(city_population_monthly_count(), 1, months)) {
                values.push(city_population_at_month(months, month))
            }
        }
        return <- values
    }

    function on_draw_next_graph() {
        self.draw_small(w.next_graph.pos, (graph + 1) % GRAPH_COUNT)
    }

    function on_draw_prev_graph() {
        self.draw_small(w.prev_graph.pos, (graph + 2) % GRAPH_COUNT)
    }

    function draw_small(pos : int2; shown : int) {
        var values <- self.values_of(shown, min(200, history_range(city_population_monthly_count()).months))
        if (shown == int(Graph.census)) {
            draw_census_preview(pos, values)
        } else {
            draw_preview(pos, values)
        }
        delete values
    }

    function on_draw_graph() {
        let pos = w.big_graph_tx.pos
        let history = history_range(city_population_monthly_count())
        var values <- self.values_of(graph, history.months)
        let scale = graph_scale(highest_of(values))
        draw_value_axis(pos, scale)
        if (graph == int(Graph.census)) {
            draw_index_axis(pos, 10, 10)
            draw_bars(pos, values, scale)
        } elif (graph == int(Graph.society)) {
            ui_draw_label(loc(55, 9), pos + int2(-17, 217), int(Font.small_plain))
            ui_draw_label(loc(55, 10), pos + int2(329, 217), int(Font.small_plain))
            draw_bars(pos, values, scale)
        } else {
            self.draw_history_dates(pos, history.months)
            if (history.months >= 200) {
                draw_bars(pos, values, scale, 2)
            } else {
                self.draw_history_bars(pos, values, scale, history.bar)
            }
        }
        delete values
    }

    function draw_history_bars(pos : int2; values : array<int>; scale : GraphScale; bar : int) {
        let bar_image = image_id(Pack.general, 157, bar)
        ui_set_clip_rectangle(pos, GRAPH_AREA)
        for (value, i in values, count()) {
            let height = bar_height(value, scale)
            if (height > 0) {
                let column = graph_column(i, length(values), GRAPH_AREA.x - 4)
                ui_draw_image(bar_image, pos + int2(2 + column.x + (column.width - 1) / 2, AXIS_HEIGHT - height))
            }
        }
        ui_reset_clip_rectangle()
    }

    function draw_history_dates(pos : int2; months : int) {
        let recorded = city_population_monthly_count()
        var start = int2(0, city().start_year)
        var last = int2(max(recorded, 1) % 12, max(recorded, 1) / 12 + start.y)
        if (recorded > months) {
            last = int2(city().month - 1, city().month > 0 ? city().year : city().year - 1)
            start = int2(11 - months % 12, last.y - months / 12)
        }
        ui_draw_label("{month_text(start.x)} {start.y}", pos + int2(-8, 212), int(Font.small_plain))
        ui_draw_label("{month_text(last.x)} {last.y}", pos + int2(337, 212), int(Font.small_plain))
    }

    function draw_row(row : ListRow) {
        let text = ui_text_ellipsize(lines[row.value], int(Font.normal_white_on_dark), INFO_WIDTH)
        ui_draw_image(image_id(Pack.general, 158, 0), row.pos + int2(8, 2))
        self.row_label(row, 35, text, Font.normal_white_on_dark, INFO_WIDTH)
    }

    function on_info_line_click(user_data : int) {
        let line = lines[user_data]
        if (ui_text_width(line, int(Font.normal_white_on_dark)) > INFO_WIDTH) {
            ui_dialog_show_ok(line, loc(55, graph))
        }
    }

    function show_census_info() {
        let people & = unsafe(population())
        lines[0] = "{loc("#TR_ADVISOR_AVERAGE_AGE")} {city_population_average_age()}"
        lines[1] = "{loc("#TR_ADVISOR_PERCENT_IN_WORKFORCE")} {percent(labor().available, people.current)}"
        lines[2] = "{loc("#TR_ADVISOR_BIRTHS_LAST_YEAR")} {people.yearly_births}"
        lines[3] = "{loc("#TR_ADVISOR_DEATHS_LAST_YEAR")} {people.yearly_deaths}"
    }

    function show_society_info() {
        let people & = unsafe(population())
        let houses = city_total_housing_buildings()
        let tax = houses > 0 ? city_taxes_estimated_income() / houses : 0
        lines[0] = "{loc("#TR_ADVISOR_HOUSING_PROSPERITY_RATING")} {ratings().prosperity_max}"
        lines[1] = "{loc("#TR_ADVISOR_PERCENTAGE_IN_MANORS")} {percent(people.in_manors, people.current)}"
        lines[2] = "{loc("#TR_ADVISOR_PERCENTAGE_IN_SHANTIES")} {percent(people.in_shanties, people.current)}"
        lines[3] = "{loc("#TR_ADVISOR_AVERAGE_TAX")} {tax}"
    }

    function show_history_info() {
        lines[0] = "{loc(55, 34)} {food_supply_percentage()} {loc(55, 35)} {loc(55, food_supply_text())}"
        lines[1] = granaries_text()
        lines[2] = "{loc(55, 16)} {city_resource_food_types_available_num()}"
        lines[3] = migration_text()
    }
}

function percent(part, total : int) : int {
    return total != 0 ? 100 * part / total : 0
}

function granaries_text() : string {
    if (kingdom_supplies_grain()) {
        return loc(55, 11)
    }
    let granaries = "{loc(8, 6)} {city_resource_operating_granaries()}"
    let months = city_resource_food_supply_months()
    if (months > 0) {
        return "{granaries}{loc(55, 12)} {loc(8, 4)} {months}"
    }
    let stored = city_resource_granary_total_stored()
    return "{granaries}{loc(55, stored > city_resource_food_needed_per_month() / 2 ? 13 : stored > 0 ? 15 : 14)}"
}

function migration_text() : string {
    let newcomers = city_migration_newcomers()
    if (newcomers >= 5) {
        return "{loc(55, 24)} {newcomers} {loc(55, 17)}"
    }
    if (city_migration_no_room_for_immigrants() != 0) {
        return "{loc(55, 24)} {loc(55, 19)}"
    }
    if (city_migration_percentage() < 80) {
        let causes = fixed_array(20, 21, 22, 23, 31, 32)
        let cause = city_migration_problems_cause()
        return cause >= 0 && cause < length(causes) ? "{loc(55, 25)} {loc(55, causes[cause])}" : loc(55, 25)
    }
    return "{loc(55, 24)}, {newcomers}{loc(55, newcomers == 1 ? 18 : 17)}"
}

struct DemandedGood {
    good : Resource
    text : string
}

let DEMANDED_GOODS = fixed_array(
    DemandedGood(good = Resource.pottery, text = "POTTERY"),
    DemandedGood(good = Resource.luxury_goods, text = "FURNITURE"),
    DemandedGood(good = Resource.meat, text = "LINEN"),
    DemandedGood(good = Resource.beer, text = "BEER")
)

[window(kind=advisor_window)]
struct AdvisorHousingWindow : AdvisorWindow {
    function config(var ui : WindowParams) {
        ui {
            self.add_advisor(ui, Advisor.housing, 5, "message_housing_and_desirability")

            Label title {
                pos = (60, 12)
                text = "#TR_ADVISOR_ADVISOR_HEADER_HOUSING"
                font = Font.large_black_on_light
            }

            Label total_population {
                pos = (450, 25)
                font = Font.normal_black_on_light
            }

            InnerPanel inner_panel {
                pos = (65, 70)
                size = (28, 13)
            }

            Label housing_graph {
                pos = (75, 75)
                size = GRAPH_AREA
                ondraw_event = "draw_graph"
            }

            TextCenter graphs_caption {
                pos = (545, 315)
                text = "#TR_ADVISOR_BUTTON_GRAPHS"
                font = Font.normal_black_on_light
            }

            ImageButton graphs_btn {
                pos = (545, 260)
                pack = Pack.general
                id = 29
                composite = true
                border = 3
                tooltip = loc(68, 106)
            }

            self.add_total(ui, "stat_total", "TOTAL_NUM_HOUSES", 354)
            self.add_total(ui, "stat_avail", "AVAILABLE_HOUSING_CAPACITY", 377)
            self.add_total(ui, "stat_cap", "TOTAL_HOUSING_CAPACITY", 400)

            for (demanded, i in DEMANDED_GOODS, count()) {
                let y = 331 + 23 * i

                ResourceIcon "goods_demanding_{i}_icon" {
                    pos = (34, y - 3)
                    resource = demanded.good
                }

                Label "goods_demanding_{i}_text" {
                    pos = (60, y)
                    font = Font.normal_black_on_light
                    text = "#TR_ADVISOR_RESIDENCES_DEMANDING_{demanded.text}"
                }

                Label "goods_demanding_{i}_value" {
                    pos = (320, y)
                    font = Font.normal_black_on_light
                }
            }

            HelpButton button_help {}
        }
    }

    function add_total(var ui : WindowParams; name, text : string; y : int) {
        ui {
            Label "{name}_label" {
                pos = (370, y)
                text = "#TR_ADVISOR_{text}"
                font = Font.normal_black_on_dark
            }

            Label "{name}_value" {
                pos = (550, y)
                font = Font.normal_white_on_dark
            }
        }
    }

    function init() {
        super.init()
        w.total_population.text = "{loc("#TR_ADVISOR_TOTAL_POPULATION")} {city_population()}"
        w.stat_total_value.text = "{city_total_housing_buildings()}"
        w.stat_avail_value.text = "{population().room_in_houses}"
        w.stat_cap_value.text = "{population().total_capacity}"
        for (i in 0..length(DEMANDED_GOODS)) {
            w.element("goods_demanding_{i}_value").text = "{city_houses_demanding_goods_at(i)}"
        }
    }

    function on_graphs_btn() {
        show_advisor(Advisor.population)
    }

    function on_draw_graph() {
        var values : array<int>
        for (level in 0..HOUSE_LEVELS) {
            values.push(city_housing_type_count_at(level))
        }
        let pos = w.housing_graph.pos
        let scale = graph_scale(max(1, highest_of(values)))
        draw_value_axis(pos, scale)
        draw_index_axis(pos, 4, 5)
        draw_bars(pos, values, scale)
        delete values
    }
}
