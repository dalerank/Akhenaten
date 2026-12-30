#include "empire_city.h"
#include "empire/empire.h"
#include "empire_object.h"
#include "game/game_config.h"
#include "core/image_ids.h"
#include "game/localization.h"
#include "das/das_vm.h"
#include "core/config_registry.h"
#include "scenario/mission_config.h"
#include "scenario/scenario_event_manager.h"

#include <algorithm>
#include <vector>

const e_empire_city_tokens_t ANK_CONFIG_ENUM(e_empire_city_tokens);
const e_luxury_kind_tokens_t ANK_CONFIG_ENUM(e_luxury_kind_tokens);
stable_array<empire_city_name_t> DAS_CONFIG_TABLE(empire_city_names);
empire_city_text_groups_t DAS_CONFIG_TABLE(empire_city_text_groups);
empire_city_images_t DAS_CONFIG_TABLE(empire_city_images);

struct empire_city_type_change {
    e_event_subtype event;
    e_empire_city from;
    e_empire_city to;
};
// OG city_status_new_type: a city whose type has no row for the event is left alone.
static std::vector<empire_city_type_change> empire_city_type_changes;
static das_table_reset reset_empire_city_type_changes([] { empire_city_type_changes.clear(); });

image_desc empire_city_images_t::for_type(e_empire_city type, bool expanded) const {
    image_desc desc;
    switch (type) {
    case EMPIRE_CITY_OURS:
        desc = (expanded && ours_expanded.valid()) ? ours_expanded : ours;
        break;
    case EMPIRE_CITY_PHARAOH_TRADING:
        desc = pharaoh_trading.valid() ? pharaoh_trading : pharaoh;
        break;
    case EMPIRE_CITY_PHARAOH:
        desc = pharaoh.valid() ? pharaoh : pharaoh_trading;
        break;
    case EMPIRE_CITY_EGYPTIAN_TRADING:
        desc = egyptian_trading;
        break;
    case EMPIRE_CITY_EGYPTIAN:
        desc = egyptian.valid() ? egyptian : egyptian_trading;
        break;
    case EMPIRE_CITY_FOREIGN_TRADING:
        desc = foreign_trading.valid() ? foreign_trading : egyptian_trading;
        break;
    case EMPIRE_CITY_FOREIGN:
        desc = foreign.valid() ? foreign : foreign_trading;
        if (!desc.valid()) {
            desc = egyptian_trading;
        }
        break;
    default:
        break;
    }

    if (!desc.valid()) {
        // Group 169 city block: frame 0 = empire_bits_00057 (ours), +6 egyptian trading.
        if (type == EMPIRE_CITY_OURS) {
            desc = image_desc::resolve("pharaoh_general/empire_bits_00057");
        } else if (type == EMPIRE_CITY_FOREIGN || type == EMPIRE_CITY_FOREIGN_TRADING) {
            desc = image_desc::resolve("pharaoh_general/empire_bits_00066");
        } else {
            desc = image_desc::resolve("pharaoh_general/empire_bits_00063");
        }
    }
    return desc;
}

int empire_city_images_t::image_id(e_empire_city type, bool expanded) const {
    image_desc desc = for_type(type, expanded);
    const int id = desc.tid();
    return id > 0 ? id : 0;
}

void empire_city::remove_trader(int figure_id) {
    for (int i = 0; i < 3; i++) {
        if (trader_figure_ids[i] == figure_id)
            trader_figure_ids[i] = 0;
    }
    trader_blocked = 0;
}

bool empire_city::can_trade() const {
    // Cannot trade if city is under siege
    if (months_under_siege > 0) {
        return false;
    }

    switch (type) {
        case EMPIRE_CITY_PHARAOH_TRADING:
        case EMPIRE_CITY_EGYPTIAN_TRADING:
        case EMPIRE_CITY_FOREIGN_TRADING:
        return true;
    }

    return false;
}

void empire_city::clear_trade_resources() {
    std::fill_n(sells_resource, RESOURCES_MAX, false);
    std::fill_n(buys_resource, RESOURCES_MAX, false);
}

bool empire_city::shows_as_trade_city_on_map() const {
    // Original draws every in-use empire city (trading and non-trading).
    // Trade UI stays gated by can_trade() / is_open — not by visibility.
    return in_use != 0;
}

bool empire_city::is_selectable_on_empire_map() const {
    return in_use != 0;
}

trade_route &empire_city::get_route() {
    return empire().get_route(route_id);
}

const trade_route &empire_city::get_route() const {
    return empire().get_route(route_id);
}

const empire_object *empire_city::get_empire_object() const {
    return empire().get_object(empire_object_id);
}

const full_empire_object *empire_city::get_full_empire_object() const {
    return empire().get_full_object(empire_object_id);
}

int empire_city::get_free_slot(int max_traders) const {
    for (int i = 0; i < max_traders; i++) {
        if (!trader_figure_ids[i]) {
            return i;
        }
    }
    return -1;
}

int empire_city::get_free_slot() const {
    return get_free_slot((int)std::size(trader_figure_ids));
}

// OG trader_size: the route limits of the goods traded, averaged and rounded up.
int empire_city::trader_size() const {
    const trade_route& route = get_route();
    int resources = 0;
    int size = 0;
    for (e_resource r = RESOURCES_MIN; r < RESOURCES_MAX; ++r) {
        if (!(buys_resource[r] || sells_resource[r]) || route.limit(r) <= 0) {
            continue;
        }
        ++resources;
        const int limit = route.limit(r, trade_route::e_limit_base_only);
        if (limit > empire_trade_rules.trader_limit_medium) {
            size += 3;
        } else if (limit > empire_trade_rules.trader_limit_small) {
            size += 2;
        } else if (limit > 0) {
            size += 1;
        }
    }
    if (resources > 1) {
        size = (size + resources - 1) / resources;
    }
    return size;
}

// OG free_trader_slot, with trader_size capped by the empire config instead of a fixed 3.
int empire_city::free_trader_slot() const {
    const int size = trader_size();
    if (size <= 0 || trader_blocked != 0) {
        return -1;
    }
    const int cap = std::clamp<int>(empire_trade_rules.max_traders_per_city, 0, (int)std::size(trader_figure_ids));
    return get_free_slot(std::min(size, cap));
}

void empire_city::add_type_change(e_event_subtype event, e_empire_city from, e_empire_city to) {
    empire_city_type_changes.push_back({event, from, to});
}

bool empire_city::change_type(e_event_subtype event) {
    for (const empire_city_type_change& change : empire_city_type_changes) {
        if (change.event == event && change.from == type) {
            type = change.to;
            return true;
        }
    }
    return false;
}

void empire_city::load_mission_config(const mission_city_t& config) {
    type = config.kind;
    route_id = std::clamp(config.route, 0, empire_t::MAX_ROUTES - 1);
    is_open = config.is_open;
    is_sea_trade = config.by_sea;
    trader_entry_delay_override = config.trader_entry_delay;
    ship_movement_delay_min = config.ship_movement_delay.x;
    ship_movement_delay_max = config.ship_movement_delay.y;

    if (!config.sells.empty() || !config.produces.empty()) {
        std::fill_n(sells_resource, RESOURCES_MAX, false);
        for (const mission_goods_t& goods : config.sells) {
            sells_resource[goods.resource] = true;
        }
        for (const e_resource resource : config.produces) {
            sells_resource[resource] = true;
        }
    } else if (config.buys.empty()) {
        clear_trade_resources();
    }
    if (!config.buys.empty()) {
        std::fill_n(buys_resource, RESOURCES_MAX, false);
        for (const mission_goods_t& goods : config.buys) {
            buys_resource[goods.resource] = true;
        }
    }
}

bstring32 empire_city::get_display_name(int nid) {
    const int text_group = !!game_features::gameui_empire_city_old_names ? empire_city_text_groups.old_names
                                                                         : empire_city_text_groups.new_names;

    return localization().get_string(text_group, nid);
}

const trade_route& empire_city_handle::get_route() const {
    auto city = empire().city(handle);
    return empire().get_route(city->route_id);
}

trade_route& empire_city_handle::get_route() {
    auto city = empire().city(handle);
    return empire().get_route(city->route_id);
}

bool empire_city_handle::buys_resource(e_resource r) const {
    return ref().buys_resource[r];
}

bool empire_city_handle::sells_resource(e_resource r) const {
    return ref().sells_resource[r];
}

void empire_city_handle::remove_trader(figure_id fid) {
    ref().remove_trader(fid);
}

void empire_city_handle::set_under_siege(uint8_t months) {
    ref().set_under_siege(months);
}

bool empire_city_handle::valid() const {
    return empire().city(handle) != nullptr;
}

xstring empire_city_handle::name() const {
    if (!valid()) {
        return {};
    }
    const int group = !!game_features::gameui_empire_city_old_names ? 195 : 21;
    pcstr name = (pcstr)localization().get_string(group, ref().name_id);
    return xstring(name);
}

empire_city& empire_city_handle::ref() {
    return *empire().city(handle);
}

const empire_city& empire_city_handle::ref() const {
    return *empire().city(handle);
}

empire_city& empire_city_handle::operator*() {
    return *empire().city(handle);
}
