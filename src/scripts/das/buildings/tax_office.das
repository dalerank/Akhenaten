module tax_office

require service public
require ../figures/walker_actions.das

struct Config {
    min_deben_to_send : int = 100
    max_deben_to_send : int = 400
}

let settings = Config()

struct TaxOffice : ServiceBuilding {
    function spawn_figure() {
        if (!b.common_spawn_figure_trigger(int(b.params().min_houses_coverage), BuildingSlot.service)) {
            return
        }
        if (palace_sends_tax_collectors()) {
            b.create_roaming_figure(FigureType.tax_collector, int(TaxCollectorAction.created), BuildingSlot.service)
        }
    }

    function update_month() {
        b.base_update_month()
        if (!game_feature("gameplay_change_new_tax_collection_system") || b.has_figure(BuildingSlot.cartpusher)) {
            return
        }
        let deben = int(b.deben_storage)
        if (!b.has_road_access || deben <= settings.min_deben_to_send) {
            return
        }
        let sent = min(deben / 100 * 100, settings.max_deben_to_send)
        var cart = b.create_cartpusher(Resource.gold, sent, int(CartpusherAction.initial), BuildingSlot.cartpusher)
        b.deben_storage = uint16(deben - sent)
        if (cart != null) {
            cart.sender_building_id = b.id
        }
    }
}
