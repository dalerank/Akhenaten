module cartpusher_walker

require cart_walker

[figure(type=cart_pusher)]
struct CartpusherWalker : CartWalker {
    function config(var p : figure_cartpusher_static_params) {
        p.cart_config()
        p {
            record_path = true

            animations {
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.cart_pusher) }
            }

            wait_on_calculate_destination = 30
        }
    }

    function action_phrase() : string {
        let action = int(f.action_state)
        if (action == int(CartpusherAction.wait_for_ferry) || action == int(CartpusherAction.getting_food)
                || action == int(CartpusherAction.getting_resource)) {
            return "cartpusher_road_too_long"
        } elif (action == int(CommonAction.recalculate) || action == int(CartpusherAction.initial)) {
            return "cartpusher_i_have_no_destination"
        } elif (action == int(CartpusherAction.at_warehouse) || action == int(CartpusherAction.at_granary)
                || action == int(CartpusherAction.at_workshop) || action == int(CartpusherAction.at_recruiter)
                || action == int(CartpusherAction.at_warehouse_legacy) || action == int(CartpusherAction.at_granary_legacy)
                || action == int(CartpusherAction.at_workshop_legacy) || action == int(CartpusherAction.unloading_gold)) {
            return "cartpusher_have_no_place_for_goods"
        } elif (action == int(CartpusherAction.returning) || action == int(CartpusherAction.returning_legacy)
                || action == int(CartpusherAction.returning_empty) || action == int(CartpusherAction.returning_with_food)) {
            return "cartpusher_back_to_home"
        } elif (action == int(CartpusherAction.delivering_to_warehouse) || action == int(CartpusherAction.delivering_to_granary)
                || action == int(CartpusherAction.delivering_to_workshop) || action == int(CartpusherAction.delivering_to_recruiter)
                || action == int(CartpusherAction.delivering_to_warehouse_legacy) || action == int(CartpusherAction.delivering_to_granary_legacy)
                || action == int(CartpusherAction.delivering_to_workshop_legacy) || action == int(CartpusherAction.delivering_gold)
                || action == int(CartpusherAction.delivering_resource)) {
            return "cartpusher_delivering_items"
        }
        return ""
    }
}
