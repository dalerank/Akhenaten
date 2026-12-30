module advisor_imperial_window

require advisor_window

let DISTANT_BATTLE = -1

[window(kind=advisor_window)]
struct AdvisorImperialWindow : AdvisorWindow {
    chosen : int

    function config(var ui : WindowParams) {
        ui {
            self.add_advisor(ui, Advisor.kingdom, 2, "message_overseer_political")

            Header header_label { pos = (60, 17) }

            Label rating_label {
                pos = (60, 42)
                font = Font.normal_black_on_light
            }

            Multiline rating_advice {
                pos = (60, 64)
                size = (px(36), 20)
                wrap = px(35)
                font = Font.normal_black_on_light
                textfn = "rating_advice_text"
            }

            InnerPanel inner_panel {
                pos = (32, 110)
                size = (36, 13)
            }

            ScrollableList requests_list {
                pos = (38, 116)
                size = (35, 14)
                view_items = 5
                buttons_size_y = 45
                buttons_margin_x = 0
                buttons_margin_y = 0
                text_padding_x = 0
                text_padding_y = 0
                draw_paneling = false
                onrender_item = "on_row"
                onclick_event = "click_item"
            }

            InnerPanel bottom_panel {
                pos = (64, 324)
                size = (32, 6)
            }

            Header player_rank {
                pos = (72, 332)
                textfn = "rank_text"
            }

            Button donate_to_city {
                pos = (320, 330)
                size = (250, 20)
                text = loc(52, 2)
                tooltip = loc(68, 96)
                font = Font.normal_white_on_dark
            }

            Button send_gift {
                pos = (320, 352)
                size = (250, 20)
                text = loc(52, 49)
                tooltip = loc(68, 133)
                font = Font.normal_white_on_dark
            }

            Label personal_savings {
                pos = (72, 374)
                textfn = "savings_text"
            }

            Label money_lost {
                pos = (272, 374)
                text = "0 {loc(52, 79)}"
            }

            Label no_requests {
                margin = Margin(left = 40, centery = 0)
                text = "#no_requests"
            }

            Button salary_rank {
                pos = (70, 392)
                size = (500, 24)
                tooltip = loc(68, 97)
                textfn = "salary_text"
                font = Font.normal_white_on_dark
            }

            HelpButton button_help {}
        }
    }

    function init() {
        super.init()
        w.header_label.text = "{loc("#advisor_imperial_political_overseer_for")} {dynasty_name()}"
        w.rating_label.text = "{loc(52, 0)} {city().kingdom_rating}"
    }

    function rating_advice_text() : string {
        return loc(52, city().kingdom_rating / 5 + 22)
    }

    function rank_text() : string {
        return loc(32, city_player_rank())
    }

    function savings_text() : string {
        return "{loc(52, 1)} {ratings().personal_savings} {loc("#top_menu_funds")}"
    }

    function salary_text() : string {
        return "{loc(52, player_salary_rank() + 4)} {player_salary_amount()} {loc(52, 3)}"
    }

    function draw() {
        let first = empire_has_distant_battle() && !army().dispatched ? DISTANT_BATTLE : 0
        let requests = max(imperial_visible_request_count(), first == DISTANT_BATTLE ? 1 : 0)
        w.no_requests.enabled = requests == 0
        if (w.requests_list.items_count == requests) {
            return
        }
        w.requests_list.clear_items()
        for (i in 0..requests) {
            w.requests_list.add_item("", i == 0 ? first : i)
        }
    }

    function draw_hover(row : ListRow) {
        ui_button_border(row.pos + int2(2), row.size - int2(4), false)
    }

    function draw_row(row : ListRow) {
        if (row.value == DISTANT_BATTLE) {
            self.draw_distant_battle(row.pos)
        } else {
            self.draw_request(row.pos, kingdom_request(row.value))
        }
    }

    function draw_distant_battle(pos : int2) {
        let strength = distant_battle_enemy_strength()
        ui_draw_resource_icon(pos + int2(7), int(Resource.troops))
        draw_text("{loc(52, 72)} {loc(21, imperial_distant_battle_city_name_id())}", pos + int2(30, 7),
            Font.normal_white_on_dark)
        draw_text("{loc(52, strength < 46 ? 73 : strength < 89 ? 74 : 75)} {loc(8, 4)} {army().months_until_battle}",
            pos + int2(30, 25), Font.normal_white_on_dark)
    }

    function draw_request(pos : int2; request : ScenarioRequest) {
        if (request.event_id < 0) {
            return
        }
        let good = int(request.resource)
        ui_draw_resource_icon(pos + int2(7), good)
        draw_text("{city_resource_stack_proper_quantity(good, request.goods)} {loc(23, good)}", pos + int2(30, 7),
            Font.normal_white_on_dark)
        draw_text("{loc(8, 4)} {request.months_to_comply} {loc(12, 2)}", pos + int2(310, 7), Font.normal_white_on_dark)
        let in_deben = request.resource == Resource.deben
        let stored = in_deben ? city_finance_treasury() : city_yards_stored(good)
        let shown = in_deben ? stored : city_resource_stack_proper_quantity(good, stored)
        let enough = stored >= (in_deben ? request.amount : request.goods)
        draw_text("{shown} {loc(52, in_deben ? 44 : 43)}", pos + int2(30, 25), Font.normal_white_on_dark)
        draw_text(enough ? loc(52, 47) : loc("#ui_unable_to_fulfill_request"), pos + int2(310, 25),
            enough ? Font.normal_yellow : Font.normal_white_on_dark)
    }

    function on_click_item(user_data : int) {
        if (user_data == DISTANT_BATTLE) {
            emit(event_player_dispatch_distant_battle(reserved = 0))
            return
        }
        let request & = unsafe(kingdom_request(user_data))
        if (request.event_id < 0) {
            return
        }
        chosen = user_data
        if (request.resource != Resource.troops) {
            city_military_clear_kingdome_service()
        } elif (army().months_until_battle > 0 && army().months_to_travel_forth == 0) {
            self.send_troops()
            return
        }
        if (has_requested(request)) {
            w.ask_yesno("#popup_dialog_send_goods", "send_request")
        } else {
            ui_dialog_show_ok(loc(5, 31), loc(5, 30))
        }
    }

    function send_troops() {
        if (army().battalions_in_service > 0) {
            w.ask_yesno("#popup_dialog_send_troops", "send_request")
        } else {
            ui_dialog_show_ok(loc(5, 41), loc(5, 6))
        }
    }

    function on_send_request() {
        emit(event_player_request_dispatch(index = chosen))
    }

    function on_donate_to_city() {
        emit(event_show_window(id = "donate_to_city_window"))
    }

    function on_send_gift() {
        emit(event_show_window(id = "gift_to_kingdome_window"))
    }

    function on_salary_rank() {
        emit(event_show_window(id = "set_salary_window"))
    }
}

function has_requested(request : ScenarioRequest) : bool {
    if (request.resource == Resource.deben) {
        return city_finance_treasury() >= request.amount
    }
    return city_resource_stored(int(request.resource)) >= request.goods
}
