#include "figure_trader_ship.h"

#include "figure/figure.h"
#include "empire/trader_handler.h"
#include "empire/empire_traders.h"
#include "figure_shipwreck.h"
#include "building/building_dock.h"
#include "das/das_vm.h"
#include "game/game_config.h"
#include "empire/empire.h"
#include "game/game_events.h"
#include "city/city_figures.h"
#include "core/console_command.h"
#include "core/object_property.h"
#include "scenario/scenario.h"
#include "core/config_registry.h"


const e_trade_ship_action_tokens_t ANK_CONFIG_ENUM(e_trade_ship_action_tokens)

REPLICATE_STATIC_PARAMS_FROM_CONFIG(figure_trade_ship);

int figure_trade_ship::max_capacity() const {
    const uint16_t snap = runtime_data().capacity;
    if (snap > 0) {
        return snap;
    }
    // Legacy / unset runtime: do not follow live flag (spawn-only policy).
    return current_params().max_capacity;
}

void ANK_PERMANENT_CALLBACK(event_trade_ship_arrival, ev) {
    tile2i river_entry = scenario().map.river_entry_point;

    auto* emp_city = empire().city(ev.cid);

    if (!emp_city || !emp_city->in_use) {
        empire_traders().remove_trader(ev.tid);
        return;
    }

    // Find first available trader slot
    const int empire_trader_index = emp_city->get_free_slot();
    if (empire_trader_index == -1) {
        empire_traders().remove_trader(ev.tid);
        return;
    }

    auto f = figure_create(FIGURE_TRADE_SHIP, river_entry, DIR_0_TOP_RIGHT);
    auto ship = f->dcast<figure_trade_ship>();
    if (!ship) {
        empire_traders().remove_trader(ev.tid);
        return;
    }
    ship->runtime_data().empire_city = empire_city_handle{ emp_city->name_id };
    ship->advance_action(ACTION_110_TRADE_SHIP_CREATED);
    ship->base.allow_move_type = EMOVE_DEEPWATER;
    ship->base.wait_ticks = 10;
    ship->runtime_data().trader = empire_trader_handle{ ev.tid };
    ship->runtime_data().ship_dock_index = 0;
    ship->runtime_data().failed_dock_attempts = 0;
    ship->populate_import_budgets();

    emp_city->trader_figure_ids[empire_trader_index] = ship->id();
}

declare_console_command_p(sink_all_ships) {
    figure_valid_do([] (figure &f) {
        f.dcast()->kill();
    }, make_array(FIGURE_TRADE_SHIP, FIGURE_FISHING_BOAT));
}

int figure_trade_ship::is_trading() const {
    return das_vm().script_call("ship_trade_rule", {bvariant((int32_t)base.id)}).as_int32();
}

void figure_trade_ship::populate_import_budgets() {
    auto& d = runtime_data();
    for (auto& slot : d.import_budgets) {
        slot.resource = 0;
        slot.remaining_chunks = 0;
    }

    auto* emp_city = empire().city(d.empire_city.handle);
    if (!emp_city) {
        return;
    }

    const resource_list importable = empire().importable_resources_from_city(d.empire_city.handle);
    auto& route = emp_city->get_route();

    const bool per_good = empire_trader_ignore_total_bag();
    const int per_good_chunks = empire_trader_per_good_cap() / 100;

    // Total weight = sum of per-resource yearly trade limits across all importable goods.
    int total_weight = 0;
    for (const auto& r : resource_list::all) {
        if (importable[r.type]) {
            total_weight += route.limit(r.type);
        }
    }

    if (total_weight <= 0) {
        return;
    }

    const int total_chunks = max_capacity() / 100;  // 1200 / 100 = 12 (TC / legacy shared pool)
    int slot_idx = 0;
    for (const auto& r : resource_list::all) {
        if (slot_idx >= VISIT_BUDGET_SLOTS) {
            break;
        }
        if (!importable[r.type]) {
            continue;
        }
        const int weight = route.limit(r.type);
        int chunks;
        if (per_good) {
            // New Era: up to 1600 of each good, still capped by yearly route limit chunks.
            chunks = std::min(per_good_chunks, weight / 100);
        } else {
            // Proportional share, floored to a whole 100-unit chunk.
            chunks = (weight * total_chunks) / total_weight;
        }
        if (chunks <= 0) {
            continue;
        }
        d.import_budgets[slot_idx].resource = (uint8_t)r.type;
        d.import_budgets[slot_idx].remaining_chunks = (uint8_t)std::min(chunks, 255);
        slot_idx++;
    }
}

void figure_trade_ship::on_create() {
    figure_carrier::on_create();
    runtime_data().ship_dock_index = 0;
    runtime_data().failed_dock_attempts = 0;
    runtime_data().capacity = game_features::gameplay_change_trader_capacity_1600.to_bool()
        ? 1600
        : current_params().max_capacity;
}

void figure_trade_ship::on_destroy() {
    figure_carrier::on_destroy();
    empire_city().remove_trader(id());

    // Release the empire-side trader slot. complete_trade() only fires when state
    // reaches estate_returning_home — if the ship dies via kill(), demolished dock,
    // or any path that skips back_to_city(), is_active stays true forever and the
    // route fills up to its 2-trader cap with ghosts.
    auto& trader = empire_traders().traders[runtime_data().trader.handle];
    trader.is_active = false;

    // Release the dock slot. Otherwise the next ship is rejected by
    // seek_free_dock in dock_ships.das (trade_ship != 0 with a dead figure id).
    auto* dock = destination()->dcast_dock();
    if (dock && dock->runtime_data().trade_ship == id()) {
        dock->runtime_data().trade_ship = 0;
    }
}

void figure_trade_ship::figure_action() {
    das_vm().figure_call(DAS_FIGURE_ACTION, base);
}

void figure_trade_ship::kill() {
    if (!is_alive()) {
        return;
    }

    auto dock = destination()->dcast_dock();

    if (dock) {
        auto &d = dock->runtime_data();
        d.trade_ship = 0;
    }

    base.set_home(0);
    base.wait_ticks = 0;
    figure_shipwreck::create(tile());
    figure_carrier::kill();
}

void figure_trade_ship::update_animation() {
    pcstr anim_key = "walk";
    switch (action_state()) {
    case ACTION_114_TRADE_SHIP_ANCHORED:
    case ACTION_112_TRADE_SHIP_MOORED:
        anim_key = "idle";
        break;

    case FIGURE_ACTION_149_CORPSE:
        anim_key = "death";
        break;
    }

    image_set_animation(anim_key);
}

void figure_trade_ship::poof() {
    figure_carrier::poof();
}

void figure_trade_ship::update_day() {
    // Idle timeout is tick-based in is_done() of trade_ship.das (OG); no day counter.
}

bvariant figure_trade_ship::get_property(const xstring& domain, const xstring& name) const {
    if (domain == tags().figure && name == tags().capacity) {
        if (empire_trader_ignore_total_bag()) {
            return bvariant(empire_trader_per_good_cap());
        }
        return bvariant(max_capacity());
    }

    return figure_impl::get_property(domain, name);
}


xstring figure_trade_ship::action_tip() const {
    switch (action_state()) {
    case ACTION_114_TRADE_SHIP_ANCHORED: return "#trader_ship_waiting_free_dock";
    case ACTION_112_TRADE_SHIP_MOORED: return "#trader_ship_docking_trading";
    case ACTION_115_TRADE_SHIP_LEAVING: return "#trader_ship_returning_home";
    default: return "#trader_ship_sailing_dock";
    }

    return "#trade_ship_unknown";
}
