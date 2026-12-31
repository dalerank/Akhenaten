module overlay_menu

require window_base
require top_menu

struct OverlayGroup {
    title : string
    first : int
    count : int
}

let OVERLAYS = fixed_array(
    Overlay.none,

    Overlay.water,

    Overlay.fire,
    Overlay.damage,
    Overlay.architect_reach,
    Overlay.malaria_risk,
    Overlay.crime,
    Overlay.criminal,
    Overlay.native,
    Overlay.problems,
    Overlay.labor,
    Overlay.routing,

    Overlay.entertainment,
    Overlay.booth,
    Overlay.bandstand,
    Overlay.pavilion,
    Overlay.senet_house,
    Overlay.zoo,

    Overlay.education,
    Overlay.scribal_school,
    Overlay.library,
    Overlay.academy,

    Overlay.health,
    Overlay.apothecary,
    Overlay.physician,
    Overlay.dentist,
    Overlay.mortuary,
    Overlay.disease,
    Overlay.infected_housing,
    Overlay.malaria,

    Overlay.tax_income,
    Overlay.bazaar_access,
    Overlay.desirability,
    Overlay.fertility,
    Overlay.couthouse,
    Overlay.food_stocks,
    Overlay.labor_access,
    Overlay.problems,
    Overlay.water_crossings,
    Overlay.empty_housing,

    Overlay.religion,
    Overlay.religion_osiris,
    Overlay.religion_ra,
    Overlay.religion_ptah,
    Overlay.religion_seth,
    Overlay.religion_bast,

    Overlay.grain,
    Overlay.chickpeas,
    Overlay.pomegranates,
    Overlay.figs,
    Overlay.meat,
    Overlay.game,
    Overlay.pottery,
    Overlay.jewelry,
    Overlay.linen,
    Overlay.brewery,

    Overlay.irrigation,
    Overlay.flood_basin,
    Overlay.city_defenses,
    Overlay.hide_cliffs
)

let GROUPS = fixed_array(
    OverlayGroup(title = "normal", first = 0, count = 1),
    OverlayGroup(title = "water", first = 1, count = 1),
    OverlayGroup(title = "risks", first = 2, count = 10),
    OverlayGroup(title = "entertainment", first = 12, count = 6),
    OverlayGroup(title = "education", first = 18, count = 4),
    OverlayGroup(title = "health", first = 22, count = 8),
    OverlayGroup(title = "administration", first = 30, count = 10),
    OverlayGroup(title = "religion", first = 40, count = 6),
    OverlayGroup(title = "food", first = 46, count = 10),
    OverlayGroup(title = "other", first = 56, count = 4)
)

let NO_GROUP = -1
let ROW_SIZE = int2(160, 20)
let ROW_STEP = 24
let SUBMENU_X = -185
let CLOSE_DELAY_MS = 500

[window(kind=modal_window, name=overlay_menu_widget)]
struct OverlayMenu : WindowBase {
    opened : int = NO_GROUP
    focused_at : int

    function config(var ui : WindowParams) {
        ui {
            pos = (sw(-355), 40)
            allow_rmb_goback = true
            sim_time_runs = true

            Dummy background { size = (155, 200) }
        }
    }

    function init() {
        opened = NO_GROUP
        focused_at = game_time_millis()
    }

    function on_go_back() {
        window_go_back()
    }

    function draw() {
        ui_window_city_draw_panels()
        draw_top_menu()
        ui_widget_sidebar_city_draw_foreground()
        ui_window_city_draw()

        var focused = false
        for (group, i in GROUPS, count()) {
            let pos = int2(0, i * ROW_STEP)
            if (menu_row(loc("#overlay_menu_{group.title}"), pos)) {
                self.choose(OVERLAYS[group.first])
            }
            if (self.hovers(pos)) {
                focused = true
                opened = group.count > 1 ? i : NO_GROUP
                focused_at = game_time_millis()
            }
        }
        if (opened == NO_GROUP) {
            return
        }
        let group = GROUPS[opened]
        for (i in range(group.count)) {
            let pos = int2(SUBMENU_X, (opened + i) * ROW_STEP)
            focused ||= self.hovers(pos)
            let overlay = OVERLAYS[group.first + i]
            if (menu_row(string(city_get_overlay_title(int(overlay))), pos)) {
                self.choose(overlay)
                return
            }
        }
        if (focused) {
            focused_at = game_time_millis()
        } elif (game_time_millis() - focused_at > CLOSE_DELAY_MS) {
            opened = NO_GROUP
        }
    }

    function hovers(pos : int2) : bool {
        let mouse = mouse_pos() - w.pos
        return mouse.x >= pos.x && mouse.x < pos.x + ROW_SIZE.x && mouse.y >= pos.y && mouse.y < pos.y + ROW_SIZE.y
    }

    function choose(overlay : Overlay) {
        city_set_current_overlay(overlay)
        opened = NO_GROUP
        window_go_back()
    }
}

function menu_row(text : string; pos : int2) : bool {
    return ui_button_clicked(text, pos, ROW_SIZE, Font.normal_black_on_dark, UI_PANEL_SMALL, "")
}
