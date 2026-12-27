module advisor_services_windows

require advisor_window

struct ServiceRow {
    building : BuildingType
    name_id : int
    served : int
    care_id : int
}

let HEALTH_ROWS = fixed_array(
    ServiceRow(building = BuildingType.physician, name_id = 25, served = 1000, care_id = 6),
    ServiceRow(building = BuildingType.dentist, name_id = 27, served = 1000, care_id = 6),
    ServiceRow(building = BuildingType.apothecary, name_id = 29, served = 1000, care_id = 6),
    ServiceRow(building = BuildingType.mortuary, name_id = 31, served = 1000, care_id = 6)
)

let EDUCATION_ROWS = fixed_array(
    ServiceRow(building = BuildingType.scribal_school, name_id = 18, served = 75, care_id = 7),
    ServiceRow(building = BuildingType.academy, name_id = 20, served = 75, care_id = 8),
    ServiceRow(building = BuildingType.library, name_id = 22, served = 75, care_id = 9)
)

struct ServicesAdvisorWindow : AdvisorWindow {
    function add_facilities(var ui : WindowParams; rows, blocks, row_height : int) {
        ui {
            ScrollableList facilities_list {
                pos = (32, 108)
                size = (36, blocks)
                view_items = rows
                buttons_size_y = row_height
                buttons_margin_x = 0
                buttons_margin_y = 10
                text_padding_x = 0
                text_padding_y = 0
                onrender_item = "on_row"
            }
        }
    }

    function list_facilities(rows : int) {
        w.facilities_list.clear_items()
        for (i in 0..rows) {
            w.facilities_list.add_item("", i)
        }
    }
}

[window(kind=advisor_window)]
struct AdvisorHealthWindow : ServicesAdvisorWindow {
    function config(var ui : WindowParams) {
        ui {
            self.add_advisor(ui, Advisor.health, 6, "message_overseer_public_health", 18)

            Header title {
                pos = (60, 17)
                text = loc(56, 0)
            }

            Multiline city_health {
                pos = (60, 46)
                size = (520, 90)
                wrap = 500
                font = Font.normal_black_on_light
            }

            Label working {
                pos = (180, 94)
                text = loc(56, 3)
                font = Font.normal_black_on_light
            }

            Label care_for {
                pos = (290, 94)
                text = loc(56, 4)
                font = Font.normal_black_on_light
            }

            TextCenter city_coverage {
                pos = (440, 94)
                size = (160, 20)
                text = loc(56, 5)
                font = Font.normal_black_on_light
            }

            self.add_facilities(ui, length(HEALTH_ROWS), 6, 20)

            Multiline health_advice {
                pos = (60, 218)
                size = (520, 90)
                wrap = 500
                font = Font.normal_black_on_light
            }

            HelpButton button_help {}
        }
    }

    function init() {
        super.init()
        w.city_health.text = loc(56, city_population() >= 200 ? city().health / 10 + 17 : 16)
        w.health_advice.text = loc(56, self.advice_id())
        self.list_facilities(length(HEALTH_ROWS))
    }

    function advice_id() : int {
        let required & = unsafe(houses_requiring())
        let demand = house_demands().health
        return (
            demand == 1 ? (required.courthouse != 0 ? 8 : 7)
            : demand == 2 ? (required.dentist != 0 ? 10 : 9)
            : demand == 3 ? (required.health != 0 ? 12 : 11)
            : demand == 4 ? (required.more_courthouse != 0 ? 14 : 13)
            : 15
        )
    }

    function draw_row(row : ListRow) {
        let service = HEALTH_ROWS[row.value]
        let working = city_count_active_buildings(int(service.building))
        let total = city_count_total_buildings(int(service.building))
        self.row_label(row, 15, "{total} {loc(8, service.name_id)}", Font.normal_black_on_dark, 125)
        draw_cell("{working}", row.pos + int2(160, 0), Font.normal_black_on_dark, 40)
        draw_cell("{service.served * working} {loc(56, service.care_id)}", row.pos + int2(290, 0),
            Font.normal_black_on_dark, 40)
        draw_cell(loc(56, service_coverage(service.building) / 10 + 43), row.pos + int2(440, 0),
            Font.normal_black_on_dark, 60)
    }
}

[window(kind=advisor_window)]
struct AdvisorEducationWindow : ServicesAdvisorWindow {
    function config(var ui : WindowParams) {
        ui {
            self.add_advisor(ui, Advisor.education, 7, "message_overseer_learning", 19)

            Header title {
                pos = (60, 17)
                text = loc(57, 0)
            }

            for (name, x in fixed_array("population", "school_age", "academy_age"), fixed_array(20, 220, 420)) {
                TextCenter "{name}" {
                    pos = (x, 50)
                    size = (200, 20)
                    font = Font.normal_black_on_light
                }
            }

            for (x, id in fixed_array(180, 290, 478), 1..4) {
                Text "header{id}" {
                    pos = (x, 86)
                    text = loc(57, id)
                    font = Font.normal_black_on_light
                }
            }

            self.add_facilities(ui, length(EDUCATION_ROWS), 8, 25)

            Multiline education_advice {
                pos = (30, 250)
                size = (px(37), 0)
                font = Font.normal_black_on_light
            }

            HelpButton button_help {}
        }
    }

    function init() {
        super.init()
        w.population.text = "{city_population()} {loc(57, 6)}"
        w.school_age.text = "{population().school_age} {loc(57, 4)}"
        w.academy_age.text = "{population().academy_age} {loc(57, 5)}"
        w.education_advice.text = loc(57, 22 + self.advice_index())
        self.list_facilities(length(EDUCATION_ROWS))
    }

    function advice_index() : int {
        let school_required = houses_requiring().school != 0
        let library_required = houses_requiring().library != 0
        let demand = house_demands().education
        return (
            demand == 1 ? (school_required ? 1 : 0)
            : demand == 2 ? (library_required ? 3 : 2)
            : demand == 3 ? 4
            : !school_required ? 5
            : self.weakest_service(library_required)
        )
    }

    function weakest_service(with_library : bool) : int {
        let school = service_coverage(BuildingType.scribal_school)
        let academy = service_coverage(BuildingType.academy)
        let library = with_library ? service_coverage(BuildingType.library) : max(school, academy)
        return (
            school >= 100 && academy >= 100 && library >= 100 ? 6
            : school <= academy && school <= library ? 7
            : academy <= school && academy <= library ? 8
            : 9
        )
    }

    function draw_row(row : ListRow) {
        let service = EDUCATION_ROWS[row.value]
        let working = city_count_active_buildings(int(service.building))
        let total = city_count_total_buildings(int(service.building))
        self.row_label(row, 5, "{total} {loc(8, service.name_id)}", Font.normal_white_on_dark, 95)
        draw_cell("{working}", row.pos + int2(100, 0), Font.normal_white_on_dark, 150)
        draw_cell("{service.served * working} {loc(57, service.care_id)}", row.pos + int2(280, 0),
            Font.normal_white_on_dark, 40)
        draw_cell(loc(57, service_coverage(service.building) / 10 + 11), row.pos + int2(440, 0),
            Font.normal_white_on_dark, 60)
    }
}

struct VenueRow {
    building : BuildingType
    name_id : int
    audience : int
}

let VENUE_ROWS = fixed_array(
    VenueRow(building = BuildingType.booth, name_id = 47, audience = 400),
    VenueRow(building = BuildingType.bandstand, name_id = 48, audience = 700),
    VenueRow(building = BuildingType.pavillion, name_id = 49, audience = 1200),
    VenueRow(building = BuildingType.senet_house, name_id = 50, audience = 0),
    VenueRow(building = BuildingType.zoo, name_id = 56, audience = 7500)
)

function venue_shows(venue : BuildingType) : int {
    let shows & = unsafe(entertainment_shows())
    return (
        venue == BuildingType.booth ? shows.booth_shows
        : venue == BuildingType.bandstand ? shows.bandstand_shows
        : venue == BuildingType.pavillion ? shows.pavilion_shows
        : venue == BuildingType.senet_house ? shows.senet_house_plays
        : shows.zoo_shows
    )
}

[window(kind=advisor_window)]
struct AdvisorEntertainmentWindow : AdvisorWindow {
    function config(var ui : WindowParams) {
        ui {
            self.add_advisor(ui, Advisor.entertainment, 8, "message_overseer_diversions", 20)

            Text title {
                pos = (60, 12)
                text = loc(58, 0)
                font = Font.large_black_on_light
            }

            self.add_caption(ui, "working", int2(180, 42), 1)
            self.add_caption(ui, "stages", int2(180, 56), 55)
            self.add_caption(ui, "shows", int2(280, 56), 2)
            self.add_caption(ui, "can_entertain", int2(340, 56), 3)
            self.add_caption(ui, "city_coverage", int2(470, 56), 4)

            ScrollableList venues_list {
                pos = (32, 70)
                size = (36, 9)
                view_items = length(VENUE_ROWS)
                buttons_size_y = 25
                buttons_margin_x = 0
                buttons_margin_y = 10
                text_padding_x = 0
                text_padding_y = 0
                onrender_item = "on_row"
            }

            Multiline advice {
                pos = (30, 230)
                size = (px(37), 208)
                wrap = 512
                font = Font.normal_black_on_light
            }

            HelpButton button_help {}
        }
    }

    function add_caption(var ui : WindowParams; name : string; pos : int2; text_id : int) {
        ui {
            Text "{name}" {
                pos = pos
                text = loc(58, text_id)
                font = Font.normal_black_on_light
            }
        }
    }

    function init() {
        super.init()
        w.venues_list.clear_items()
        for (i in 0..length(VENUE_ROWS)) {
            w.venues_list.add_item("", i)
        }
        w.advice.text = loc(58, 7 + self.advice_index())
    }

    function advice_index() : int {
        let demands & = unsafe(house_demands())
        if (demands.missing_entertainment > demands.missing_more_entertainment) {
            return 3
        }
        if (demands.missing_more_entertainment == 0) {
            return average_entertainment_coverage() != 0 ? 1 : 0
        }
        let venue = entertainment_shows().venue_needing_shows
        return venue != 0 ? 3 + min(venue, 4) : 2
    }

    function draw_hover(row : ListRow) {
    }

    function draw_row(row : ListRow) {
        let venue = VENUE_ROWS[row.value]
        let allowed = scenario_building_allowed(int(venue.building))
        let font = allowed ? Font.normal_white_on_dark : Font.normal_yellow
        draw_text(loc(58, venue.name_id), row.pos + int2(10, 0), font)
        if (!allowed) {
            for (x in fixed_array(180, 260, 310)) {
                draw_text(loc(58, 51), row.pos + int2(x, 0), font)
            }
            draw_text(loc(57, 7), row.pos + int2(460, 0), font)
            return
        }
        let working = city_count_active_buildings(int(venue.building))
        draw_text("{working}", row.pos + int2(180, 0), font)
        draw_text("{venue_shows(venue.building)}", row.pos + int2(260, 0), font)
        draw_text("{venue.audience * working} {loc(58, 5)}", row.pos + int2(310, 0), font)
        let coverage = service_coverage(venue.building)
        draw_text(loc(57, coverage == 0 ? 7 : coverage >= 100 ? 18 : 8 + coverage / 10), row.pos + int2(460, 0), font)
    }
}
