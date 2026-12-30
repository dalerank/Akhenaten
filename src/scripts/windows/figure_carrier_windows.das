module figure_carrier_windows

require figure_info_window
require ../figures/walker_actions.das

struct GoodsCarrierWindow : FigureInfoWindow {
    function config(var ui : WindowParams) {
        super.config(ui)
        self.add_rich_text(ui, "typename", int2(92, 139))
        self.add_rich_text(ui, "items", int2(102, 158), int2(px(29), 20))
        self.add_phrase(ui, 180, px(22))
    }

    function draw_background() {
        self.show_figure()
        self.show_goods()
    }

    function show_goods() {
        w.items.text = carried_goods_text(object_info().figure)
    }

    function type_text(f : Figure) : string {
        return type_with_home(f)
    }
}

[window(kind=figure_info_window)]
struct FigureHunterInfoWindow : GoodsCarrierWindow {
    function config(var ui : WindowParams) {
        super.config(ui)
        ui.add_related(FigureType.ostrich_hunter)
        ui.add_related(FigureType.antelope_hunter)
        ui.add_related(FigureType.birds_hunter)
    }
}

struct CartWindow : GoodsCarrierWindow {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)

            Text debug_stuck {
                pos = (120, 260)
                font = Font.normal_black_on_dark
                wrap = px(22)
                multiline = true
            }
        }
    }

    function show_goods() {
        super.show_goods()
        w.debug_stuck.text = stuck_text(object_info().figure)
    }
}

[window(kind=figure_info_window)]
struct FigureCarrierInfoWindow : CartWindow {
    function config(var ui : WindowParams) {
        super.config(ui)
        ui.add_related(FigureType.cart_pusher)
        ui.add_related(FigureType.storageyard_cart)
    }
}

[window(kind=figure_info_window)]
struct FigureDockerInfoWindow : CartWindow {
    function config(var ui : WindowParams) {
        super.config(ui)
        ui.add_related(FigureType.docker)
    }

    function show_goods() {
        super.show_goods()
        if (int(object_info().figure.action_state) == int(DockerAction.idling)) {
            w.items.text = ""
        }
    }
}

[window(kind=figure_info_window)]
struct FigureMarketBuyerWindow : FigureInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)
            ui.add_related(FigureType.market_buyer)

            ResourceIcon resource_image { pos = (240, 92) }

            self.add_text(ui, "resource_text", int2(92, 170))
        }
    }

    function init(figure_id : int) {
        super.init(figure_id)
        w.resource_image.resource = object_info().figure.resource
    }

    function draw_background() {
        self.show_figure()
        w.resource_text.text = loc(buyer_tip(int(object_info().figure.action_state)))
    }
}

function buyer_tip(action : int) : string {
    return (action == int(MarketBuyerAction.going_to_storage) ? "#market_buyer_collecting"
        : action == int(MarketBuyerAction.returning) ? "#market_buyer_returning_to" : "#market_buyer_idle")
}

let DIRECTION_REROUTE = 9
let DIRECTION_CAN_NOT_REACH = 10

function stuck_text(f : Figure) : string {
    if (!f.valid) {
        return ""
    }
    let id = int(f.id)
    let watchdog = figure_get_movement_watchdog(id)
    if (watchdog <= 0 && int(f.direction) != DIRECTION_CAN_NOT_REACH) {
        return ""
    }
    return "STUCK: Watchdog={watchdog} | {cart_action_name(int(f.action_state))} | {stuck_reason(f)}"
}

function cart_action_name(action : int) : string {
    return (
        action == 8 ? "Recalculating route"
        : action == 9 ? "Delivering goods"
        : action == 10 ? "Delivering food"
        : action == 11 ? "Delivering gold"
        : action == 20 ? "Initial state"
        : action == 21 ? "To warehouse"
        : action == 22 ? "To granary"
        : action == 23 ? "To workshop"
        : action == 27 ? "Returning home"
        : action == 51 ? "Delivering resource"
        : action == 53 ? "Returning empty"
        : action == 54 ? "Getting food"
        : action == 57 ? "Getting resource"
        : "Unknown action"
    )
}

function stuck_reason(f : Figure) : string {
    let direction = int(f.direction)
    if (direction == DIRECTION_REROUTE) {
        return "Rerouting..."
    }
    if (direction == DIRECTION_CAN_NOT_REACH) {
        return "Cannot reach destination"
    }
    if (!figure_is_on_previous_tile(int(f.id))) {
        return ""
    }
    return int(f.wait_ticks) > 0 ? "Waiting at building" : "Blocked - no movement"
}
