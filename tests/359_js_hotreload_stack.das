require tests/integral_test

let RELOADS = 20

[export]
function run_test() {
    check(test_js_hotreload_handlers_stack_ok(RELOADS), "the handlers registered again leave nothing on the stack")
    check(test_js_hotreload_file_stack_ok(":empire.js", RELOADS), "a script loaded again leaves nothing on the stack")
}
