module trade_prices_window

require modal_window

let FIRST_ROW_ENDS = 18

[window(kind=modal_window)]
struct TradePricesWindow : ModalWindow {
    function config(var ui : WindowParams) {
        ui {
            self.place(ui, int2(56, 11))

            OuterPanel background { size = (56, 16) }

            TextCenter title {
                pos = (0, 12)
                size = (px(56), 20)
                text = loc(54, 21)
                font = Font.large_black_on_light
            }

            for (row, y in fixed_array(1, 2), fixed_array(72, 162)) {
                Text "buyers_pay{row}" {
                    pos = (26, y)
                    text = loc(54, 23)
                    font = Font.normal_black_on_light
                }

                Text "sellers_receive{row}" {
                    pos = (26, y + 20)
                    text = loc(54, 22)
                    font = Font.normal_black_on_light
                }
            }

            Label back {
                margin = Margin(bottom = -35)
                size = (px(56), 20)
                align = "center"
                text = loc(13, 1)
                font = Font.normal_black_on_light
            }
        }
    }

    function draw() {
        var pos = int2(156, 44)
        for (good in int(Resource.grain)..int(Resource.deben)) {
            if (good == FIRST_ROW_ENDS) {
                pos = int2(156, 134)
            }
            if (good == int(Resource.unused12)) {
                continue
            }
            ui_draw_resource_icon(pos, good)
            ui_button_clicked("", pos - int2(7), int2(38, 74), Font.normal_black_on_light, UI_NO_BODY,
                loc(23, good))
            ui_draw_label("{trade_price_buy(good)}", pos + int2(0, 30), int(Font.normal_black_on_light))
            ui_draw_label("{trade_price_sell(good)}", pos + int2(0, 50), int(Font.normal_black_on_light))
            pos.x += 42
        }
    }
}
