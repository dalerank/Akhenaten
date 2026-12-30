module kingdom_windows

require modal_window
require advisors
require game/city/kingdom

let SALARY_RANKS = 11
let MANSION_WIDTH = 464

struct SalaryWindow : ListWindow {
    function add_salaries(var ui : WindowParams) {
        ui {
            self.place(ui, int2(24, 25))

            OuterPanel background { size = (24, 25) }

            ResourceIcon resource_icon {
                pos = (16, 16)
                resource = Resource.deben
            }

            TextCenter title {
                pos = (48, 16)
                size = (px(24) - 64, 20)
                text = loc(52, 15)
                font = Font.large_black_on_light
            }

            ScrollableList salary_ranks {
                pos = (16, 48)
                size = (22, 15)
                view_items = SALARY_RANKS
                buttons_size_y = 20
                buttons_margin_x = 4
                buttons_margin_y = 12
                text_padding_x = 0
                text_padding_y = 0
                onrender_item = "on_row"
                onclick_event = "click_item"
            }

            Text explanation_text {
                pos = (16, 304)
                size = (px(22), -1)
                wrap = px(22)
                font = Font.normal_black_on_light
                multiline = true
            }

            Button btn_cancel {
                margin = Margin(centerx = -80, bottom = -40)
                size = (160, 20)
                text = loc(13, 4)
            }
        }
    }

    function init() {
        let won = city().mission_won
        w.salary_ranks.clear_items()
        w.salary_ranks.readonly = won
        for (rank in 0..SALARY_RANKS) {
            w.salary_ranks.add_item("", rank)
        }
        w.explanation_text.text = loc(52, won ? 77 : player_salary_rank() <= city_player_rank() ? 76 : 71)
    }

    function draw_row(row : ListRow) {
        self.row_label(row, 32, "{loc(52, row.value + 4)}: {rank_salary(row.value)} {loc("#top_menu_funds")}",
            Font.normal_white_on_dark, row.size.x - 40)
    }

    function on_click_item(user_data : int) {
        emit(event_player_set_salary(rank = user_data))
        window_go_back()
    }

    function on_btn_cancel() {
        window_go_back()
    }
}

[window(kind=modal_window)]
struct SetSalaryWindow : SalaryWindow {
    function config(var ui : WindowParams) {
        ui {
            Background background_image {
                pack = Pack.unloaded
                id = 11
            }

            self.add_salaries(ui)
        }
    }
}

[window(kind=modal_window)]
struct SetSalaryWindowMansion : SalaryWindow {
    function config(var ui : WindowParams) {
        self.add_salaries(ui)
    }

    function init() {
        let offset = object_info().offset
        w.pos = int2(clamp(offset.x + MANSION_WIDTH / 2 - 200, 0, max(0, sw(-px(24)))),
            clamp(offset.y, 0, max(0, sh(-px(25)))))
        super.init()
    }
}

let EVERYTHING = 1000000

[window(kind=modal_window)]
struct DonateToCityWindow : ModalWindow {
    function config(var ui : WindowParams) {
        ui {
            self.place(ui, int2(32, 10))

            Background background_image {
                pack = Pack.unloaded
                id = 11
            }

            OuterPanel background { size = (32, 10) }

            ResourceIcon resource_icon {
                pos = (16, 16)
                resource = Resource.deben
            }

            TextCenter title {
                pos = (48, 16)
                size = (px(32) - 64, 20)
                text = loc(52, 16)
                font = Font.large_black_on_light
            }

            InnerPanel amounts_panel {
                pos = (48, 48)
                size = (26, 4)

                for (amount, slot in fixed_array(0, 500, 2000, 5000, EVERYTHING), 0..5) {
                    let button_name = amount == EVERYTHING ? "btn_all" : "btn_{amount}"
                    Button "{button_name}" {
                        pos = (16 + 80 * slot, 8)
                        size = (64, 20)
                        param1 = amount
                        onclick_event = "set_amount"
                        text = amount == EVERYTHING ? loc(52, 19) : "{amount}"
                        font = Font.normal_white_on_dark
                    }
                }
            }

            Text hint_label {
                pos = (64, 88)
                text = loc(52, 17)
                font = Font.normal_white_on_dark
            }

            ArrowDown arrow_down { pos = (176, 82) }
            ArrowUp arrow_up { pos = (200, 82) }

            Label amount_value {
                pos = (256, 88)
                textfn = "amount_text"
            }

            Button btn_donate {
                pos = (80, 123)
                size = (160, 20)
                text = loc(52, 18)
            }

            Button btn_cancel {
                pos = (272, 123)
                size = (160, 20)
                text = loc(13, 4)
            }
        }
    }

    function init() {
        self.on_set_amount(city().donate_amount)
    }

    function amount_text() : string {
        return "{city().donate_amount}"
    }

    function on_set_amount(param1 : int) {
        emit(event_player_set_donation_amount(amount = param1))
    }

    function on_arrow_down() {
        self.on_set_amount(city().donate_amount - 10)
    }

    function on_arrow_up() {
        self.on_set_amount(city().donate_amount + 10)
    }

    function on_btn_donate() {
        emit(event_player_donate_to_city(amount = city().donate_amount))
        show_advisors()
    }

    function on_btn_cancel() {
        show_advisors()
    }
}

let GIFTS = fixed_array("modest", "generous", "lavish")
let GIFT_NAMES = 51

[window(kind=modal_window)]
struct GiftToKingdomeWindow : ModalWindow {
    function config(var ui : WindowParams) {
        ui {
            self.place(ui, int2(30, 15))

            Background background_image {
                pack = Pack.unloaded
                id = 11
            }

            OuterPanel background { size = (30, 15) }

            Header title {
                pos = (0, 15)
                size = (px(30), 20)
                text = "#ui_gift_to_kingdome_window_title"
                align = "center"
            }

            ResourceIcon deben_icon {
                pos = (15, 15)
                resource = Resource.gold
            }

            TextCenter last_gift {
                pos = (0, 45)
                size = (px(30), 20)
                textfn = "last_gift_text"
            }

            TextCenter cant_send_gifts {
                margin = Margin(left = 16, bottom = -85)
                size = (px(28), -1)
                text = "#ui_gift_cannot_afford_savings"
                multiline = true
            }

            InnerPanel panel {
                pos = (16, 70)
                size = (28, 5)

                for (name, size in GIFTS, 0..GIFT_SIZES) {
                    Label "lb_{name}" {
                        pos = (16, 10 + 20 * size)
                        text = "#ui_gift_label_{name}"
                    }

                    Link "link_{name}" {
                        pos = (100, 5 + 20 * size)
                        size = (250, 20)
                        font = Font.normal_white_on_dark
                        param1 = size
                        onclick_event = "choose_gift"
                    }
                }
            }

            Button send_gift {
                margin = Margin(left = 20, bottom = -40)
                size = (260, 20)
                textfn = "send_text"
            }

            Button button_close {
                margin = Margin(right = -180, bottom = -40)
                size = (160, 20)
                text = "#TR_BUTTON_CANCEL"
            }
        }
    }

    function init() {
        set_gift_costs(kingdom().personal_savings)
        for (name, size in GIFTS, 0..GIFT_SIZES) {
            w.element("link_{name}").text = self.gift_text(size)
            w.element("link_{name}").readonly = !can_send_gift(size)
        }
        let can_send = can_send_gift(0)
        w.cant_send_gifts.enabled = !can_send
        w.send_gift.readonly = !can_send
        w.send_gift.darkened = can_send ? 0 : 1
        self.on_choose_gift(can_send_gift(1) && !can_send_gift(2) ? 1 : 0)
    }

    function gift_text(size : int) : string {
        if (!can_send_gift(size)) {
            return loc("#ui_unable_to_fulfill_request")
        }
        let present & = unsafe(gift(kingdom(), size))
        return "{loc(52, GIFT_NAMES + GIFT_ITEMS * size + present.item)} ({present.cost} db)"
    }

    function last_gift_text() : string {
        return "{loc("#ui_gift_time_since_last")} {kingdom().months_since_gift} {loc(8, 4)}"
    }

    function send_text() : string {
        return loc("#ui_gift_dispatch_{GIFTS[kingdom().chosen_gift]}")
    }

    function on_choose_gift(param1 : int) {
        kingdom().chosen_gift = param1
        for (name, size in GIFTS, 0..GIFT_SIZES) {
            w.element("link_{name}").selected = size == param1
        }
    }

    function on_send_gift() {
        if (can_send_gift(kingdom().chosen_gift)) {
            emit(event_send_gift_to_kingdome(gift_size = kingdom().chosen_gift))
            show_advisors()
        }
    }

    function on_button_close() {
        window_go_back()
    }
}
