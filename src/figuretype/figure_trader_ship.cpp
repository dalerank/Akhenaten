#include "figure_trader_ship.h"

#include "figure/figure.h"
#include "empire/trader_handler.h"
#include "empire/empire_traders.h"
#include "figure_shipwreck.h"
#include "building/building_dock.h"
#include "game/game_config.h"
#include "empire/empire.h"
#include "game/game_events.h"
#include "city/city_message.h"
#include "grid/figure.h"
#include "city/city_figures.h"
#include "core/console_command.h"
#include "widget/debug_console.h"
#include "core/object_property.h"
#include "figuretype/figure_docker.h"
#include "scenario/scenario.h"
#include "js/js_register.h"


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

// OG trade_ship_done_trading: leave after 10 consecutive all-dockers-idle ticks while moored.
constexpr uint8_t TRADE_SHIP_IDLE_TICKS_MAX = 10;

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
    building* b = destination();
    building_dock *dock_b = (b->state == BUILDING_STATE_VALID) ? b->dcast_dock() : nullptr;
    if (!dock_b) {
        return TRADE_SHIP_BUYING;
    }

    const auto &dock = dock_b->runtime_data();
    for (int i = 0; i < 3; i++) {
        figure* f = figure_get(dock.docker_ids[i]);
        if (!dock.docker_ids[i] || f->state != FIGURE_STATE_ALIVE)
            continue;

        switch (f->action_state) {
        case ACTION_1_DOCKER_IMPORT_QUEUE:
        case ACTION_3_DOCKER_IMPORT_GOING_TO_WAREHOUSE:
        case ACTION_6_DOCKER_IMPORT_RETURNING:
        case ACTION_7_DOCKER_IMPORT_AT_WAREHOUSE:
            return TRADE_SHIP_BUYING;

        case ACTION_2_DOCKER_EXPORT_QUEUE:
        case ACTION_4_DOCKER_EXPORT_GOING_TO_WAREHOUSE:
        case ACTION_5_DOCKER_EXPORT_RETURNING:
        case ACTION_9_DOCKER_EXPORT_AT_WAREHOUSE:
            return TRADE_SHIP_SELLING;
        }
    }
    return TRADE_SHIP_NONE;
}

bool figure_trade_ship::lost_queue() {
    building* b = destination();

    building_dock *dock_b = (b->state == BUILDING_STATE_VALID) ? b->dcast_dock() : nullptr;
    if (!dock_b) {
        return true;
    }

    const auto &dock = dock_b->runtime_data();
    if (b->num_workers > 0 && dock.trade_ship == id()) {
        return false;
    }

    return true;
}

bool figure_trade_ship::done_trading() {
    building* b = destination();
    auto& d = runtime_data();
    building_dock *dock = (b->state == BUILDING_STATE_VALID && b->num_workers > 0) ? b->dcast_dock() : nullptr;
    if (!dock) {
        return true;
    }
    for (const int docker_id : dock->runtime_data().docker_ids) {
        if (!docker_id) {
            continue;
        }
        figure *docker = figure_get(docker_id);
        if (docker->state == FIGURE_STATE_ALIVE && docker->action_state != ACTION_0_DOCKER_IDLING) {
            return false;
        }
    }
    if (++d.failed_dock_attempts < TRADE_SHIP_IDLE_TICKS_MAX) {
        return false;
    }
    d.failed_dock_attempts = TRADE_SHIP_IDLE_TICKS_MAX + 1;
    return true;
}

void figure_trade_ship::try_next_dock(bool clear_dock) {
    const int dock_id = base.destination_building_id;
    auto& d = runtime_data();

    if (clear_dock) {
        building *b = building_get(dock_id);
        if (b) {
            auto *dock = b->dcast_dock();
            if (dock && dock->runtime_data().trade_ship == id()) {
                dock->runtime_data().trade_ship = 0;
            }
        }
    }

    const int idx = building_dock_og_index(dock_id);
    d.ship_dock_index = (uint8_t)(idx + 1);
    d.failed_dock_attempts = 0;
    base.destination_building_id = 0;

    if (d.ship_dock_index < 10) {
        advance_action(ACTION_110_TRADE_SHIP_CREATED);
        base.wait_ticks = 0;
        return;
    }

    runtime_data().trader.back_to_city();
    advance_action(ACTION_115_TRADE_SHIP_LEAVING, scenario().map.river_exit_point);
    base.wait_ticks = 0;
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

int figure_trade_ship::import_budget_remaining(e_resource r) const {
    const auto& d = runtime_data();
    for (const auto& slot : d.import_budgets) {
        if (slot.resource == (uint8_t)r) {
            return slot.remaining_chunks;
        }
    }
    return 0;
}

void figure_trade_ship::consume_import_budget(e_resource r) {
    auto& d = runtime_data();
    for (auto& slot : d.import_budgets) {
        if (slot.resource == (uint8_t)r && slot.remaining_chunks > 0) {
            slot.remaining_chunks--;
            return;
        }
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
    // map_get_free_destination_dock (trade_ship != 0 with a dead figure id).
    auto* dock = destination()->dcast_dock();
    if (dock && dock->runtime_data().trade_ship == id()) {
        dock->runtime_data().trade_ship = 0;
    }
}

void figure_trade_ship::figure_action() {
    //    is_ghost = false;
    base.allow_move_type = EMOVE_DEEPWATER;
    //    figure_image_increase_offset(12);
    //    cart_image_id = 0;
    auto& d = runtime_data();
    switch (action_state()) {
    case ACTION_110_TRADE_SHIP_CREATED: {
        int cargo = max_capacity();
        if (empire_trader_ignore_total_bag()) {
            int budget_units = 0;
            for (const auto &slot : d.import_budgets) {
                if (slot.resource != 0) {
                    budget_units += (int)slot.remaining_chunks * 100;
                }
            }
            if (budget_units > 0) {
                cargo = budget_units;
            }
        }
        load_resource(base.resource_id, cargo);
        d.amount_bought = 0;
        //            is_ghost = true;
        base.wait_ticks++;
        if (base.wait_ticks > 20) {
            base.wait_ticks = 0;
            auto free_dock = map_get_free_destination_dock(id());
            if (free_dock.bid) {
                set_destination(free_dock.bid);
                base.action_state = ACTION_111_TRADE_SHIP_GOING_TO_DOCK;
                base.destination_tile = free_dock.tile;
                break;
            } 
            
            auto queued_dock = map_get_queue_destination_dock(id());
            if (queued_dock.bid) {
                set_destination(queued_dock.bid);
                base.action_state = ACTION_113_TRADE_SHIP_GOING_TO_DOCK_QUEUE;
                base.destination_tile = queued_dock.tile;
                break;
            }

            advance_action(ACTION_115_TRADE_SHIP_LEAVING, scenario().map.river_exit_point);
        }
        base.animctx.frame = 0;
        break;
    }

    case ACTION_111_TRADE_SHIP_GOING_TO_DOCK:
        base.move_ticks(1);
        base.height_adjusted_ticks = 0;
        if (direction() == DIR_FIGURE_NONE) {
            base.action_state = ACTION_112_TRADE_SHIP_MOORED;
        } else if (direction() == DIR_FIGURE_REROUTE) {
            route_remove();
        } else if (direction() == DIR_FIGURE_CAN_NOT_REACH) {
            poof();
            if (!message_manager().get_category_count(MESSAGE_CAT_BLOCKED_DOCK)) {
                events::emit(event_message{ true, "message_navigation_impossible", 0, 0, SOURCE_LOCATION });
                message_manager().increase_category_count(MESSAGE_CAT_BLOCKED_DOCK);
            }
        }

        if (destination()->state != BUILDING_STATE_VALID) {
            try_next_dock(false);
        } else if (auto *dock = destination()->dcast_dock()) {
            const bool smart = game_features::gameplay_change_dock_smart_routing.to_bool();
            if (smart && !dock->accepts_ship(id())) {
                // Orders changed mid-approach (Accept none / goods flipped off).
                if (dock->runtime_data().trade_ship == id()) {
                    dock->runtime_data().trade_ship = 0;
                }
                auto free_dock = map_get_free_destination_dock(id());
                if (free_dock.bid) {
                    set_destination(free_dock.bid);
                    base.destination_tile = free_dock.tile;
                    route_remove();
                    base.wait_ticks = 0;
                } else {
                    auto queued = map_get_queue_destination_dock(id());
                    if (queued.bid) {
                        set_destination(queued.bid);
                        base.action_state = ACTION_113_TRADE_SHIP_GOING_TO_DOCK_QUEUE;
                        base.destination_tile = queued.tile;
                        route_remove();
                        base.wait_ticks = 0;
                    } else {
                        runtime_data().trader.back_to_city();
                        advance_action(ACTION_115_TRADE_SHIP_LEAVING, scenario().map.river_exit_point);
                        base.wait_ticks = 0;
                    }
                }
            } else if (smart) {
                // Strictly better free pier opened (e.g. player specialized another dock).
                base.wait_ticks++;
                if (base.wait_ticks > 40) {
                    base.wait_ticks = 0;
                    const int cur_score = dock->match_score_for_ship(id());
                    auto better = map_get_better_free_destination_dock(id(), cur_score);
                    if (better.bid && better.bid != dock->id()) {
                        set_destination(better.bid);
                        base.destination_tile = better.tile;
                        route_remove();
                    }
                }
            }
        }
        break;

    case ACTION_112_TRADE_SHIP_MOORED: {
        const int ship_dock_id = base.destination_building_id;
        if (lost_queue()) {
            try_next_dock(true);
        } else if (auto *dock = destination() ? destination()->dcast_dock() : nullptr;
                   dock && game_features::gameplay_change_dock_smart_routing.to_bool()
                   && !dock->accepts_ship(id())) {
            // Smart: orders no longer match — leave instead of idling.
            d.failed_dock_attempts = 0;
            runtime_data().trader.back_to_city();
            advance_action(ACTION_115_TRADE_SHIP_LEAVING, scenario().map.river_exit_point);
            if (dock->runtime_data().trade_ship == id()) {
                dock->runtime_data().trade_ship = 0;
            }
            dock->runtime_data().queued_docker_id = 0;
            dock->runtime_data().num_ships = 0;
            base.destination_building_id = 0;
        } else if (done_trading()) {
            building* dst = building_get(ship_dock_id);
            if (dst) {
                if (auto *dock = dst->dcast_dock()) {
                    dock->runtime_data().queued_docker_id = 0;
                    dock->runtime_data().num_ships = 0;
                }
            }
            try_next_dock(true);
        }

        building *orient_b = building_get(ship_dock_id);
        if (orient_b) {
            switch (orient_b->orientation) {
            case 0: base.direction = DIR_2_BOTTOM_RIGHT; break;
            case 1: base.direction = DIR_4_BOTTOM_LEFT; break;
            case 2: base.direction = DIR_6_TOP_LEFT; break;
            default: base.direction = DIR_0_TOP_RIGHT; break;
            }
        }

        base.animctx.frame = 0;
        message_manager().reset_category_count(MESSAGE_CAT_BLOCKED_DOCK);
        break;
    }

    case ACTION_113_TRADE_SHIP_GOING_TO_DOCK_QUEUE:
        base.move_ticks(1);
        base.height_adjusted_ticks = 0;
        if (direction() == DIR_FIGURE_NONE) {
            base.action_state = ACTION_114_TRADE_SHIP_ANCHORED;
        } else if (direction() == DIR_FIGURE_REROUTE) {
            route_remove();
        } else if (direction() == DIR_FIGURE_CAN_NOT_REACH) {
            poof();
        } else {
            // Free pier opened while sailing to the queue — take it.
            base.wait_ticks++;
            if (base.wait_ticks > 40) {
                base.wait_ticks = 0;
                auto free_dock = map_get_free_destination_dock(id());
                if (free_dock.bid) {
                    set_destination(free_dock.bid);
                    base.action_state = ACTION_111_TRADE_SHIP_GOING_TO_DOCK;
                    base.destination_tile = free_dock.tile;
                    route_remove();
                } else if (auto *dock = destination()->dcast_dock();
                           dock && game_features::gameplay_change_dock_smart_routing.to_bool()
                           && !dock->accepts_ship(id())) {
                    auto queued = map_get_queue_destination_dock(id());
                    if (queued.bid) {
                        set_destination(queued.bid);
                        base.destination_tile = queued.tile;
                        route_remove();
                    } else {
                        runtime_data().trader.back_to_city();
                        advance_action(ACTION_115_TRADE_SHIP_LEAVING, scenario().map.river_exit_point);
                    }
                }
            }
        }
        break;

    case ACTION_114_TRADE_SHIP_ANCHORED:
        base.wait_ticks++;
        if (base.wait_ticks > 40) {
            auto free_dock = map_get_free_destination_dock(id());
            if (free_dock.bid) {
                set_destination(free_dock.bid);
                base.action_state = ACTION_111_TRADE_SHIP_GOING_TO_DOCK;
                base.destination_tile = free_dock.tile;
                break;
            }

            // Free pier busy — move/reseat in queue if a free wait/reid exists.
            auto queue_dock = map_get_queue_destination_dock(id());
            if (queue_dock.bid && map_figure_id_get(queue_dock.tile) != id()) {
                set_destination(queue_dock.bid);
                base.action_state = ACTION_113_TRADE_SHIP_GOING_TO_DOCK_QUEUE;
                base.destination_tile = queue_dock.tile;
            }
            base.wait_ticks = 0;
        }
        base.animctx.frame = 0;
        break;

    case ACTION_115_TRADE_SHIP_LEAVING:
        base.destination_building_id = 0;
        if (do_goto(base.destination_tile, TERRAIN_USAGE_ANY)) {
            base.action_state = ACTION_110_TRADE_SHIP_CREATED;
            runtime_data().trader.back_to_city();
            poof();
        } else if (direction() == DIR_FIGURE_CAN_NOT_REACH) {
            runtime_data().trader.back_to_city();
            poof();
        }

        break;
    }
}

void figure_trade_ship::debug_show_properties() {
    auto& d = runtime_data();
    game_debug_show_property("trader_id", d.trader.handle);
    game_debug_show_property("empire_city_id", d.empire_city.handle);
    game_debug_show_property("trade_ship_failed_dock_attempts", d.failed_dock_attempts);
    game_debug_show_property("ship_dock_index", d.ship_dock_index);
    game_debug_show_property("trader_amount_bought", d.amount_bought);
}

void figure_trade_ship::kill() {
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
    // Idle timeout is tick-based in done_trading() (OG); no day counter.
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
