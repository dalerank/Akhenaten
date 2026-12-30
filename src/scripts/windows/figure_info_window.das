module figure_info_window

require info_window public
require advisors

let MAX_FIGURE_TABS = 7

struct FigureInfoWindow : InfoWindow {
    function config(var ui : WindowParams) {
        self.add_figure_window(ui)
    }

    function add_figure_window(var ui : WindowParams) {
        ui {
            self.add_figure_card(ui)
            self.add_text(ui, "typename", int2(92, 139), "$\{figure.class_name\}")
            self.add_phrase(ui, 160, px(21))
            self.add_tabs(ui)

            HelpButton button_help {}
            CloseButton button_close {}

            self.add_toolbar_button(ui, "show_path", -64)
            self.add_toolbar_button(ui, "show_overlay", -90)
            self.add_follow_button(ui, -116)

            Button tell_more {
                pos = (285, 195)
                size = (150, 25)
                text = loc(18, 7)
                font = Font.normal_black_on_dark
                onclick_event = "tell_more"
                enabled = false
            }

            ImageButton phrase_advisor {
                margin = Margin(left = 40, bottom = -40)
                size = (28, 28)
                pack = Pack.general
                id = 106
                onclick_event = "phrase_advisor"
                enabled = false
            }
        }
    }

    function add_figure_card(var ui : WindowParams) {
        ui {
            OuterPanel background { size = (29, 22) }

            InnerPanel inner_panel {
                pos = (16, 40)
                size = (27, 13)
            }

            Border border {
                pos = (24, 102)
                size = (px(26), 138)
            }

            Image bigimage {
                pos = (30, 108)
                pack = Pack.unloaded
                id = 25
            }

            Text name {
                pos = (90, 108)
                text = "$\{figure.name\}"
                font = Font.large_black_on_dark
            }
        }
    }

    function add_text(var ui : WindowParams; name : string; pos : int2; text : string = "") {
        ui {
            Text "{name}" {
                pos = pos
                text = text
                font = Font.normal_black_on_dark
            }
        }
    }

    function add_rich_text(var ui : WindowParams; name : string; pos : int2; size : int2 = int2(0)) {
        ui {
            Text "{name}" {
                pos = pos
                size = size
                font = Font.normal_black_on_dark
                rich = true
                scroll = false
            }
        }
    }

    function add_phrase(var ui : WindowParams; y, wrap : int) {
        ui {
            Text phrase {
                pos = (90, y)
                font = Font.normal_black_on_dark
                wrap = wrap
                multiline = true
            }
        }
    }

    function add_tabs(var ui : WindowParams) {
        ui {
            for (index in 0..MAX_FIGURE_TABS) {
                ImageButton "button_figure{index}" {
                    pos = (60 * index + 27, 45)
                    size = (52, 52)
                    border = 1
                    param1 = index
                    onclick_event = "select_figure"
                }
            }
        }
    }

    function add_toolbar_button(var ui : WindowParams; name : string; right : int) {
        ui {
            Button "{name}" {
                margin = Margin(right = right, bottom = -40)
                size = (23, 23)
                onclick_event = name
            }
        }
    }

    function add_follow_button(var ui : WindowParams; right : int) {
        ui {
            Button show_follow {
                margin = Margin(right = right, bottom = -40)
                size = (23, 23)
                text = "F"
                tooltip = "#follow_walker"
                onclick_event = "show_follow"
            }
        }
    }

    function init(figure_id : int) {
        self.setup_figure()
    }

    function setup_figure() {
        for (index in 0..min(object_info_figure_count(), MAX_FIGURE_TABS)) {
            let tab = "button_figure{index}"
            if (w.has(tab)) {
                w.element(tab).texture_id = figure_info_tab_texture(index)
            }
        }
        self.mark_selected_tab()

        var f & = object_info().figure
        if (!f.valid) {
            return
        }
        self.show_portrait(self.portrait_image(f))
        w.phrase.text = ""
        f.setup_phrase()
        figure_info_set_help(int(f.id))
    }

    function portrait_image(f : Figure) : int {
        return portrait_of(f)
    }

    function show_portrait(image : int) {
        w.bigimage.enabled = image > 0 && image_exists(image)
        w.bigimage.image = image
    }

    function draw_background() {
        self.show_figure()
        self.update_phrase_buttons()
    }

    function show_figure() {
        let f & = object_info().figure
        w.name.text = f.name
        w.typename.text = self.type_text(f)
        self.update_toolbar(f)
        self.mark_selected_tab()
        self.say_phrase()
    }

    function type_text(f : Figure) : string {
        return f.class_name
    }

    function update_toolbar(f : Figure) {
        if (!f.valid) {
            return
        }
        w.show_path.text = f.route_shown ? "P" : "p"
        self.update_follow(f)
        w.show_overlay.enabled = f.overlay != Overlay.none
        w.show_overlay.text = city_get_current_overlay() == f.overlay ? "V" : "v"
    }

    function update_follow(f : Figure) {
        w.show_follow.text = figure_follow_enabled() && figure_follow_figure_id() == int(f.id) ? "F" : "f"
    }

    function mark_selected_tab() {
        for (index in 0..min(object_info_figure_count(), MAX_FIGURE_TABS)) {
            let tab = "button_figure{index}"
            if (w.has(tab)) {
                w.element(tab).selected = index == int(object_info().figure_selected_index)
            }
        }
    }

    function say_phrase() {
        var info & = object_info()
        if (!info.can_play_sound) {
            return
        }
        let f & = object_info().figure
        let speaks = f.valid && !f.is_animal
        if (speaks && !f.phrase_ready) {
            return
        }
        info.can_play_sound = false
        if (!speaks) {
            return
        }
        let text = figure_phrase_text(int(f.id))
        w.phrase.text = text
        if (!play_speech(f.phrase_sound)) {
            emit(event_synthesize_figure_phrase(id = int(f.id), path = f.phrase_sound, text = text))
        }
    }

    function update_phrase_buttons() {
        let f & = object_info().figure
        if (!f.valid) {
            return
        }
        w.tell_more.enabled = figure_phrase_has_other_problem(int(f.id))
        let advisor = phrase_advisor(f)
        let show = advisor_available(advisor)
        w.phrase_advisor.enabled = show
        if (show) {
            w.phrase_advisor.image = advisor_portrait(advisor)
        }
    }

    function on_select_figure(param1 : int) {
        object_info_select_figure(param1)
    }

    function on_show_path() {
        var f & = object_info().figure
        if (f.valid) {
            f.toggle_route()
        }
    }

    function on_show_overlay() {
        let f & = object_info().figure
        if (f.valid && f.overlay != Overlay.none) {
            city_set_current_overlay(city_get_current_overlay() == f.overlay ? Overlay.none : f.overlay)
        }
    }

    function on_show_follow() {
        figure_follow_start(object_info_figure_id())
    }

    function on_tell_more() {
        figure_phrase_next_problem(object_info_figure_id())
        w.phrase.text = figure_phrase_text(object_info_figure_id())
    }

    function on_phrase_advisor() {
        let advisor = phrase_advisor(object_info().figure)
        if (advisor_available(advisor)) {
            show_advisor(advisor)
        }
    }
}

[window(kind=ui_window, name=figure_info_window)]
struct CommonFigureWindow : FigureInfoWindow {
}

[window(kind=figure_info_window)]
struct FigureAnimalInfoWindow : FigureInfoWindow {
    function config(var ui : WindowParams) {
        super.config(ui)
        ui.add_related(FigureType.birds)
        ui.add_related(FigureType.ostrich)
        ui.add_related(FigureType.antelope)
    }
}

function phrase_advisor(f : Figure) : Advisor {
    return figure_phrase_advisor(int(f.id))
}

function portrait_of(f : Figure) : int {
    if (!f.has_portrait) {
        return 0
    }
    if (image_exists(f.portrait)) {
        return f.portrait
    }
    let common = image_id(Pack.unloaded, 25, int(f.figure_type))
    return image_exists(common) ? common : 0
}

function type_with_home(f : Figure) : string {
    let home = f.home_building
    let home_name = home != null ? home.name : ""
    return empty(home_name) ? f.class_name : "{f.class_name} ( @Y{home_name}& )"
}

function carried_goods_text(f : Figure) : string {
    if (!f.valid || f.resource == Resource.none || f.resource_amount <= 0) {
        return ""
    }
    let good = int(f.resource)
    return "@I{image_id_resource_icon_int(good)} {f.resource_amount} {loc(129, 20)} {loc(23, good)}"
}
