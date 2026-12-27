module advisor_window

require modal_window public
require advisors public

struct StripButton {
    name : string
    advisor : Advisor
    x : int
    width : int
}

let STRIP = fixed_array(
    StripButton(name = "labor", advisor = Advisor.labor, x = 12, width = 33),
    StripButton(name = "military", advisor = Advisor.military, x = 52, width = 39),
    StripButton(name = "imperial", advisor = Advisor.kingdom, x = 96, width = 34),
    StripButton(name = "ratings", advisor = Advisor.ratings, x = 135, width = 38),
    StripButton(name = "trade", advisor = Advisor.trade, x = 178, width = 46),
    StripButton(name = "population", advisor = Advisor.population, x = 229, width = 48),
    StripButton(name = "health", advisor = Advisor.health, x = 282, width = 35),
    StripButton(name = "education", advisor = Advisor.education, x = 322, width = 38),
    StripButton(name = "entertainment", advisor = Advisor.entertainment, x = 363, width = 39),
    StripButton(name = "religion", advisor = Advisor.religion, x = 406, width = 35),
    StripButton(name = "financial", advisor = Advisor.financial, x = 445, width = 40),
    StripButton(name = "chief", advisor = Advisor.chief, x = 490, width = 46),
    StripButton(name = "monuments", advisor = Advisor.monuments, x = 542, width = 40)
)

let AREA_WIDTH = 40

struct AdvisorWindow : ListWindow {
    advisor : Advisor

    function add_advisor(var ui : WindowParams; shown : Advisor; portrait : int; help : string; rows : int = 27) {
        advisor = shown
        ui {
            advisor = shown
            stack_group = "advisors"
            allow_rmb_goback = true
            help_id = help
            self.add_strip(ui)

            Dummy advisor_area {
                pos = (sw(-px(AREA_WIDTH)) / 2, sh(-px(30)) / 2)
                size = (px(AREA_WIDTH), px(rows))
            }

            default_parent = "advisor_area"

            OuterPanel background { size = (AREA_WIDTH, rows) }

            Image advisor_icon {
                pos = (10, 10)
                pack = Pack.general
                id = 128
                offset = portrait
            }
        }
    }

    function add_strip(var ui : WindowParams) {
        let corner = int2(sw(-640) / 2, sh(418) / 2)
        ui {
            Background advisors_backdrop {
                pack = Pack.unloaded
                id = 11
            }

            Image advisors_strip {
                pos = (corner.x, sh(400) / 2)
                pack = Pack.general
                id = 160
            }

            for (button, i in STRIP, count()) {
                ImageButton "{button.name}_btn" {
                    pos = corner + int2(button.x, 0)
                    size = (button.width, 32)
                    pack = Pack.general
                    id = 159
                    offset = i * 4
                    tooltip = loc(68, 71 + i)
                    param1 = int(button.advisor)
                    onclick_event = "show_advisor"
                }
            }

            ImageButton back_btn {
                pos = corner + int2(588, 0)
                size = (40, 32)
                pack = Pack.general
                id = 159
                offset = 52
                tooltip = loc(68, 84)
                onclick_event = "close_advisors"
            }
        }
    }

    function init() {
        let on_strip = advisor == Advisor.fleet ? Advisor.military : advisor
        for (button in STRIP) {
            var element & = unsafe(w.element("{button.name}_btn"))
            element.selected = button.advisor == on_strip
            element.readonly = city_is_advisor_available(button.advisor) == 0
        }
    }

    function on_show_advisor(param1 : int) {
        show_advisor(unsafe(reinterpret<Advisor>(param1)))
    }

    function on_close_advisors() {
        ui_window_city_show()
    }
}

function draw_text(text : string; pos : int2; font : Font) {
    ui_draw_label(text, pos, int(font))
}

function draw_centered(text : string; pos : int2; font : Font; width : int) {
    ui_draw_label_ex(text, pos, int(font), UI_ALIGN_CENTERED, width)
}

function draw_cell(text : string; pos : int2; font : Font; width : int) {
    ui_draw_label_ex(text, pos, int(font), UI_ALIGN_Y_CENTERED | UI_ALIGN_CENTERED, width)
}
