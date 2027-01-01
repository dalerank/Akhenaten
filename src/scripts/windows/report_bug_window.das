module report_bug_window

require window_base
require private_natives

let REPORT_URL = "https://playshhhit.com/akhenaten"
let TIMEOUT_SECONDS = 60
let MAX_LOG_BYTES = 1500000
let MAX_SHOT_BYTES = 4 * 1024 * 1024
let MIN_DESCRIPTION = 10
let ERROR_LINES = 40
let LOG_LINES = 80

[window(kind=window)]
struct ReportBugWindow : WindowBase {
    report_title : string
    report_text : string

    function config(var ui : WindowParams) {
        ui {
            pos = (sw(-px(32)) / 2, sh(-px(20)) / 2)
            allow_rmb_goback = true
            draw_underlying = true

            OuterPanel background { size = (32, 20) }

            Text title {
                pos = (0, 14)
                size = (px(32), 22)
                align = "center"
                font = Font.large_black_on_light
                text = "#report_bug_title"
            }

            Text lbl_title {
                pos = (16, 44)
                font = Font.normal_white_on_dark
                text = "#report_bug_field_title"
            }

            Input bug_title {
                pos = (16, 60)
                size = (30, 2)
                max_length = 120
            }

            Text lbl_body {
                pos = (16, 95)
                font = Font.normal_white_on_dark
                text = "#report_bug_field_description"
            }

            Input bug_body {
                pos = (16, 116)
                size = (30, 10)
                max_length = 2000
                multiline = true
            }

            Text status {
                margin = Margin(bottom = -67)
                size = (px(32), 22)
                align = "center"
                font = Font.normal_white_on_dark
            }

            Label lb_submit {
                margin = Margin(centerx = -70, bottom = -35)
                text = "#report_bug_submit_question"
            }

            OkButton btn_submit {
                margin = Margin(centerx = 0, bottom = -40)
                onclick_event = "submit"
            }

            CancelButton btn_cancel {
                margin = Margin(centerx = 50, bottom = -40)
                onclick_event = "go_back"
            }
        }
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
        self.report_title = title
        self.report_text = "{body}{self.diagnostics()}"
        window_go_back()
        w.send_after_frame("closed")
    }

    function on_closed() {
        if (!http_supported()) {
            self.on_answer(0, "libcurl is not available")
            return
        }
        var fields <- [
            ("kind", "bug"),
            ("title", self.report_title),
            ("text", self.report_text),
            ("build", game_version()),
            ("platform", platform_name()),
            ("lang", game_language_loaded()),
            ("log", log_file_tail(MAX_LOG_BYTES))
        ]
        let shot = screen_png(MAX_SHOT_BYTES)
        if (!empty(shot)) {
            fields.push(("shot", shot))
        }
        w.post_json(REPORT_URL, fields, TIMEOUT_SECONDS, "answer")
    }

    function on_answer(status : int; error : string) {
        let sent = empty(error) && status >= 200 && status < 300
        if (sent) {
            log_info("report_bug: submitted successfully (HTTP {status})")
        } else {
            let reason = empty(error) ? "HTTP {status}" : error
            log_error("report_bug: {reason}")
        }
        send_city_warning(sent ? "#report_bug_sent" : "#report_bug_error")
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
