require tests/integral_test

struct TextBody {
    text : string = "x"
    pos : int2
    size : int2 = int2(20)
    body : string
    border : int = 3
}

struct NumberBody {
    text : string = "y"
    pos : int2
    size : int2 = int2(20)
    body : int = 2
}

struct PlainButton {
    text : string = "z"
    pos : int2
    size : int2 = int2(20)
    body : bool
    border : bool
}

[export]
function run_test() {
    check_equal(call_record_native("ui_draw_button", TextBody()), 0, "a button with a text and a number")
    check_equal(call_record_native("ui_draw_button", NumberBody()), 0, "a button with a number")
    check_equal(call_record_native("ui_draw_button", PlainButton()), 0, "a button without border and body")
}
