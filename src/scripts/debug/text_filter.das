module text_filter

require engine_natives

let CLEAR_BUTTON_WIDTH = 100.0

struct TextFilter {
    id : string
    text : string

    function const matches(value : string) : bool {
        return empty(text) || find(to_lower(value), to_lower(text)) >= 0
    }

    function draw() {
        imgui_text("Filter:")
        imgui_same_line()
        imgui_next_width(imgui_free_width() - CLEAR_BUTTON_WIDTH)
        text = imgui_input_text(id, text)
        imgui_same_line()
        if (imgui_button("Clear")) {
            text = ""
        }
        imgui_keep_text(id, text)
    }
}

function text_filter(id : string) : TextFilter {
    return TextFilter(id = id, text = imgui_kept_text(id))
}
