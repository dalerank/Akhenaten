module trade_prices_window

require modal_window

let FIRST_ROW_ENDS = 18

[window(kind=modal_window)]
struct TradePricesWindow : ModalWindow {
    function config(var p : WindowParams) {
        self.place(p, int2(56, 11))
        p.add("background", OuterPanel(size = int2(56, 16)))
        p.add("title", TextCenter(pos = int2(0, 12), size = int2(px(56), 20), text = loc(54, 21),
            font = Font.large_black_on_light))
        for (row, y in fixed_array(1, 2), fixed_array(72, 162)) {
            p.add("buyers_pay{row}", Text(pos = int2(26, y), text = loc(54, 23), font = Font.normal_black_on_light))
            p.add("sellers_receive{row}", Text(pos = int2(26, y + 20), text = loc(54, 22),
                font = Font.normal_black_on_light))
        }
        p.add("back", Label(margin = Margin(bottom = -35), size = int2(px(56), 20), align = "center",
            text = loc(13, 1), font = Font.normal_black_on_light))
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
