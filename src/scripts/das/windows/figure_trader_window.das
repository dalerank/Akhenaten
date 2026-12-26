module figure_trader_window

require figure_info_window

[window(kind=figure_info_window)]
struct FigureTraderInfoWindow : FigureInfoWindow {
    function config(var p : WindowParams) {
        p.add_related(FigureType.trade_ship)
        p.add_related(FigureType.trade_caravan)
        p.add_related(FigureType.trade_caravan_donkey)
        p.add("background", OuterPanel(size = int2(29, 19)))
        p.add("inner_panel", InnerPanel(pos = int2(16, 40), size = int2(27, 12)))
        p.add("bigimage", Image(pos = int2(26, 50), pack = Pack.unloaded, id = 25))
        p.add("name", Text(pos = int2(90, 58), text = "$\{figure.name\}", font = Font.large_black_on_dark))
        self.add_rich_text(p, "typename", int2(92, 86))
        p.add("action", Text(pos = int2(92, 106), text = "($\{figure.action_tip\})", font = Font.normal_yellow))
        self.add_text(p, "capacity", int2(92, 130))
        self.add_text(p, "buy", int2(92, 150))
        self.add_rich_text(p, "buy_text", int2(150, 150))
        self.add_text(p, "sell", int2(92, 170))
        self.add_rich_text(p, "sell_text", int2(150, 170))
        p.add("phrase", Text(pos = int2(90, 200), font = Font.normal_black_on_dark, wrap = px(21), multiline = true,
            scroll = false))
        p.add("button_help", HelpButton())
        p.add("button_close", CloseButton())
        self.add_toolbar_button(p, "show_path", -64)
        self.add_follow_button(p, -90)
    }

    function init(figure_id : int) {
        super.init(figure_id)
        self.show_trade(object_info().figure)
    }

    function draw_background() {
        self.show_figure()
        w.action.text = "({object_info().figure.action_tip})"
    }

    function type_text(f : Figure) : string {
        return "{f.class_name} @Y{f.city_name}&"
    }

    function update_toolbar(f : Figure) {
        if (f.valid) {
            w.show_path.text = f.route_shown ? "P" : "p"
            self.update_follow(f)
        }
    }

    function show_trade(f : Figure) {
        if (!f.is_trader) {
            return
        }
        let limit = loc(trade_limit_per_good() ? "#trader_capacity_per_good" : "#trader_capacity")
        let traded = f.has_traded
        w.capacity.text = "{limit} {f.trade_capacity}"
        w.buy.text = loc(traded ? "#trader_bought" : "#trader_buys")
        w.sell.text = loc(traded ? "#trader_sold" : "#trader_sells")
        w.buy_text.text = traded ? traded_goods(f, true) : wanted_goods(f, true)
        w.sell_text.text = traded ? traded_goods(f, false) : wanted_goods(f, false)
    }
}

function good_icon(good : int) : string {
    return "@I{image_id_resource_icon_int(good)}&"
}

function traded_goods(f : Figure; bought : bool) : string {
    var goods = ""
    for (good in int(Resource.grain)..int(Resource.deben)) {
        let amount = bought ? f.trade_bought(good) : f.trade_sold(good)
        if (amount > 0) {
            goods = "{goods} {good_icon(good)} {amount}  "
        }
    }
    return goods
}

function wanted_goods(f : Figure; bought : bool) : string {
    var goods = ""
    for (good in int(Resource.grain)..int(Resource.deben)) {
        if (bought ? f.trade_city_buys(good) : f.trade_city_sells(good)) {
            goods = "{goods}{good_icon(good)}   "
        }
    }
    return goods
}
