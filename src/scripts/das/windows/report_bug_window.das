module report_bug_window

require window_base

let MIN_DESCRIPTION = 10
let ERROR_LINES = 40
let LOG_LINES = 80

[window(kind=window)]
struct ReportBugWindow : WindowBase {
    function config(var p : WindowParams) {
        p.pos = int2(sw(-px(32)) / 2, sh(-px(20)) / 2)
        p.allow_rmb_goback = true
        p.draw_underlying = true
        p.add("background", OuterPanel(size = int2(32, 20)))
        p.add("title", Text(pos = int2(0, 14), size = int2(px(32), 22), align = "center",
            font = Font.large_black_on_light, text = "#report_bug_title"))
        p.add("lbl_title", Text(pos = int2(16, 44), font = Font.normal_white_on_dark, text = "#report_bug_field_title"))
        p.add("bug_title", Input(pos = int2(16, 60), size = int2(30, 2), max_length = 120))
        p.add("lbl_body", Text(pos = int2(16, 95), font = Font.normal_white_on_dark,
            text = "#report_bug_field_description"))
        p.add("bug_body", Input(pos = int2(16, 116), size = int2(30, 10), max_length = 2000, multiline = true))
        p.add("status", Text(margin = Margin(bottom = -67), size = int2(px(32), 22), align = "center",
            font = Font.normal_white_on_dark))
        p.add("lb_submit", Label(margin = Margin(centerx = -70, bottom = -35), text = "#report_bug_submit_question"))
        p.add("btn_submit", OkButton(margin = Margin(centerx = 0, bottom = -40), onclick_event = "submit"))
        p.add("btn_cancel", CancelButton(margin = Margin(centerx = 50, bottom = -40), onclick_event = "go_back"))
    }

    function on_go_back() {
        window_go_back()
    }

    function on_submit() {
        let title = w.bug_title.value
        let body = w.bug_body.value
        if (empty(title)) {
            w.status.text = "#report_bug_error_no_title"
            return
        }
        if (length(body) < MIN_DESCRIPTION) {
            w.status.text = "#report_bug_error_short_description"
            return
        }
        let report = "{body}{self.diagnostics()}"
        window_go_back()
        game_report_bug(title, report)
    }

    function diagnostics() : string {
        let errors = game_recent_log_errors(ERROR_LINES)
        let log = game_recent_log_tail(LOG_LINES)
        let build = "Version: {game_version()}\nLanguage: {game_language_current()}\n{self.session()}"
        return "\n---\n{build}\n\nRecent errors:\n{self.or_none(errors)}\n\nRecent log:\n{self.or_none(log)}"
    }

    function session() : string {
        if (!game_session_active()) {
            return "Session: menu"
        }
        let loaded = game_session_last_loaded_mission()
        let last = empty(loaded) ? "" : "Last loaded: {loaded}\n"
        return "Session: active\n{last}Scenario id: {mission().id}"
    }

    function or_none(text : string) : string {
        return empty(text) ? "(none)" : text
    }
}
