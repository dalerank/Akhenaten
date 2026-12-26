module victory_window

require window_base
require game/city/victory

let CONTINUE_SHORT_MONTHS = 24
let CONTINUE_LONG_MONTHS = 60
let EARLY_CAMPAIGN_RANKS = 10
let CONTINUE_FROM_RANK = 2

[window(kind=window)]
struct WindowVictoryDialog : WindowBase {
    function config(var p : WindowParams) {
        p.pos = int2(sw(-px(34)) / 2, sh(-px(15)) / 2)
        p.draw_underlying = true
        p.add("background", OuterPanel(size = int2(34, 15)))
        self.add_line(p, "title_early", 16, 34, loc(62, 0), Font.large_black_on_light)
        self.add_line(p, "subtitle_early", 47, 34, loc(62, 2), Font.normal_black_on_light)
        self.add_line(p, "next_mission", 66, 34, "", Font.large_black_on_light)
        self.add_line(p, "title_campaign_end", 16, 32, "", Font.large_black_on_light)
        p.add("desc_campaign_end", Multiline(pos = int2(16, 47), size = int2(480, 120), text = loc(62, 26),
            font = Font.normal_black_on_light, enabled = false))
        self.add_choice(p, "btn_accept", 112, 3)
        self.add_choice(p, "btn_continue_2", 144, 4)
        self.add_choice(p, "btn_continue_5", 176, 5)
        self.add_choice(p, "btn_lost", 96, 6)
    }

    function add_line(var p : WindowParams; name : string; y, blocks : int; text : string; font : Font) {
        p.add(name, TextCenter(pos = int2(0, y), size = int2(px(blocks), 20), text = text, font = font,
            enabled = false))
    }

    function add_choice(var p : WindowParams; name : string; y, text_id : int) {
        p.add(name, LargeButton(pos = int2(32, y), size = int2(480, 20), text = loc(62, text_id),
            font = Font.normal_black_on_dark, enabled = false))
    }

    function init() {
        log_marker("window_show:window_victory_dialog")
        let rank = mission().rank
        let custom = mission().mode != ScenarioMode.normal
        let won = city_victory().state == VictoryState.won
        let early = won && (rank < EARLY_CAMPAIGN_RANKS || custom)
        let ended = won && !early
        let may_continue = won && (rank >= CONTINUE_FROM_RANK || custom)

        w.title_early.enabled = early
        w.subtitle_early.enabled = early
        w.next_mission.enabled = early
        w.title_campaign_end.enabled = ended
        w.desc_campaign_end.enabled = ended
        w.btn_accept.enabled = won
        w.btn_continue_2.enabled = may_continue
        w.btn_continue_5.enabled = may_continue
        w.btn_lost.enabled = !won

        if (early) {
            w.next_mission.text = loc(32, rank + 1)
        } elif (ended) {
            w.title_campaign_end.text = dynasty_name()
        }
        if (won) {
            w.btn_accept.text = loc(62, early ? 3 : 27)
        }
    }

    function continue_city(months : int) {
        continue_governing(months)
        ui_window_city_show()
        city_victory_reset()
        music_update()
    }

    function on_btn_accept() {
        ui_window_city_show()
    }

    function on_btn_continue_2() {
        self.continue_city(CONTINUE_SHORT_MONTHS)
    }

    function on_btn_continue_5() {
        self.continue_city(CONTINUE_LONG_MONTHS)
    }

    function on_btn_lost() {
        ui_window_city_show()
    }
}
