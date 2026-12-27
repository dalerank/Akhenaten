module modal_window

require window_base public

struct ModalWindow : WindowBase {
    function add_frame(var ui : WindowParams; blocks : int2; title : string) {
        ui {
            self.place(ui, blocks)

            OuterPanel background { size = blocks }

            Header title {
                pos = (0, 16)
                size = (px(blocks.x), 20)
                text = title
                align = "center"
            }
        }
    }

    function place(var ui : WindowParams; blocks : int2) {
        ui {
            pos = (sw(-px(blocks.x)) / 2, sh(-px(blocks.y)) / 2)
            draw_underlying = true
            allow_rmb_goback = true
        }
    }

    function add_arrows(var ui : WindowParams; name : string; pos : int2; repeat : bool = true) {
        ui {
            ArrowDown "arrow_{name}_down" {
                pos = pos
                allow_repeat = repeat
            }

            ArrowUp "arrow_{name}_up" {
                pos = pos + int2(24, 0)
                allow_repeat = repeat
            }
        }
    }

    function on_help() {
        window_show_help()
    }

    function on_go_back() {
        window_go_back()
    }
}

struct ListRow {
    pos : int2
    size : int2
    value : int
    hover : bool
}

struct ListWindow : ModalWindow {
    function on_row(x, y, sizex, sizey, user_data : int; hover : bool) {
        let row = ListRow(pos = int2(x, y), size = int2(sizex, sizey), value = user_data, hover = hover)
        self.draw_row(row)
        if (hover) {
            self.draw_hover(row)
        }
    }

    function draw_hover(row : ListRow) {
        ui_border(row.pos + int2(4, -2), row.size + int2(-8, 2), COLOR_TOOLTIP_BORDER)
    }

    function draw_row(row : ListRow) {
    }

    function row_label(row : ListRow; x : int; text : string; font : Font; width : int) {
        ui_draw_label_ex(text, row.pos + int2(x, 0), int(font), UI_ALIGN_Y_CENTERED, width)
    }
}
