module advisor_chief_window

require advisor_window
require floods_text
require strings

let CHIEF_TOPICS = fixed_array(
    "#chief_adv_sentiment",
    "#chief_adv_migration",
    "#chief_adv_workers",
    "#chief_adv_foodstocks",
    "#chief_adv_foodconsumption",
    "#chief_adv_health",
    "#chief_adv_religion",
    "#chief_adv_finance",
    "#chief_adv_crime",
    "#chief_adv_military",
    "#chief_adv_kingdom",
    "#chief_adv_nilometr"
)

let TONE_FONTS = fixed_array(Font.normal_yellow, Font.normal_white_on_dark, Font.normal_black_on_dark)
let REPORT_WIDTH = 494
let NUMBER_NONE = 0
let NUMBER_PERCENT = 2

struct ReportLine {
    text : string
    font : Font
    topic : int
    title : bool
}

[window(kind=advisor_window)]
struct AdvisorChiefWindow : AdvisorWindow {
    report : array<ReportLine>

    function config(var ui : WindowParams) {
        ui {
            self.add_advisor(ui, Advisor.chief, 11, "message_chief_overseer")

            Label header_label {
                pos = (60, 17)
                text = "#chief_overseer"
                font = Font.large_black_on_light
            }

            ScrollableList chief_report_list {
                pos = (26, 66)
                size = (35, 21)
                view_items = 16
                buttons_size_y = 20
                buttons_margin_x = 0
                buttons_margin_y = 8
                text_padding_x = 0
                text_padding_y = 0
                onrender_item = "on_row"
                onclick_event = "row_click"
            }

            Text click_hint {
                pos = (60, 406)
                text = loc(61, 218)
                font = Font.normal_black_on_light
            }

            HelpButton button_help {}
        }
    }

    function init() {
        super.init()
        report.clear()
        for (topic in 0..int(AdvisorCommentTopic.nilometer)) {
            self.add_topic(topic)
        }
        self.add_nilometer()
        w.chief_report_list.clear_items()
        for (i in 0..length(report)) {
            w.chief_report_list.add_item("", i)
        }
    }

    function add_topic(topic : int) {
        let row & = unsafe(chief_row(unsafe(reinterpret<AdvisorCommentTopic>(topic))))
        report.push(ReportLine(text = loc(CHIEF_TOPICS[topic]), font = Font.normal_white_on_dark, topic = topic,
            title = true))
        self.add_text(chief_row_text(row), TONE_FONTS[row.tone], topic)
        if (row.second_text >= 0) {
            self.add_text(loc(61, row.second_text), Font.normal_black_on_dark, topic)
        }
    }

    function add_nilometer() {
        let topic = int(AdvisorCommentTopic.nilometer)
        if (city().nilometer_hidden) {
            return
        }
        self.add_topic(topic)
        if (game_feature("gameui_enhanced_nilometer") && city().nilometer_shown) {
            self.add_text(flood_phase_text(), Font.normal_black_on_dark, topic)
            self.add_text("{loc("#nilometer_last_prefix")} {flood_quality_text(city().floods_last_quality)}",
                Font.normal_black_on_dark, topic)
        }
    }

    function add_text(text : string; font : Font; topic : int) {
        var line = ""
        var from = 0
        while (from < length(text)) {
            let space = find(text, " ", from)
            let stop = space < 0 ? length(text) : space
            let word = slice(text, from, stop)
            from = stop + 1
            let longer = empty(line) ? word : "{line} {word}"
            if (!empty(line) && ui_text_width(longer, int(font)) > REPORT_WIDTH) {
                report.push(ReportLine(text = line, font = font, topic = topic))
                line = word
            } else {
                line = longer
            }
        }
        if (!empty(line)) {
            report.push(ReportLine(text = line, font = font, topic = topic))
        }
    }

    function draw_hover(row : ListRow) {
        ui_border(row.pos + int2(4, 0), row.size - int2(8, 0), COLOR_TOOLTIP_BORDER)
    }

    function draw_row(row : ListRow) {
        let line & = unsafe(report[row.value])
        if (line.title) {
            ui_draw_image(image_id(Pack.general, 158, 0), row.pos + int2(8, 4))
        }
        draw_text(line.text, row.pos + int2(35, 3), line.font)
    }

    function on_row_click(user_data : int) {
        let topic = report[user_data].topic
        let text_id = chief_comment(unsafe(reinterpret<AdvisorCommentTopic>(topic))).text
        if (chief_advisor_row_opens_comment(topic) && text_id >= 0) {
            open_window("advisor_comment_window", topic)
        }
    }
}

function chief_row_text(row : ChiefRow) : string {
    var text = loc(61, row.text)
    if (row.cause_text >= 0) {
        text = "{text} {loc(61, row.cause_text)}"
    }
    if (row.number_kind != NUMBER_NONE) {
        text = "{text} {row.number}{row.number_kind == NUMBER_PERCENT ? "%" : ""}"
    }
    return row.suffix_group >= 0 ? "{text} {loc(row.suffix_group, row.suffix_text)}" : text
}

struct TextPanelWindow : ModalWindow {
    function add_panel(var ui : WindowParams; rows : int) {
        ui {
            pos = (sw(-px(40)) / 2, sh(-px(30)) / 2)
            draw_underlying = true
            allow_rmb_goback = true

            OuterPanel background {
                pos = (16, 144)
                size = (38, rows)
            }

            Text text {
                pos = (32, 160)
                wrap = 576
                font = Font.normal_black_on_light
                multiline = true
            }

            TextCenter hint {
                pos = (16, 120 + px(rows))
                size = (608, 20)
                text = loc(13, 1)
                font = Font.normal_black_on_light
            }
        }
    }
}

[window(kind=modal_window)]
struct AdvisorCommentWindow : TextPanelWindow {
    function config(var ui : WindowParams) {
        ui {
            self.add_panel(ui, 11)

            ImageButton advisor_btn {
                pos = (32, 272)
                size = (28, 28)
                pack = Pack.general
                id = 106
                onclick_event = "go_advisor"
                enabled = false
            }
        }
    }

    function commented() : Advisor {
        return chief_comment(unsafe(reinterpret<AdvisorCommentTopic>(w.argument))).advisor
    }

    function init() {
        let advisor = self.commented()
        w.text.text = loc(61, chief_comment(unsafe(reinterpret<AdvisorCommentTopic>(w.argument))).text)
        w.advisor_btn.enabled = advisor_available(advisor)
        w.advisor_btn.image = advisor_portrait(advisor)
    }

    function on_go_advisor() {
        window_go_back()
        show_advisor(self.commented())
    }
}

[window(kind=modal_window)]
struct GodDescriptionWindow : TextPanelWindow {
    function config(var ui : WindowParams) {
        self.add_panel(ui, 13)
    }

    function init() {
        w.text.text = loc(59, 32 + w.argument)
    }
}
