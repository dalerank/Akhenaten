module advisor_religion_window

require advisor_window

let FESTIVAL_ADVICE_FROM = fixed_array(0, 10, 20, 31)
let MONTHS = 12

[window(kind=advisor_window)]
struct AdvisorReligionWindow : AdvisorWindow {
    shown_festival : int = -1

    function config(var ui : WindowParams) {
        ui {
            self.add_advisor(ui, Advisor.religion, 9, "message_overseer_temples")

            Text title {
                pos = (60, 12)
                text = loc(59, 0)
                font = Font.large_black_on_light
            }

            Text nogods_text {
                pos = (60, 256)
                text = loc(59, 43)
                wrap = 520
                multiline = true
                font = Font.normal_black_on_light
            }

            self.caption(ui, "temple_header", int2(180, 32), loc(59, 5))
            self.caption(ui, "complex_header", int2(170, 46), loc(59, 2))
            self.caption(ui, "tempe_header", int2(250, 46), loc(59, 1))
            self.caption(ui, "shrine_header", int2(320, 46), loc(28, 150))
            self.caption(ui, "months_header", int2(390, 18), loc(59, 6))
            self.caption(ui, "since_header", int2(400, 32), loc(59, 8))
            self.caption(ui, "fest_header", int2(390, 46), loc(59, 7))
            self.caption(ui, "mood_header", int2(460, 46), loc(59, 3))

            InnerPanel inner_panel {
                pos = (32, 60)
                size = (36, 13)
            }

            ScrollableList gods_list {
                pos = (38, 66)
                size = (35, 13)
                view_items = MAX_GODS
                buttons_size_y = 40
                buttons_margin_x = 0
                buttons_margin_y = 0
                text_padding_x = 0
                text_padding_y = 0
                draw_paneling = false
                onrender_item = "on_row"
                onclick_event = "god_click"
            }

            Text advice_text {
                pos = (60, 273)
                wrap = 512
                font = Font.normal_black_on_light
                multiline = true
            }

            InnerPanel fest_inner_panel {
                pos = (48, 320)
                size = (34, 6)
            }

            Image fest_icon {
                pos = (460, 323)
                pack = Pack.unloaded
                id = 21
                offset = 15
            }

            Label fest_months_last {
                pos = (112, 328)
                font = Font.normal_white_on_dark
            }

            TextCenter planed_festival {
                pos = (102, 352)
                font = Font.normal_black_on_dark
            }

            Button hold_festival_btn {
                pos = (102, 346)
                size = (300, 24)
                text = loc(58, 16)
            }

            Text festival_advice {
                pos = (56, 373)
                wrap = 400
                font = Font.normal_white_on_dark
                multiline = true
            }

            HelpButton button_help {}
        }
    }

    function caption(var ui : WindowParams; name : string; pos : int2; text : string) {
        ui {
            Text "{name}" {
                pos = pos
                text = text
                font = Font.normal_black_on_light
            }
        }
    }

    function init() {
        super.init()
        let gods_enabled = game_gods_enabled()
        w.nogods_text.enabled = !gods_enabled
        w.gods_list.clear_items()
        if (gods_enabled) {
            for (god in 0..MAX_GODS) {
                w.gods_list.add_item("", god)
            }
            self.show_festival()
        }
    }

    function draw_background() {
        if (game_gods_enabled() && shown_festival != city().festival_size) {
            self.show_festival()
        }
    }

    function show_festival() {
        shown_festival = city().festival_size
        let planned = shown_festival != 0
        w.fest_months_last.text = "{city().months_since_festival} {loc(8, 5)} {loc(58, 15)}"
        w.hold_festival_btn.enabled = !planned
        if (planned) {
            let months_left = city().festival_months_left
            let last = length(FESTIVAL_ADVICE_FROM) - 1
            w.planed_festival.text = "{loc(58, 34)} {loc(160, (city().month + months_left) % MONTHS)}"
            w.festival_advice.text = loc(295, FESTIVAL_ADVICE_FROM[min(shown_festival, last)] + months_left - 1)
        } else {
            w.planed_festival.text = ""
            w.festival_advice.text = loc(58, 18 + festival_advice(city().months_since_festival))
        }
        let enhanced = enhanced_religion_text()
        let advice = loc(59, 9 + religion_advice())
        w.advice_text.text = empty(enhanced) ? advice : "{advice}\n{enhanced}"
    }

    function on_god_click(user_data : int) {
        open_window("god_description_window", user_data)
    }

    function on_hold_festival_btn() {
        if (city_count_total_buildings(int(BuildingType.festival_square)) == 0) {
            ui_dialog_show_ok("#popup_dialog_no_festival_square", "")
        } elif (city().festival_size == 0) {
            emit(event_show_window(id = "hold_festival_window"))
        }
    }

    function draw_hover(row : ListRow) {
        ui_border(row.pos + int2(4, -4), row.size - int2(8, 4), COLOR_TOOLTIP_BORDER)
    }

    function draw_row(row : ListRow) {
        let god = row.value
        let status = god_status(god)
        let font = status == 0 ? Font.normal_white_on_dark : Font.normal_yellow
        draw_text(loc(157, god), row.pos + int2(2, 0), font)
        draw_text(loc(187, status), row.pos + int2(62, 0), font)
        draw_text(loc(158, god), row.pos + int2(2, 20), Font.normal_black_on_dark)
        if (status == 0) {
            for (x in fixed_array(162, 227, 292, 352, 422)) {
                draw_text("-", row.pos + int2(x, 0), font)
            }
            return
        }
        let god_complexes = int(god_complex(god))
        let temples = int(god_temple(god))
        let complexes = scenario_building_allowed(god_complexes) ? "{city_count_active_buildings(god_complexes)}" : "-"
        draw_text(complexes, row.pos + int2(162, 0), font)
        draw_text("{city_count_active_buildings(temples)} ({city_count_total_buildings(temples)})",
            row.pos + int2(227, 0), font)
        draw_text("{city_count_active_buildings(int(god_shrine(god)))}", row.pos + int2(292, 0), font)
        draw_text("{god_months_since_festival(god)}", row.pos + int2(352, 0), font)
        draw_text(loc(59, 20 + god_mood(god) / 10), row.pos + int2(422, 0), font)
        draw_signs(row.pos, 34, god_wrath_bolts(god) / 20)
        draw_signs(row.pos, 33, god_happy_ankhs(god) / 20)
    }
}

function draw_signs(pos : int2; icon, count : int) {
    for (i in 0..count) {
        ui_draw_image(image_id(Pack.general, 129, icon), pos + int2(502 + 10 * i, -3))
    }
}

function religion_advice() : int {
    let least_happy = city_religion_least_happy_god()
    let angry = least_happy >= 0 && least_happy < MAX_GODS
    if (angry && god_wrath_bolts(least_happy) > 4) {
        return 6 + least_happy
    }
    let required = houses_requiring().religion != 0
    let demand = house_demands().religion
    return (
        demand == 1 ? (required ? 1 : 0)
        : demand == 2 || demand == 3 ? demand
        : !required ? 4
        : angry ? 6 + least_happy
        : 5
    )
}

function festival_advice(months : int) : int {
    return months <= 1 ? 0 : months > 30 ? 6 : 1 + (months - 1) / 6
}

function enhanced_religion_text() : string {
    let cults = game_feature("gameplay_enhanced_local_cults") ? local_cults_text() : ""
    let rite = game_feature("gameplay_enhanced_festival_calendar") ? upcoming_rite_text() : ""
    return empty(cults) ? rite : empty(rite) ? cults : "{cults} — {rite}"
}

function local_cults_text() : string {
    city_local_cults_refresh()
    var text = ""
    for (cult in 1..city_local_cults_count() + 1) {
        if (!city_local_cults_is_unlocked(cult)) {
            continue
        }
        let name = loc("#local_cult_{city_local_cults_name(cult)}")
        let state = city_local_cults_is_active(cult) ? " ({city_local_cults_appeased_months(cult)}m)" : "*"
        text = empty(text) ? "{name}{state}" : "{text}, {name}{state}"
    }
    return empty(text) ? "" : "{loc("#local_cults_header")}: {text}"
}

function upcoming_rite_text() : string {
    for (ahead in 0..MONTHS) {
        let month = (city().month + ahead) % MONTHS
        let rite = city_local_cults_next_rite_id(month)
        if (!empty(rite) && !(ahead == 0 && rite_celebrated(month))) {
            return "{loc("#festival_calendar_upcoming")}: {rite}"
        }
    }
    return ""
}
