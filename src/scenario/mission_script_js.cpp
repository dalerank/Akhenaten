#include "scenario/mission_script.h"

#include "city/campaign_carry.h"
#include "core/log.h"
#include "game/mission.h"
#include "js/js_register.h"

#include <algorithm>
#include <array>
#include <utility>

namespace {

    template <typename C>
    void read_points(archive arch, pcstr name, C& points) {
        points.clear();
        for (const vec2i& point : arch.r_array_vec2i(name)) {
            if (points.size() < points.capacity()) {
                points.push_back({point.x, point.y});
            }
        }
    }

    template <typename C>
    void read_herds(archive arch, pcstr name, C& herds) {
        hvector<herd_point_t, 8> points;
        arch.r(name, points);
        herds.clear();
        for (const herd_point_t& point : points) {
            herds.push_back({{point.tile.x(), point.tile.y()}, point.type, point.count, point.radius});
        }
    }

    mission_city_t::goods_list read_goods(archive city, pcstr name, mission_city_t::goods_list& limits) {
        mission_city_t::goods_list goods;
        for (const e_resource resource : city.r_array_num<e_resource>(name)) {
            const auto limit = std::find_if(limits.begin(), limits.end(),
              [resource](const mission_goods_t& item) { return item.resource == resource; });
            goods.push_back({resource, limit != limits.end() ? limit->amount : mission_goods_t::no_amount});
        }
        return goods;
    }

    e_empire_city city_kind(e_empire_city kind, bool trade, bool has_goods) {
        static constexpr std::array<std::pair<e_empire_city, e_empire_city>, 3> pairs = {{
          {EMPIRE_CITY_PHARAOH, EMPIRE_CITY_PHARAOH_TRADING},
          {EMPIRE_CITY_EGYPTIAN, EMPIRE_CITY_EGYPTIAN_TRADING},
          {EMPIRE_CITY_FOREIGN, EMPIRE_CITY_FOREIGN_TRADING},
        }};
        for (const auto& [plain, trading] : pairs) {
            if (trade && has_goods && kind == plain) {
                return trading;
            }
            if (!trade && kind == trading) {
                return plain;
            }
        }
        return kind;
    }

} // namespace

bool mission_script_t::js_exists(int id) {
    return g_config_arch.r_section(mission_id_t(id), [](archive) {});
}

bool mission_script_t::read_js(int id) {
    return g_config_arch.r_section(mission_id_t(id), [this](archive arch) {
        read_js_card(arch);
        read_js_level(arch);
        read_js_points(arch);
        read_js_empire(arch);
        arch.r("vars", vars);
        enable_scenario_events = arch.r_bool("enable_scenario_events", false);
        if (enable_scenario_events) {
            arch.r("events", events);
        }
    });
}

void mission_script_t::read_js_card(archive arch) {
    config.title = arch.r_string("selection_title");
    config.map_file = arch.r_string("map_file");
    config.player_rank = arch.r_int("player_rank", mission_config_t::no_rank);
    config.next_mission = arch.r_int("next_mission");
    arch.r_section("sounds", [this](archive sounds) {
        config.briefing_speech = sounds.r_string("briefing");
        config.victory_speech = sounds.r_string("victory");
    });
    config.choice_title = arch.r_vec2i("choice_title");
    config.choice_image_pos = arch.r_vec2i("choice_image1_pos");
    arch.r_desc("choice_background", config.choice_background);
    arch.r_desc("choice_image1", config.choice_image);
    arch.r_array("choice", [this](archive branch) {
        if (config.choice.full()) {
            return;
        }
        mission_choice_t& item = config.choice.emplace_back();
        item.id = branch.r_int("id", SCENARIO_NULL);
        item.name = branch.r_string("name");
        item.tooltip = branch.r_vec2i("tooltip");
        item.pos = branch.r_vec2i("pos");
        branch.r_desc("image", item.image);
    });
}

void mission_script_t::read_js_level(archive arch) {
    arch.r("initial_funds", config.initial_funds);
    arch.r("rescue_loans", config.rescue_loans);
    arch.r("debt_interest", config.debt_interest);
    arch.r("tax_percentage", config.tax_percentage);
    int_dcy house_tax_multipliers;
    arch.r("house_tax_multipliers", house_tax_multipliers);
    if (!house_tax_multipliers.value.empty()) {
        static bool warned = false;
        if (!warned) {
            warned = true;
            logs::warn("[scenario] house_tax_multipliers is obsolete and ignored; use tax_percentage (percent the "
                       "city keeps, OG 50)");
        }
    }
    config.reset_personal_savings = arch.r_bool("reset_personal_savings");
    for (const xstring& name : arch.r_array_str("carry_troops")) {
        const int mask = troop_carry_mask_parse_name(name.c_str());
        config.carry_infantry |= (mask & TROOP_CARRY_MASK_INFANTRY) != 0;
        config.carry_archers |= (mask & TROOP_CARRY_MASK_ARCHER) != 0;
        config.carry_charioteers |= (mask & TROOP_CARRY_MASK_CHARIOT) != 0;
    }
    config.carry_monuments = arch.r_bool("carry_monuments");
    scenario_data_t::env_t env = {};
    arch.r("env", env);
    config.env = {env.has_animals, env.flotsam_enabled, env.hide_nilometer, env.gods_least_mood,
      {env.marshland_grow.random_min, env.marshland_grow.random_max},
      {env.tree_grow.random_min, env.tree_grow.random_max}};
    for (const e_building_type type : arch.r_array_num<e_building_type>("buildings")) {
        config.buildings.push_back(type);
    }
    arch.r_objects("init_resources", [this](pcstr, archive item) {
        const e_resource resource = item.r_type<e_resource>("type");
        if (item.r_bool("allow")) {
            config.init_resources.push_back(resource);
        }
    });
    arch.r_section("win_criteria", [this](archive goals) {
        const auto read = [&goals](pcstr name, mission_goal_t& goal, pcstr value) {
            goals.r_section(name, [&](archive item) { goal = {item.r_bool("enabled"), item.r_int(value)}; });
        };
        read("population", config.goals.population, "goal");
        read("culture", config.goals.culture, "goal");
        read("prosperity", config.goals.prosperity, "goal");
        read("monuments", config.goals.monuments, "goal");
        read("kingdom", config.goals.kingdom, "goal");
        read("housing_count", config.goals.housing_count, "goal");
        read("housing_level", config.goals.housing_level, "goal");
        read("time_limit", config.goals.time_limit, "years");
        read("survival_time", config.goals.survival_time, "years");
        config.goals.milestone25_year = goals.r_int("milestone25_year");
        config.goals.milestone50_year = goals.r_int("milestone50_year");
        config.goals.milestone75_year = goals.r_int("milestone75_year");
        config.goals.next_mission = goals.r_int("next_mission");
    });
    arch.r("start_ratings", config.start_ratings);
    arch.r_array("burial_provisions", [this](archive entry) {
        const e_resource resource = entry.r_type<e_resource>("resource", RESOURCE_NONE);
        const int required = entry.r_int("required", 0);
        if (resource > RESOURCE_NONE && resource < RESOURCES_MAX && required > 0) {
            config.burial_provisions.push_back({resource, required});
        }
    });
    for (const xstring& name : arch.r_array_str("local_cults")) {
        config.local_cults.push_back(name);
    }
    arch.r("map_buildings", config.map_buildings);
}

void mission_script_t::read_js_points(archive arch) {
    config.entry_point = arch.r_vec2i("entry_point", {-1, -1});
    config.exit_point = arch.r_vec2i("exit_point", {-1, -1});
    config.river_entry_point = arch.r_vec2i("river_entry_point", {-1, -1});
    config.river_exit_point = arch.r_vec2i("river_exit_point", {-1, -1});
    config.earthquake_point = arch.r_vec2i("earthquake_point", {-1, -1});
    read_points(arch, "disembark_points", config.disembark_points);
    read_points(arch, "fishing_points", config.fishing_points);
    read_points(arch, "invasion_points_land", config.invasion_points_land);
    read_points(arch, "invasion_points_sea", config.invasion_points_sea);
    read_herds(arch, "herd_points_predator", config.predators);
    read_herds(arch, "herd_points_prey", config.prey);
    arch.r("fog_of_war", config.fog_of_war);
}

void mission_script_t::read_js_empire(archive arch) {
    arch.r_array("cities", [this](archive entry) {
        mission_city_t& city = config.cities.emplace_back();
        city.name = entry.r_string("name");
        city.kind = entry.r_type<e_empire_city>("type", EMPIRE_CITY_EGYPTIAN);
        city.idx = entry.r_int("idx", -1);
        city.pos = entry.r_vec2i("pos");
        city.route = entry.r_int("route");
        city.cost_to_open = entry.r_int("cost_to_open", -1);
        city.is_open = entry.r_bool("is_open");
        city.by_sea = entry.r_bool("is_sea_trade");
        mission_city_t::goods_list limits;
        entry.r_array("route_limits", [&limits](archive item) {
            limits.push_back({item.r_type<e_resource>("resource", RESOURCE_NONE), item.r_int("limit", -1)});
        });
        if (city.kind == EMPIRE_CITY_OURS) {
            for (const e_resource resource : entry.r_array_num<e_resource>("sells")) {
                city.produces.push_back(resource);
            }
        } else {
            city.sells = read_goods(entry, "sells", limits);
        }
        city.buys = read_goods(entry, "buys", limits);
        const bool has_goods = !city.sells.empty() || !city.buys.empty() || !city.produces.empty();
        city.kind = city_kind(city.kind, entry.r_bool("trade", true), has_goods);
        city.trader_entry_delay = entry.r_int("trader_entry_delay_override");
        city.ship_movement_delay = {entry.r_int("ship_movement_delay_min"), entry.r_int("ship_movement_delay_max")};
        for (const mission_goods_t& limit : limits) {
            const auto same = [&limit](const mission_goods_t& item) { return item.resource == limit.resource; };
            if (std::none_of(city.sells.begin(), city.sells.end(), same)
                && std::none_of(city.buys.begin(), city.buys.end(), same)) {
                city.other_limits.push_back(limit);
            }
        }
    });
    arch.r_array("empire_routes", [this](archive entry) {
        mission_route_t& route = config.routes.emplace_back();
        route.route = entry.r_int("route", -1);
        route.by_sea = entry.r_int("type", 1) == 2;
        route.deviation = entry.r_int("deviation");
        read_points(entry, "points", route.points);
    });
    arch.r_array("empire_ornaments", [this](archive entry) {
        mission_ornament_t& ornament = config.ornaments.emplace_back();
        ornament.pos = entry.r_vec2i("pos");
        const archive::variant_t image = entry.r_variant("image");
        if (const xstring* path = std::get_if<xstring>(&image)) {
            ornament.image = *path;
        } else {
            ornament.image_id = entry.r_int("image");
        }
        ornament.expanded_image_id = entry.r_int("expanded_image");
    });
    arch.r_array("empire_texts",
      [this](archive entry) { config.labels.push_back({entry.r_string("name"), entry.r_vec2i("pos")}); });
}
