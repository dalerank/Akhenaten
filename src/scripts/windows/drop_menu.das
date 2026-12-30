module drop_menu

require modal_window public

let CLOSED = -1
let MENU_BAR_HEIGHT = 30
let MENU_ITEM_HEIGHT = 20
let MENU_HEADER_POS = int2(10, 6)
let MENU_HEADER_SPACING = 16
let MENU_ITEM_INDENT = 8
let MENU_MIN_BLOCKS = 10

struct DropMenu : ModalWindow {
    opened : int = CLOSED
    item_clicked : bool
    headers : array<int2>

    function config(var ui : WindowParams) {
        ui {
            allow_rmb_goback = true

            Dummy background { size = (sw(0), sh(0)) }
        }
    }

    function section() : string {
        return ""
    }

    function init() {
        item_clicked = false
    }

    function clear() {
        opened = CLOSED
        item_clicked = false
    }

    function dismiss() {
        let shown = ui_window_is(self.section())
        self.clear()
        if (shown) {
            window_go_back()
        }
    }

    function forget_closed() {
        if (opened != CLOSED && !ui_window_is(self.section())) {
            self.clear()
        }
    }

    function open(tab : int) {
        opened = tab
        ui_set_tooltip("")
        if (!ui_window_is(self.section())) {
            window_show_by_id(self.section())
        }
    }

    function place_headers(names : array<string>; widest : Font) : int {
        headers.clear()
        var x = MENU_HEADER_POS.x
        for (name in names) {
            let right = x + ui_text_width(name, int(widest))
            headers.push(int2(x, right))
            x = right + MENU_HEADER_SPACING
        }
        return x - MENU_HEADER_SPACING
    }

    function header_at_mouse(padding, height : int) : int {
        let mouse = mouse_pos()
        if (mouse.y >= 0 && mouse.y < height) {
            for (span, tab in headers, count()) {
                if (mouse.x >= span.x - padding && mouse.x < span.y + padding) {
                    return tab
                }
            }
        }
        return CLOSED
    }

    function hovered_header() : int {
        return self.header_at_mouse(0, MENU_BAR_HEIGHT)
    }

    function show_hand() {
        if (self.hovered_header() != CLOSED) {
            ui_cursor(CursorLook.hand)
        }
    }

    function draw_rows(texts : array<string>; top : int) : int {
        var width = 0
        for (text in texts) {
            width = max(width, ui_text_width(text, int(Font.normal_yellow)))
        }
        let blocks = max((width + 16) / 16 + 1, MENU_MIN_BLOCKS)
        let left = headers[opened].x
        ui_unbordered_panel(left, MENU_BAR_HEIGHT, blocks, (length(texts) + 1) * MENU_ITEM_HEIGHT / 16)

        for (text, row in texts, count()) {
            let y = top + row * MENU_ITEM_HEIGHT
            let hovered = mouse_in(int2(left, y - 2), int2(px(blocks), 19))
            if (ui_button_clicked(text, int2(left + MENU_ITEM_INDENT, y),
                int2(px(blocks) - MENU_ITEM_INDENT, MENU_ITEM_HEIGHT),
                hovered ? Font.normal_yellow : Font.normal_black_on_light,
                UI_NO_BODY | UI_NO_BORDER | UI_ALIGN_Y_CENTERED, "")) {
                item_clicked = true
                return row
            }
        }
        return -1
    }

    function handle_input() {
        if (input_go_back_requested()) {
            self.dismiss()
            return
        }
        let tab = self.hovered_header()
        if (tab != CLOSED) {
            opened = tab
        }
        if (!mouse_released(MOUSE_LEFT)) {
            return
        }
        if (item_clicked) {
            item_clicked = false
        } else {
            self.dismiss()
        }
    }

    function on_go_back() {
        self.dismiss()
    }
}

function mouse_in(pos, size : int2) : bool {
    let mouse = mouse_pos()
    return mouse.x >= pos.x && mouse.x < pos.x + size.x && mouse.y >= pos.y && mouse.y < pos.y + size.y
}
