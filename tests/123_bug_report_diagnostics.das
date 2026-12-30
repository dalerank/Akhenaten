require tests/integral_test
require strings

let LINE = "bug_report_diag_marker_207"

[export]
function run_test() {
    log_info(LINE)
    check(find(game_recent_log_tail(80), LINE) >= 0, "the last lines of the log have the line just written")
}
