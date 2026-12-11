#include "game/ai_governor.h"

#include "building/building.h"
#include "building/construction/build_planner.h"
#include "city/buildings.h"
#include "city/city_buildings.h"
#include "city/city_finance.h"
#include "city/city_population.h"
#include "core/app_module.h"
#include "core/calc.h"
#include "core/eventbus.h"
#include "core/frame_hooks.h"
#include "core/log.h"
#include "core/xvalue.h"
#include "game/ai_governor_chunks.h"
#include "game/game_events.h"
#include "game/mission.h"
#include "game/simulation.h"
#include "game/simulation_time.h"
#include "grid/grid.h"
#include "grid/road_access.h"
#include "grid/terrain.h"
#include "io/chunk_serializer.h"
#include "js/js_game.h"
#include "scenario/scenario.h"

#include <algorithm>
#include <cstdlib>
#include <vector>

ai_governor_settings_t ANK_VARIABLE(ai_governor_defaults);

ai_governor_t& ai_governor() {
    return xvalue<ai_governor_t>::ref();
}

class ai_governor_system : public sim_system {
public:
    const char* name() const override { return "ai_governor"; }
    void on_reset() override { ai_governor().reset(); }
    void push_save_sections() override { g_chunk_io.push_chunk<ai_governor_chunk>(ai_governor_chunk::size, false); }
};

void ANK_REGISTER_APPLICATION_MODULE(register_ai_governor_system) {
    static ai_governor_system system;
    g_simulation.register_system(&system);
    frame_events().on_sim_tick.add([] { ai_governor().after_tick(); });
}

void ai_governor_t::reset() {
    _active = false;
    _settings_pending = true;
    _last_day = -1;
    _next_house = 0;
}

void ai_governor_t::load_settings() {
    _settings = ai_governor_defaults;
    g_config_arch.r_section(mission_id_t(scenario().campaign_scenario_id), [this](archive mission) {
        mission.r_section("ai_governor", [this](archive arch) {
            _settings.clear_ruins = arch.r_bool("clear_ruins", _settings.clear_ruins);
            _settings.cover_fire = arch.r_bool("cover_fire", _settings.cover_fire);
            _settings.cover_collapse = arch.r_bool("cover_collapse", _settings.cover_collapse);
            _settings.build_housing = arch.r_bool("build_housing", _settings.build_housing);
            _settings.target_population = arch.r_int("target_population", _settings.target_population);
            _settings.min_funds = arch.r_int("min_funds", _settings.min_funds);
            _settings.fire_risk = arch.r_int("fire_risk", _settings.fire_risk);
            _settings.collapse_risk = arch.r_int("collapse_risk", _settings.collapse_risk);
            _settings.cover_radius = arch.r_int("cover_radius", _settings.cover_radius);
            _settings.place_radius = arch.r_int("place_radius", _settings.place_radius);
            _settings.housing_room = arch.r_int("housing_room", _settings.housing_room);
            _settings.lots_per_day = arch.r_int("lots_per_day", _settings.lots_per_day);
            _settings.ruins_per_day = arch.r_int("ruins_per_day", _settings.ruins_per_day);
            _settings.sites_per_day = arch.r_int("sites_per_day", _settings.sites_per_day);
        });
    });
    if (_settings.target_population <= 0 && scenario().win_criteria.population.enabled) {
        _settings.target_population = scenario().win_criteria.population.goal;
    }
    _settings_pending = false;
}

ai_governor_settings_t& ai_governor_t::settings() {
    if (_settings_pending) {
        load_settings();
    }
    return _settings;
}

void ai_governor_t::loaded(bool active) {
    _active = active;
    _settings_pending = false;
}

void ai_governor_t::set_active(bool active) {
    settings();
    if (_active == active) {
        return;
    }
    _active = active;
    report("%s", active ? "on" : "off");
}

template <typename... Args>
void ai_governor_t::report(pcstr fmt, const Args&... args) const {
    bstring256 what;
    what.printf(fmt, args...);
    logs::info("[ai_governor] %s y=%d m=%d d=%d", what.c_str(), simtime().year, simtime().month, simtime().day);
}

bool ai_governor_t::can_spend() const {
    return city_finance().treasury > _settings.min_funds;
}

bool ai_governor_t::enter_build_mode(e_building_type type) {
    events::emit(event_city_building_mode{type});
    events::process();
    return city_planner().build_type == type;
}

bool ai_governor_t::place_at(e_building_type type, tile2i tile) {
    build_planner& planner = city_planner();
    planner.update(tile);
    if (planner.can_be_placed() != CAN_PLACE) {
        return false;
    }
    const int before = city_building_stats().count_total(type);
    planner.construction_start(tile);
    planner.construction_update(tile);
    planner.construction_finalize();
    planner.validate_last_created();
    return city_building_stats().count_total(type) > before;
}

tile2i ai_governor_t::place_near(e_building_type type, tile2i center, int radius) {
    const int size = std::max(1, (int)building_static_params::get(type).building_size);
    for (int ring = 0; ring <= radius; ++ring) {
        for (int dy = -ring; dy <= ring; ++dy) {
            for (int dx = -ring; dx <= ring; ++dx) {
                if (std::max(std::abs(dx), std::abs(dy)) != ring) {
                    continue;
                }
                const tile2i tile(center.x() + dx, center.y() + dy);
                if (!map_grid_is_inside(tile, vec2i{size, size}) || !map_has_road_access(tile, size)) {
                    continue;
                }
                if (place_at(type, tile)) {
                    return tile;
                }
            }
        }
    }
    return tile2i::invalid;
}

bool ai_governor_t::covered(tile2i tile, e_building_type type) const {
    bool found = false;
    buildings_valid_do(
      [&](building& b) {
          if (calc_maximum_distance(b.tile, tile) <= _settings.cover_radius) {
              found = true;
          }
      },
      type);
    return found;
}

void ai_governor_t::clear_ruins() {
    if (!_settings.clear_ruins || !can_spend()) {
        return;
    }
    int cleared = 0;
    for (int y = 0; y < map_grid_height() && cleared < _settings.ruins_per_day; ++y) {
        for (int x = 0; x < map_grid_width() && cleared < _settings.ruins_per_day; ++x) {
            const tile2i tile(x, y);
            if (!map_terrain_is(tile, TERRAIN_RUBBLE) || !can_spend()) {
                continue;
            }
            if (!enter_build_mode(BUILDING_CLEAR_LAND)) {
                return;
            }
            build_planner& planner = city_planner();
            planner.update(tile);
            planner.construction_start(tile);
            planner.construction_update(tile);
            planner.construction_finalize();
            if (!map_terrain_is(tile, TERRAIN_RUBBLE)) {
                ++cleared;
                report("cleared ruin at %d,%d", x, y);
            }
        }
    }
}

void ai_governor_t::cover_risks(bool fire) {
    if (!(fire ? _settings.cover_fire : _settings.cover_collapse)) {
        return;
    }
    const e_building_type cover = fire ? BUILDING_FIREHOUSE : BUILDING_ARCHITECT_POST;
    const int threshold = fire ? _settings.fire_risk : _settings.collapse_risk;
    svector<tile2i, 16> sites;
    buildings_valid_do([&](building& b) {
        const bool proof = fire ? b.fire_proof : b.damage_proof;
        if (!b.is_main() || proof || b.type == cover || b.type == BUILDING_BURNING_RUIN
            || sites.size() >= sites.capacity()) {
            return;
        }
        const int risk = fire ? b.fire_risk : b.collapse_risk;
        if (risk < threshold || covered(b.tile, cover)) {
            return;
        }
        for (const tile2i& site : sites) {
            if (calc_maximum_distance(site, b.tile) <= _settings.cover_radius) {
                return;
            }
        }
        sites.push_back(b.tile);
    });

    int tries = 0;
    for (const tile2i& site : sites) {
        if (tries++ >= _settings.sites_per_day || !can_spend() || covered(site, cover)) {
            continue;
        }
        if (!enter_build_mode(cover)) {
            return;
        }
        const tile2i placed = place_near(cover, site, _settings.place_radius);
        pcstr what = e_building_type_tokens.name(cover);
        if (placed.valid()) {
            report("placed %s at %d,%d for %d,%d", what, placed.x(), placed.y(), site.x(), site.y());
        } else {
            report("no site for %s near %d,%d", what, site.x(), site.y());
        }
    }
}

void ai_governor_t::build_housing() {
    if (!_settings.build_housing || _settings.target_population <= 0) {
        return;
    }
    const auto& population = city_population();
    if (population.current >= _settings.target_population || population.room_in_houses >= _settings.housing_room) {
        return;
    }

    std::vector<tile2i> houses;
    buildings_valid_do([&](building& b) {
        if (b.is_house() && b.is_main()) {
            houses.push_back(b.tile);
        }
    });
    if (houses.empty() || !enter_build_mode(BUILDING_HOUSE_VACANT_LOT)) {
        return;
    }

    int placed = 0;
    for (size_t i = 0; i < houses.size() && placed < _settings.lots_per_day && can_spend(); ++i) {
        const tile2i center = houses[(_next_house + i) % houses.size()];
        const tile2i tile = place_near(BUILDING_HOUSE_VACANT_LOT, center, 2);
        if (tile.valid()) {
            ++placed;
            report("placed house lot at %d,%d pop=%d/%d room=%d", tile.x(), tile.y(), population.current,
              _settings.target_population, population.room_in_houses);
        }
    }
    _next_house = (_next_house + 1) % std::max<int>(1, houses.size());
}

void ai_governor_t::after_tick() {
    if (!_active) {
        return;
    }
    const int day = simtime().absolute_day(true);
    if (day == _last_day) {
        return;
    }
    _last_day = day;

    build_planner& planner = city_planner();
    if (planner.in_progress) {
        return;
    }
    settings();
    const e_building_type player_mode = planner.build_type;
    clear_ruins();
    cover_risks(true);
    cover_risks(false);
    build_housing();
    if (city_planner().build_type != player_mode) {
        if (city_planner().in_progress) {
            city_planner().construction_cancel();
        }
        enter_build_mode(player_mode);
    }
}

std::optional<bvariant> __ai_governor_get(pcstr property) {
    if (xstring(property) == "active") {
        return bvariant(ai_governor().active());
    }
    return archive_helper::get(ai_governor().settings(), property, true);
}
ANK_FUNCTION_1(__ai_governor_get)

void __ai_governor_set(pcstr property, bvariant value) {
    if (xstring(property) == "active") {
        ai_governor().set_active(value.to_bool());
        return;
    }
    archive_helper::set(ai_governor().settings(), property, value, true);
}
ANK_FUNCTION_2(__ai_governor_set)
