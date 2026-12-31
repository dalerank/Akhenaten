module sidebar

require window_base
require floods_text
require game/city/build_menu
require game/app/advisor_windows
require game/look/sidebar_relief

struct SidebarMenu {
    name : string
    menu : BuildingType
    collapsed_y : int
}

let MENUS = fixed_array(
    SidebarMenu(name = "build_house", menu = BuildingType.menu_vacant_house, collapsed_y = 51),
    SidebarMenu(name = "build_road", menu = BuildingType.menu_road, collapsed_y = 87),
    SidebarMenu(name = "clear_land", menu = BuildingType.menu_clear_land, collapsed_y = 122),
    SidebarMenu(name = "build_food", menu = BuildingType.menu_food, collapsed_y = 159),
    SidebarMenu(name = "build_industry", menu = BuildingType.menu_industry, collapsed_y = 193),
    SidebarMenu(name = "build_distribution", menu = BuildingType.menu_distribution, collapsed_y = 228),
    SidebarMenu(name = "build_entertainment", menu = BuildingType.menu_entertainment, collapsed_y = 263),
    SidebarMenu(name = "build_religion", menu = BuildingType.menu_religion, collapsed_y = 296),
    SidebarMenu(name = "build_education", menu = BuildingType.menu_education, collapsed_y = 332),
    SidebarMenu(name = "build_health", menu = BuildingType.menu_health, collapsed_y = 368),
    SidebarMenu(name = "build_admin", menu = BuildingType.menu_administration, collapsed_y = 404),
    SidebarMenu(name = "build_security", menu = BuildingType.menu_security, collapsed_y = 436)
)

let ALWAYS_OPEN_MENUS = 3
let MENU_COLUMN_X = fixed_array(9, 46, 86, 125)
let MENU_ROW_Y = fixed_array(281, 330, 381)

struct Sidebar : WindowBase {
    function add_menu(var ui : WindowParams; index : int; pos : int2; image : int) {
        ui {
            ImageButton "{MENUS[index].name}" {
                pos = pos
                pack = Pack.general
                id = image
                offset = index * 4
                tooltip = loc(68, 20 + index)
            }
        }
    }

    function draw_menus() {
        let opened = build_menu().opened != BuildingType.none
        for (item, i in MENUS, count()) {
            var button & = unsafe(w.element(item.name))
            button.readonly = i >= ALWAYS_OPEN_MENUS && !build_menu_has_items(item.menu)
            button.selected = opened && item.menu == build_menu().requested
        }
    }

    function on_build_house() {
        open_build_menu(BuildingType.menu_vacant_house)
    }

    function on_build_road() {
        open_build_menu(BuildingType.menu_road)
    }

    function on_clear_land() {
        open_build_menu(BuildingType.menu_clear_land)
    }

    function on_build_food() {
        open_build_menu(BuildingType.menu_food)
    }

    function on_build_industry() {
        open_build_menu(BuildingType.menu_industry)
    }

    function on_build_distribution() {
        open_build_menu(BuildingType.menu_distribution)
    }

    function on_build_entertainment() {
        open_build_menu(BuildingType.menu_entertainment)
    }

    function on_build_religion() {
        open_build_menu(BuildingType.menu_religion)
    }

    function on_build_education() {
        open_build_menu(BuildingType.menu_education)
    }

    function on_build_health() {
        open_build_menu(BuildingType.menu_health)
    }

    function on_build_admin() {
        open_build_menu(BuildingType.menu_administration)
    }

    function on_build_security() {
        open_build_menu(BuildingType.menu_security)
    }
}

[window(kind=hud, name=sidebar_window_collapsed)]
struct SidebarCollapsed : Sidebar {
    function config(var ui : WindowParams) {
        ui {
            Image background {
                pos = (0, 30)
                pack = Pack.general
                id = 121
                offset = 1
            }

            ImageButton expand {
                pos = (8, 30)
                pack = Pack.general
                id = 110
                offset = 10
                tooltip = loc(68, 12)
            }

            for (item, i in MENUS, count()) {
                self.add_menu(ui, i, int2(9, item.collapsed_y), 108)
            }
        }
    }

    function draw() {
        self.draw_menus()
    }

    function draw_relief() {
        draw_sidebar_relief(Relief.narrow, int2(w.pos.x, RELIEF_TOP))
    }
}

struct SidebarRating {
    name : string
    goal : string
    header : int
    y : int
}

let RATINGS = fixed_array(
    SidebarRating(name = "population", goal = "population", header = 6, y = 90),
    SidebarRating(name = "culture", goal = "culture", header = 1, y = 130),
    SidebarRating(name = "prosperity", goal = "prosperity", header = 2, y = 170),
    SidebarRating(name = "monument", goal = "monuments", header = 3, y = 210),
    SidebarRating(name = "kingdom", goal = "kingdom", header = 4, y = 250)
)

let EXTRA_TOP = RELIEF_TOP
let SPEED_HEIGHT = 64
let UNEMPLOYMENT_HEIGHT = 48
let RATINGS_HEIGHT = 176
let NILOMETER_HEIGHT = 36
let REPORT_BUG_HEIGHT = 45
let REPORT_BUG_GAP = 3
let OVERLAY_LINK_WIDTH = 117
let OVERLAY_LINK_NARROW = 63

[window(kind=hud, name=sidebar_window_expanded)]
struct SidebarExpanded : Sidebar {
    function config(var ui : WindowParams) {
        ui {
            Image background {
                pos = (0, 30)
                pack = Pack.general
                id = 121
            }

            Image build_image {
                pos = (11, 211)
                pack = Pack.general
                id = 117
                offset = 1
            }

            Link show_overlays {
                pos = (11, 30)
                size = (OVERLAY_LINK_WIDTH, 20)
                onrclick_event = "overlays_help"
            }

            Link toggle_flat {
                pos = (74, 30)
                size = (50, 20)
                text = "#sidebar_flat_buildings"
                tooltip = "#TR_TOOLTIP_FLAT_BUILDINGS"
            }

            self.add_button(ui, "collapse", int2(128, 30), 110, 7, 10)

            AdvisorButton show_advisors {
                pos = (16, 173)
                id = 136
                offset = 64
                tooltip = loc(68, 41)
            }

            self.add_button(ui, "show_empire", int2(90, 173), 136, 68, 42)

            for (i in range(length(MENUS))) {
                self.add_menu(ui, i, int2(MENU_COLUMN_X[i / 3], MENU_ROW_Y[i % 3]), 136)
            }

            self.add_button(ui, "show_messages", int2(46, 434), 136, 52, 33)
            self.add_button(ui, "goto_problem", int2(86, 434), 136, 56, 34)
            self.add_button(ui, "show_briefing", int2(116, 434), 136, 60, 35)

            TextCenter num_messages {
                pos = (48, 434)
                size = (38, 45)
                shadow = 0xff000000
                font = Font.normal_white_on_dark
            }

            self.add_button(ui, "undo_btn", int2(9, 434), 136, 48, 32)
            self.add_extra(ui)

            ImageButton report_bug {
                pos = (114, EXTRA_TOP + 3)
                path = "pharaoh_general/interface_00086"
                tooltip = "#report_bug_tooltip"
                border = 3
            }

            ImageButton ai_governor {
                pos = (124, EXTRA_TOP + 3)
                size = int2(36)
                border = 3
                icon_texture = ":akhenaten_36.png"
                tooltip = "#ai_governor_tooltip"
            }
        }
    }

    function add_button(var ui : WindowParams; name : string; pos : int2; id, offset, tooltip : int) {
        ui {
            ImageButton "{name}" {
                pos = pos
                pack = Pack.general
                id = id
                offset = offset
                tooltip = loc(68, tooltip)
            }
        }
    }

    function add_extra(var ui : WindowParams) {
        let white = Font.normal_white_on_dark
        ui {
            InnerPanel extra_background {
                pos = (0, EXTRA_TOP)
                size = (10, 19)
            }

            for (name in fixed_array("nilometer_quality", "nilometer_phase")) {
                Text "{name}" {
                    size = (148, 14)
                    font = white
                    tooltip = "#nilometer_hud_tooltip"
                }
            }

            Text speed_header {
                text = "#sidebar_speed_header"
                font = white
            }

            Text speed_current { font = white }
            ArrowDown dec_speed {}
            ArrowUp inc_speed {}

            Text unemp_header {
                text = loc(68, 135)
                font = white
            }

            Text unemp_current { font = white }

            for (rating in RATINGS) {
                Text "{rating.name}_header" {
                    text = loc(53, rating.header)
                    font = white
                }

                Text "{rating.name}_current" {}
            }
        }
    }

    function draw() {
        self.draw_menus()
        let messages = city_message_count()
        w.show_briefing.readonly = !ui_scenario_mission_briefing_button_enabled()
        w.show_messages.readonly = messages <= 0
        w.num_messages.text = messages > 0 ? "{messages}" : ""
        w.undo_btn.readonly = !ui_game_can_undo()
        w.goto_problem.readonly = city_message_problem_area_count() == 0
        w.ai_governor.selected = ai_governor_active()
        w.show_overlays.text = ui_sidebar_overlay_link_text()
        self.draw_flat_toggle()
    }

    function draw_flat_toggle() {
        let allowed = game_feature.gameui_flat_buildings
        let overlay_wins = allowed && city_get_current_overlay() != Overlay.none
        w.show_overlays.size = int2(allowed ? OVERLAY_LINK_NARROW : OVERLAY_LINK_WIDTH, 20)
        w.toggle_flat.enabled = allowed
        w.toggle_flat.readonly = overlay_wins
        w.toggle_flat.darkened = overlay_wins ? 1 : 0
        if (!allowed) {
            city_flat_buildings_sync()
        }
        w.toggle_flat.text = (
            !allowed ? ""
            : city_flat_buildings_active() != 0 ? "#sidebar_flat_buildings_on"
            : "#sidebar_flat_buildings"
        )
    }

    function on_ui_draw_extra() {
        let nilometer = game_feature.gameui_enhanced_nilometer && city().nilometer_shown
        let shift = nilometer ? NILOMETER_HEIGHT : 0
        let info = game_feature.gameui_sidebar_info
        var room = max(0, sh(-w.pos.y - EXTRA_TOP) - shift) - SPEED_HEIGHT
        let unemployment = info && room >= UNEMPLOYMENT_HEIGHT
        room -= unemployment ? UNEMPLOYMENT_HEIGHT : 0
        let ratings_shown = info && room >= RATINGS_HEIGHT

        self.place_extra(EXTRA_TOP + shift)
        self.show_extra(nilometer, info, unemployment, ratings_shown)
        let height = (shift + (info ? SPEED_HEIGHT : 0) + (unemployment ? UNEMPLOYMENT_HEIGHT : 0)
            + (ratings_shown ? RATINGS_HEIGHT : 0))
        w.extra_background.size = int2(px(10), px((height + 15) / 16))
        w.report_bug.pos = int2(114, EXTRA_TOP + height
            + (ratings_shown ? -REPORT_BUG_HEIGHT - REPORT_BUG_GAP : REPORT_BUG_GAP))
        if (nilometer) {
            w.nilometer_quality.text = next_flood_text()
            w.nilometer_phase.text = self.flood_text()
        }
        w.speed_current.text = "{int(floor(game_option("gameopt_game_speed") + .5))}%"
        w.unemp_current.text = "{city().unemployment_percentage}% ({city_workers_diff()})"
        self.show_ratings()
    }

    function draw_relief() {
        let extra_height = w.extra_background.enabled ? w.extra_background.size.y : 0
        draw_sidebar_relief(Relief.wide, int2(w.pos.x, EXTRA_TOP + extra_height))
    }

    function flood_text() : string {
        return city().floods_water_high ? "{flood_phase_text()} ({flood_water_level()}/30)" : flood_phase_text()
    }

    function place_extra(top : int) {
        w.nilometer_quality.pos = int2(11, EXTRA_TOP + 5)
        w.nilometer_phase.pos = int2(11, EXTRA_TOP + 21)
        w.speed_header.pos = int2(11, top + 5)
        w.speed_current.pos = int2(65, top + 28)
        w.dec_speed.pos = int2(11, top + 20)
        w.inc_speed.pos = int2(35, top + 20)
        w.unemp_header.pos = int2(11, top + 50)
        w.unemp_current.pos = int2(11, top + 70)
        for (rating in RATINGS) {
            w.element("{rating.name}_header").pos = int2(11, top + rating.y)
            w.element("{rating.name}_current").pos = int2(11, top + rating.y + 20)
        }
    }

    function show_extra(nilometer, info, unemployment, ratings_shown : bool) {
        w.extra_background.enabled = nilometer || info
        w.nilometer_quality.enabled = nilometer
        w.nilometer_phase.enabled = nilometer
        for (name in fixed_array("speed_header", "speed_current", "dec_speed", "inc_speed")) {
            w.element(name).enabled = info
        }
        w.unemp_header.enabled = unemployment
        w.unemp_current.enabled = unemployment
        for (rating in RATINGS) {
            w.element("{rating.name}_header").enabled = ratings_shown
            w.element("{rating.name}_current").enabled = ratings_shown
        }
    }

    function show_ratings() {
        let values = fixed_array(city_population(), city_rating_culture_now(), ratings().prosperity, ratings().monument,
            city().kingdom_rating)
        for (rating, value in RATINGS, values) {
            let goal = city().open_play ? 0 : win_goal(rating.goal)
            var text & = unsafe(w.element("{rating.name}_current"))
            text.font = goal <= 0 || value >= goal ? Font.normal_black_on_dark : Font.normal_yellow
            text.text = "{value} ({goal})"
        }
    }

    function on_show_overlays() {
        emit(event_show_window(id = "overlay_menu_widget"))
    }

    function on_overlays_help() {
        ui_window_message_dialog_show("message_overlay_selector")
    }

    function on_toggle_flat() {
        city_flat_buildings_toggle()
    }

    function on_collapse() {
        ui_sidebar_expanded_collapse()
    }

    function on_show_advisors() {
        show_available_advisor()
    }

    function on_show_empire() {
        let available = city_is_empire_available()
        if (available == 1 || mission().mode != ScenarioMode.normal) {
            emit(event_show_window(id = "empire_window"))
        } else {
            city_show_warning(available == 0 ? "#not_available_in_this_assignment" : "#not_available_yet")
        }
    }

    function on_show_messages() {
        emit(event_show_window(id = "message_list_window"))
    }

    function on_goto_problem() {
        let tile = city_message_next_problem_area_grid_offset()
        if (tile.x >= 0 && tile.y >= 0) {
            city_camera_go_to(tile)
            ui_window_city_show()
        }
    }

    function on_show_briefing() {
        open_window("mission_briefing_window", 1)
    }

    function on_undo_btn() {
        ui_game_undo_perform()
    }

    function on_dec_speed() {
        emit(event_change_gamespeed(increase = false))
    }

    function on_inc_speed() {
        emit(event_change_gamespeed(increase = true))
    }

    function on_report_bug() {
        emit(event_show_window(id = "report_bug_window"))
    }

    function on_ai_governor() {
        emit(event_show_window(id = "ai_governor_window"))
    }
}
