#include "empire_traders.h"
#include "city/buildings.h"
#include "core/app_module.h"
#include "game/sim_schedule.h"

#include "empire/empire.h"
#include "empire/empire_object.h"
#include "empire/empire_city.h"
#include "empire/type.h"
#include "graphics/image.h"
#include "graphics/image_groups.h"
#include "graphics/graphics.h"
#include "figuretype/figure_kingdome_trader.h"
#include "figuretype/figure_trader_ship.h"
#include "building/building_dock.h"
#include "core/calc.h"
#include "game/simulation.h"
#include "game/simulation_time.h"
#include "game/game_events.h"
#include "dev/debug.h"
#include "city/city.h"
#include "city/city_figures.h"
#include "core/log.h"
#include "core/random.h"
#include "js/js_register.h"
#include "scenario/empire.h"

empire_traders_manager ANK_VARIABLE_N(g_empire_traders, "empire_traders");

declare_console_command_p(empire_traders_reset) {
    g_empire_traders.clear_all();
    logs::info("Cleared all empire traders");
};

declare_console_command_p(empire_traders_create) {
    int city_id = args.next_int(0);

    const empire_city &city = *g_empire.city(city_id);
    g_empire_traders.create_trader(city.route_id, -1);
};

declare_console_command_p(empire_traders_update) {
    g_empire_traders.update();
    logs::info("Updated all empire traders");
};

void empire_trader::update() {
    if (!is_active) {
        return;
    }

    if (!id) {
        // strange case, should not happens
        is_active = false;
        return;
    }

    if (state == estate_trading) {
        return;
    }

    if (movement_delay > 0) {
        movement_delay--;
        return;
    }

    const map_route_object& route = g_empire.get_route_object(trade_route_id);
    if (!route.in_use || route.num_points == 0) {
        is_active = false;
        return;
    }

    if (is_at_destination()) {
        complete_trade();
        return;
    }

    current_route_point++;
    current_route_point = std::clamp<uint8_t>(current_route_point, 0, route.num_points - 1);
    const auto& point = (state == estate_returning_home)
                            ? route.points[route.num_points - 1 - current_route_point]
                            : route.points[current_route_point];
    current_position = point.p;

    movement_delay = movement_delay_max;
}

bool empire_trader::is_at_destination() const {
    // destination_city_id is uint8_t, so a "< 0" sentinel check is impossible here;
    // an unset/invalid destination is caught by the route checks below instead.
    const map_route_object& route = g_empire.get_route_object(trade_route_id);
    if (!route.in_use || route.num_points == 0) {
        return false;
    }

    return current_route_point >= (route.num_points - 1);
}

bool empire_trader::faces_left() const {
    if (!is_active || is_ship) {
        return false;
    }

    int heading_city_id = destination_city_id;
    if (state == estate_returning_home) {
        heading_city_id = g_empire.get_city_for_trade_route(trade_route_id);
    }
    if (heading_city_id < 0) {
        return false;
    }

    const empire_city *city = g_empire.city(heading_city_id);
    if (!city || !city->in_use) {
        return false;
    }

    const empire_object *obj = city->get_empire_object();
    if (!obj) {
        return false;
    }

    const vec2i target = scenario_empire_is_expanded() ? obj->expanded_pos : obj->pos;
    return target.x < current_position.x;
}

void empire_trader::complete_trade() {
    if (state == estate_moving_to_destination) {
        state = estate_trading;
        current_route_point = 0;

        const map_route_object &route = g_empire.get_route_object(trade_route_id);
        if (route.in_use && route.num_points > 0) {
            current_position = route.points[route.num_points - 1].p;
        }
        movement_delay = 10;

        int city_id = g_empire.get_city_for_trade_route(trade_route_id);
        verify_no_crash(id != 0);

        if (is_ship) {
            events::emit(event_trade_ship_arrival{ city_id, id, SOURCE_LOCATION });
        } else {
            events::emit(event_trade_caravan_arrival{ city_id, id, SOURCE_LOCATION });
        }
        return;
    }

    if (state == estate_returning_home) {
        is_active = false;
    }
}

void empire_traders_manager::reset() {
    traders = {};
    clear_all();
}

void empire_traders_manager::update() {
    for (auto &trader : traders) {
        trader.update();
    }
}

void empire_traders_manager::create_trader(int trade_route_id, int destination_city_id) {
    int traders_on_route = 0;
    for (auto &trader : traders) {
        if (trader.is_active && trader.trade_route_id == trade_route_id) {
            traders_on_route++;
        }
    }

    if (traders_on_route >= empire_trade_rules.max_traders_per_city) {
        return;
    }

    empire_trader* trader = get_free_trader();
    if (!trader) {
        return;
    }

    if (destination_city_id == -1) {
        destination_city_id = g_empire.ourcity().name_id;
    }

    const map_route_object& route = g_empire.get_route_object(trade_route_id);
    trader->trade_route_id = trade_route_id;
    trader->destination_city_id = destination_city_id;
    trader->current_route_point = 0;
    trader->movement_delay = 0;
    trader->is_active = true;
    trader->state = empire_trader::estate_moving_to_destination;
    trader->is_ship = (route.route_type == 2);

    vec2i movement_delay_range = trader->is_ship ? ship_movement_delay : land_movement_delay;
    if (trader->is_ship) {
        const int city_id = g_empire.get_city_for_trade_route(trade_route_id);
        if (auto *emp_city = g_empire.city(city_id)) {
            if (emp_city->ship_movement_delay_min != 0) {
                movement_delay_range.x = emp_city->ship_movement_delay_min;
            }
            if (emp_city->ship_movement_delay_max != 0) {
                movement_delay_range.y = emp_city->ship_movement_delay_max;
            }
        }
    }
    // guard against modulo-by-zero when the config/city delay range max is 0
    const int delay_max_bound = std::max(1, movement_delay_range.y);
    trader->movement_delay_max = std::max<uint8_t>(movement_delay_range.x,
      random_hash(simtime().absolute_tick(), trader->id, RANDOM_SALT_EMPIRE_TRADER_DELAY) % delay_max_bound);

    if (route.in_use && route.num_points > 0) {
        const auto &point = route.points[0];
        trader->current_position = point.p;
    }
}

void empire_traders_manager::remove_trader(int trader_id) {
    for (auto& trader: traders) {
        if (trader.id == trader_id) {
            trader.is_active = false;
            break;
        }
    }
}

void empire_traders_manager::clear_all() {
    for (int i = 0; i < traders.size(); ++i) {
        traders[i].id = i;
        traders[i].is_active = false;
    }
}

void empire_traders_manager::purge_dead() {
    std::array<bool, 100> live_handles{};
    figure_valid_do(
      [&](figure& f) {
          if (auto* ship = f.dcast()->dcast_trade_ship()) {
              uint8_t h = ship->runtime_data().trader.handle;
              if (h < live_handles.size()) {
                  live_handles[h] = true;
              }
              return;
          }
          if (auto* caravan = f.dcast()->dcast_trade_caravan()) {
              uint8_t h = caravan->runtime_data().trader.handle;
              if (h < live_handles.size()) {
                  live_handles[h] = true;
              }
          }
      },
      make_array(FIGURE_TRADE_SHIP, FIGURE_TRADE_CARAVAN));

    int freed_empire = 0;
    for (size_t i = 1; i < traders.size(); ++i) {
        if (traders[i].is_active && traders[i].state == empire_trader::estate_trading
            && !live_handles[i]) {
            traders[i].is_active = false;
            ++freed_empire;
        }
    }

    int freed_dock = 0;
    auto free_stale_dock_ships = [&](e_building_type dock_type) {
        for (building_id bid : city_building_stats().track_buildings(dock_type)) {
            building_dock* dock = building_get(bid)->dcast_dock();
            if (!dock) {
                continue;
            }
            auto& d = dock->runtime_data();
            if (d.trade_ship == 0) {
                continue;
            }
            figure* f = figure_get(d.trade_ship);
            if (!f || f->state == FIGURE_STATE_NONE || f->type != FIGURE_TRADE_SHIP) {
                d.trade_ship = 0;
                ++freed_dock;
            }
        }
    };
    free_stale_dock_ships(BUILDING_DOCK);
    free_stale_dock_ships(BUILDING_DOCK_UP);

    int freed_city = 0;
    for (auto& city : g_empire.get_cities()) {
        for (int i = 0; i < 3; ++i) {
            int fid = city.trader_figure_ids[i];
            if (fid == 0) {
                continue;
            }
            figure* f = figure_get(fid);
            if (!f || f->state == FIGURE_STATE_NONE
                || (f->type != FIGURE_TRADE_SHIP && f->type != FIGURE_TRADE_CARAVAN)) {
                city.trader_figure_ids[i] = 0;
                ++freed_city;
            }
        }
    }

    if (freed_empire || freed_dock || freed_city) {
        logs::info("empire_traders::purge_dead: freed %d empire slots, %d dock slots, %d city slots", freed_empire,
          freed_dock, freed_city);
    }
}

empire_trader* empire_traders_manager::get_free_trader() {
    auto it = std::find_if(traders.begin() + 1, traders.end(), [] (auto &t) { return !t.is_active; });

    if (it == traders.end()) {
        return nullptr;
    }

    *it = empire_trader{};
    it->id = std::distance(traders.begin(), it);
    return &*it;
}

vec2i empire_traders_manager::get_position_on_route(int route_id, int point_index) {
    const map_route_object& route = g_empire.get_route_object(route_id);
    if (route.in_use && point_index < route.num_points) {
        return route.points[point_index].p;
    }
    return vec2i{0, 0};
}

class empire_traders_system : public sim_system {
public:
    const char* name() const override { return "empire_traders"; }
    void on_reset() override { g_empire_traders.reset(); }
    void register_steps(sim_schedule_t& schedule) override {
        schedule.add({sim_step_empire_traders, SIM_PHASE_TICK, [](int tick) {
                          if (tick != 32) {
                              return;
                          }
                          g_empire_traders.update();
                      }});
    }
};

void ANK_REGISTER_APPLICATION_MODULE(register_empire_traders_system) {
    static empire_traders_system system;
    g_simulation.register_system(&system);
}
