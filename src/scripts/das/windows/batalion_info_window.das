module batalion_info_window

require window_base

let FORMATION_BUTTON_STEP = 86

[window(kind=ui_window)]
struct BatalionInfoWindow : WindowBase {
    function config(var p : WindowParams) {
        p.add("background", OuterPanel(size = int2(34, 24)))
        p.add("title", Text(pos = int2(0, 16), size = int2(px(31), 20), font = Font.large_black_on_light,
            align = "center"))
        p.add("batalion_icon", Image(pack = Pack.general, id = 127, pos = int2(30, 30)))
        p.add("morale_img", Image(pack = Pack.general, id = 54, pos = int2(30, 50)))
        p.add("describe", Text(pos = int2(30, 140), font = Font.normal_black_on_dark, multiline = true, wrap = px(28)))
        self.add_number(p, "soldiers", 60, 23)
        self.add_number(p, "health", 80, 24)
        self.add_number(p, "training", 100, 25)
        self.add_number(p, "morale", 120, 36)
        self.add_formation(p, "formation_1", 0, 0)
        self.add_formation(p, "formation_2", 1, 1)
        self.add_formation(p, "formation_3", 2, 2)
        self.add_formation(p, "formation_4", 3, 3)
        self.add_formation(p, "formation_5", 4, 7)
        self.add_formation(p, "return_to_fort", 5, 4)
        p.add("inner_panel", InnerPanel(pos = int2(16, 260), size = int2(32, 5)))
        p.add("layout_header", Text(parent = "inner_panel", pos = int2(10, 10), font = Font.normal_white_on_dark))
        p.add("layout_desc", Text(parent = "inner_panel", pos = int2(10, 26), font = Font.normal_black_on_dark,
            multiline = true, wrap = px(29)))
        p.add("button_help", HelpButton())
        p.add("button_close", CloseButton())
    }

    function add_number(var p : WindowParams; name : string; y, text_id : int) {
        p.add("{name}_lb", Text(pos = int2(100, y), text = loc(138, text_id), font = Font.normal_black_on_light))
        p.add("{name}_num", Text(pos = int2(290, y), font = Font.normal_black_on_light))
    }

    function add_formation(var p : WindowParams; name : string; index, offset : int) {
        p.add(name, ImageButton(pos = int2(FORMATION_BUTTON_STEP * index + 16, 174), pack = Pack.unloaded, id = 34,
            offset = offset, offset_pressed = 0, offset_focused = 0, border = 1))
    }
}
