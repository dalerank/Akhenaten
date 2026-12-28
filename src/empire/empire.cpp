#include "empire.h"
#include "core/xvalue.h"
#include "empire/empire_object.h"
#include "city/city_religion.h"
#include "city/city_resource.h"
#include "core/app_module.h"
#include "game/sim_schedule.h"

#include "core/profiler.h"
#include "core/console_command.h"
#include "das/das_vm.h"
#include "js/js_register.h"
#include "empire/empire_traders.h"
#include "city/buildings.h"
#include "city/city_message.h"
#include "city/city.h"
#include "city/city_trade.h"
#include "city/city_finance.h"
#include "city/city_resource_handle.h"
#include "city/city_population.h"
#include "scenario/scenario.h"
#include "scenario/mission_script.h"
#include "trade_route.h"
#include "empire_object.h"
#include "io/io_buffer.h"
#include "io/chunk_serializer.h"
#include "game/mission.h"
#include "game/localization.h"
#include "game/game_config.h"
#include "core/log.h"
#include "core/random.h"
#include "game/simulation.h"
#include "core/vfs/vfs.h"
#include <string>

#include <algorithm>
#include <array>

//empire_t ANK_VARIABLE_N(g_empire, "empire");
empire_t& empire() {
    return xvalue<empire_t>::ref();
}
empire_trade_rules_t DAS_CONFIG_TABLE(empire_trade_rules);

#ifndef _WIN32
#define stricmp strcasecmp
#endif

declare_console_command_p(save_empire_routes) {
    const int MAX_ROUTE_OBJECTS = 50;
    vfs::path fs_file = vfs::path("empire_routes.js").resolve();
    FILE* fp = vfs::file_open_os(fs_file, "wt");
    if (!fp) {
        logs::error("Unable to empire_routes file %s", fs_file.c_str());
        return;
    }

    fputs("log_info(\"akhenaten: akhenaten.conf started\")\n", fp);
    fputs("var empire_routes = [\n", fp);

    for (int id = 0; id < MAX_ROUTE_OBJECTS; id++) {
        const map_route_object& obj = empire().get_route_object(id);
        if (!obj.in_use) {
            continue;
        }

        fputs("{\n", fp);
        fprintf(fp, "\tunk_header : [%d, %d]\n", obj.unk_header[0], obj.unk_header[1]);

        fputs("\tpoints = [\n", fp);
        for (int i = 0; i < 50; i++) {
            fprintf(fp, "\t\t{ x : %d, y : %d, is_in_use : %i },\n", obj.points[i].p.x, obj.points[i].p.y, obj.points[i].is_in_use);
        }
        fputs("\t]\n", fp);

        int city_id = empire().get_city_for_trade_route(id);
        const empire_city& city = *empire().city(city_id);
        const empire_city& ourcity = empire().ourcity();

        fprintf(fp, "\tstart : \"%s\"\n", localization().get_string(21, city.name_id));
        fprintf(fp, "\told_name : \"%s\"\n", localization().get_string(195, city.name_id));
        fprintf(fp, "\tstop : \"%s\"\n", localization().get_string(21, ourcity.name_id));
        fprintf(fp, "\tcity_id : %d\n", city.name_id);
        fprintf(fp, "\troute_id : %d\n", id);
        fprintf(fp, "\tlength : %d\n", obj.length);
        fprintf(fp, "\tunk_00 : %d\n", obj.unk_00);
        fprintf(fp, "\tunk_01 : %d\n", obj.unk_01);

        fprintf(fp, "\troute_type : %d\n", obj.route_type); // 1 = land, 2 = sea
        fprintf(fp, "\tnum_points : %d\n", obj.num_points);
        fprintf(fp, "\tin_use : %d\n", obj.in_use);
        fprintf(fp, "\tunk_03 : %d\n", obj.unk_03);

        fputs("},\n", fp);
    }
    fputs("]\n", fp);

    vfs::file_close_os(fp);
}

void empire_t::load_mission_metadata(const mission_id_t &missionid, bool preserve_runtime) {
    std::array<uint8_t, MAX_CITIES> saved_open{};
    std::array<e_empire_city, MAX_CITIES> saved_type{};
    std::array<bool, MAX_CITIES> had_city{};
    if (preserve_runtime) {
        for (int i = 0; i < MAX_CITIES; ++i) {
            if (!cities[i].in_use) {
                continue;
            }
            had_city[i] = true;
            saved_open[i] = cities[i].is_open ? 1 : 0;
            saved_type[i] = cities[i].type;
        }
    }

    if (const mission_script_t::ptr script = mission_script_t::find(missionid)) {
        const mission_config_t& config = script->config;
        const bool hide_pak = !config.cities.empty();
        if (hide_pak) {
            for (empire_city& city : cities) {
                city.in_use = 0;
            }
        }
        for (const mission_city_t& city : config.cities) {
            load_mission_city(city, had_city);
        }
        if (hide_pak) {
            hide_unused_city_objects();
            clear_route_objects();
        }
        for (const mission_route_t& route : config.routes) {
            load_mission_route(route);
        }
        if (hide_pak) {
            hide_non_city_objects();
        }
        for (const mission_label_t& label : config.labels) {
            load_mission_label(label);
        }
        for (const mission_ornament_t& ornament : config.ornaments) {
            load_mission_ornament(ornament);
        }
    }

    if (preserve_runtime) {
        for (int i = 0; i < MAX_CITIES; ++i) {
            if (!cities[i].in_use || !had_city[i]) {
                continue;
            }
            cities[i].is_open = saved_open[i] != 0;
            // Maps store "open" as any non-zero byte (0xff in OG maps); keep it unless openness changed.
            full_empire_object* full = ref_full_object(cities[i].empire_object_id);
            if (full && (full->trade_route_open != 0) != (saved_open[i] != 0)) {
                full->trade_route_open = saved_open[i];
            }
            if (cities[i].type != saved_type[i]) {
                cities[i].type = saved_type[i];
                if (full) {
                    full->city_type = saved_type[i];
                    sync_city_object_size(full, saved_type[i]);
                }
            }
        }
    }

    for (auto &city : cities) {
        if (!city.in_use) {
            continue;
        }

        city.name_str = empire_city::get_display_name(city.name_id);

        if (full_empire_object *full = ref_full_object(city.empire_object_id)) {
            if (full->obj.type == EMPIRE_OBJECT_CITY) {
                // OG keeps the stored value: objects from the empire file carry in_use 2.
                if (!full->in_use) {
                    full->in_use = 1;
                }
                full->city_name_id = city.name_id;
                full->city_type = city.type;
            }
        }
    }
}

void empire_t::update_month() {
    for (auto &city: cities) {
        if (!city.in_use) {
            continue;
        }

        if (city.months_under_siege > 0) {
            city.months_under_siege--;
        }
    }
}

void empire_t::clear_cities_data() {
    std::fill_n(cities, MAX_CITIES, empire_city{});

    for (int i = 0; i < MAX_CITIES; ++i) {
        cities[i].lookup_id = i;
    }
}

empire_city* empire_t::city(int city_id) {
    if (city_id >= 0 && city_id < MAX_CITIES)
        return &cities[city_id];
    else
        return nullptr;
}

empire_city *empire_t::city(xstring name) {
    const int name_id = find_city_name_id(name.c_str());
    if (name_id >= 0) {
        return city(name_id);
    }
    return nullptr;
}

bool empire_t::can_import_resource(e_resource resource, bool check_if_open) {
    for (const auto &city: cities) {
        if (city.in_use && city.can_trade()
            && (city.is_open || !check_if_open) && city.sells_resource[resource]) {
            return true;
        }
    }
    return false;
}

bool empire_t::can_export_resource(e_resource resource, bool check_if_open) {
    for (const auto &city: cities) {
        if (city.in_use && city.can_trade()
            && (city.is_open || !check_if_open) && city.buys_resource[resource]) {
            return true;
        }
    }
    return false;
}

int empire_t::get_city_for_object(int empire_object_id) const {
    for (auto &city: cities) {
        if (city.in_use && city.empire_object_id == empire_object_id) {
            return static_cast<int>(std::distance(cities, &city));
        }
    }
    return -1;
}

void empire_t::expand() {
    for (auto &city: cities) {
        if (!city.in_use)
            continue;

        if (city.type == EMPIRE_CITY_EGYPTIAN_TRADING) {
            city.type = EMPIRE_CITY_PHARAOH;
        } else if (city.type == EMPIRE_CITY_FOREIGN) {
            city.type = EMPIRE_CITY_OURS;
        } else {
            continue;
        }
        empire().object_set_expanded(city.empire_object_id, city.type);
    }
}

// OG empire_count_luxury_goods_kinds + empire_city_generate_trader: a city with a luxury workshop has the first
// kind; every open city that sells luxury goods on a route with a limit adds its culture's kind while the city
// imports them.
int empire_t::count_luxury_goods_kinds() {
    int kinds[LUXURY_KIND_MAX] = {};
    kinds[LUXURY_JEWELRY] = city_building_stats().count_industry_total(RESOURCE_LUXURY_GOODS) > 0;

    const e_trade_status status = city_resource().trade_status[RESOURCE_LUXURY_GOODS];
    const bool imports = (status == TRADE_STATUS_IMPORT || status == TRADE_STATUS_IMPORT_AS_NEEDED);
    for (int id = 0; imports && id < MAX_CITIES; id++) {
        const empire_city& city = cities[id];
        if (!city.in_use || !city.is_open || !city.sells_resource[RESOURCE_LUXURY_GOODS]) {
            continue;
        }
        if (get_route(city.route_id).limit(RESOURCE_LUXURY_GOODS) <= 0) {
            continue;
        }
        const int kind
          = (city.name_id < empire_city_names.size()) ? empire_city_names[city.name_id].luxury : LUXURY_JEWELRY;
        if (kind < LUXURY_KIND_MAX) {
            kinds[kind]++;
        }
    }

    int count = 0;
    for (int kind : kinds) {
        count += (kind != 0) ? 1 : 0;
    }
    return count;
}

int empire_t::trade_route_for_city(int city_id) {
    return city(city_id)->route_id;
}

void empire_t::reset_yearly_trade_amounts() {
    for (const auto &city: cities) {
        if (city.in_use && city.is_open) {
            trade_route &route = get_route(city.route_id);
            route.reset_traded();
        }
    }
}

bool empire_t::is_trade_route_open(int route_id) {
    for (const auto &city: cities) {
        if (city.in_use && city.route_id == route_id)
            return city.is_open; // ? true : false;
    }
    return false;
}

int empire_t::get_city_for_trade_route(int route_id) {
    for (auto &city: cities) {
        if (city.in_use && city.route_id == route_id) {
            return static_cast<int>(std::distance(cities, &city));
        }
    }
    return -1;
}

int empire_t::get_city_vulnerable() {
    int index = 0;
    for (auto &city: cities) {
        if (city.in_use) {
            if (city.type == EMPIRE_CITY_FOREIGN_TRADING) {
                index = static_cast<int>(std::distance(cities, &city));
            }
        }
    }
    return index;
}

void empire_t::generate_traders() {
    OZZY_PROFILER_FUNCTION();
        
    for (auto &city: cities) {
        if (!city.in_use || !city.is_open) {
            continue;
        }

        if (city.is_sea_trade) {
            if (!city_building_stats().has_working_dock()) {
                message_manager().post_with_message_delay(MESSAGE_CAT_NO_WORKING_DOCK, 1, "message_no_working_dock",
                  384);
                continue;
            }

            if (!scenario().map.river_entry_point.valid()) {
                continue;
            }

            city_trade().add_sea_route();
        } else {
            city_trade().add_land_route();
        }

        if (generate_trader_from(city)) {
            break;
        }
    }
}

resource_list empire_t::importable_resources_from_city(int city_id) {
    resource_list result;
    for (const auto &r: resource_list::all) {
        if (can_import_resource_from_city(city_id, r.type)) {
            result[r.type] = 1;
        }
    }

    return result;
}

resource_list empire_t::exportable_resources_from_city(int city_id) {
    resource_list result;
    for (const auto &r: resource_list::all) {
        if (can_export_resource_to_city(city_id, r.type)) {
            result[r.type] = 1;
        }
    }

    return result;
}

bool empire_t::can_export_resource_to_city(int city_id, e_resource resource) {
    const empire_city* city = empire().city(city_id);
    if (city && empire().get_route(city->route_id).limit_reached(resource)) {
        // quota reached
        return false;
    }

    city_resource_handle hresource{ resource };
    const int stored = city_resource().yards_stored(resource);
    switch (hresource.trade_status()) {
    case TRADE_STATUS_EXPORT:
        if (stored <= hresource.trading_amount()) {
            return false;
        }
        break;

    case TRADE_STATUS_EXPORT_SURPLUS:
        if (stored <= city_trade().keep_for_export(resource)) {
            return false;
        }
        break;

    default:
        return false;
    }

    return !city || city->buys_resource[resource];
}

bool empire_t::can_import_resource_from_city(int city_id, e_resource resource) {
    if (city_finance().treasury() < empire_trade_rules.import_debt_limit) {
        return false;
    }

    empire_city* city = this->city(city_id);
    if (!city->sells_resource[resource]) {
        return false;
    }

    city_resource_handle hresource{ resource };
    int status = hresource.trade_status();
    switch (status) {
    case TRADE_STATUS_IMPORT:
    case TRADE_STATUS_IMPORT_AS_NEEDED:
        ;
        break;

    default:
        return false;
    }

    trade_route& trade_route = empire().get_route(city->route_id);
    if (trade_route.limit_reached(resource)) {
        return false;
    }

    return city_resource().yards_stored(resource) < import_stock_limit(resource);
}

int empire_t::import_stock_limit(e_resource resource) {
    city_resource_handle hresource{ resource };
    if (hresource.trade_status() == TRADE_STATUS_IMPORT_AS_NEEDED) {
        return city_trade().keep_for_export(resource);
    }

    return hresource.trading_amount();
}

void empire_t::end_siege(int city_id) {
    empire_city* city = this->city(city_id);
    if (city && city->is_sieged()) {
        city->set_under_siege(0);
    }
}

void empire_t::end_all_sieges() {
    for (auto &city : cities) {
        if (city.in_use && city.is_sieged()) {
            city.set_under_siege(0);
        }
    }
}

// Console commands for testing siege functionality
declare_console_command_p(siege_city) {
    int city_id = args.next_int(0);

    empire_city* city = empire().city(city_id);
    if (city && city->in_use && city->can_trade()) {
        city->set_under_siege(true);
        out.printf("City %d is now under siege!\n", city_id);
    } else {
        out.printf("City %d cannot be sieged!\n", city_id);
    }
}

declare_console_command_p(end_siege) {
    int city_id = args.next_int(0);
    
    if (city_id == 0) {
        empire().end_all_sieges();
        out.println("All sieges ended!");
    } else {
        empire().end_siege(city_id);
        out.printf("Siege ended for city %d\n", city_id);
    }
}

declare_console_command_p(list_cities) {
    out.println("Empire Cities Status:");
    for (int i = 0; i < empire_t::MAX_CITIES; i++) {
        empire_city* city = empire().city(i);
        if (city && city->in_use) {
            out.printf("City %d: Type=%d, Open=%s, Sieged=%s, CanTrade=%s\n", i, (int)city->type,
                       city->is_open ? "Yes" : "No",
                       city->is_sieged() ? "Yes" : "No",
                       city->can_trade() ? "Yes" : "No");
        }
    }
}

class empire_system : public sim_system {
public:
    const char* name() const override { return "empire"; }
    void on_reset() override { empire().clear_cities_data(); }
    void register_steps(sim_schedule_t& schedule) override {
        schedule.add({sim_step_empire_month, SIM_PHASE_MONTH, [](int) { empire().update_month(); }});
        schedule.add(
          {sim_step_yearly_trade_amounts, SIM_PHASE_YEAR, [](int) { empire().reset_yearly_trade_amounts(); }});
    }
};

void ANK_REGISTER_APPLICATION_MODULE(register_empire_system) {
    static empire_system system;
    g_simulation.register_system(&system);
}

empire_city& empire_t::ourcity() {
    auto const& cities = empire().get_cities();
    auto it = std::find_if(cities.begin(), cities.end(),
      [](auto& city) { return (city.in_use && (city.type == EMPIRE_CITY_OURS)); });

    verify_no_crash(it != cities.end());
    return *it;
}

bool empire_t::can_produce_resource(e_resource resource) {
    auto& c = ourcity();
    return c.sells_resource[resource];
}

void empire_t::set_produce_resource(e_resource resource, bool v) {
    auto& c = ourcity();
    c.sells_resource[resource] = v;
}

bool empire_t::available_resource(e_resource resource) {
    e_resource raw_resource = get_raw_resource(resource);
    // finished goods: check imports of raw materials
    if (raw_resource != resource && empire().can_import_resource(raw_resource, false)) {
        return true;
    }

    // check if we can produce the raw materials
    return can_produce_resource(raw_resource);
}

void empire_t::init_mission_resources(const resource_allow_vec& resources) {
    if (resources.empty()) {
        return;
    }
    auto& our = ourcity();
    auto fobj = const_cast<full_empire_object*>(our.get_full_empire_object());
    for (const auto& r : resources) {
        fobj->add_sell_resource(r.type);
        our.sells_resource[r.type] = r.allow;
    }
}

bool empire_t::generate_trader_from(empire_city& city) {
    if (city.free_trader_slot() < 0) {
        return false;
    }

    if (city.trader_entry_delay > 0) {
        city.trader_entry_delay--;
        return false;
    }

    constexpr int sea_default_entry_delay = 30; // 2 in-game months at 16 days/month
    constexpr int land_default_entry_delay = 4;
    const int default_entry_delay = city.is_sea_trade ? sea_default_entry_delay : land_default_entry_delay;
    city.trader_entry_delay
      = city.trader_entry_delay_override != 0 ? city.trader_entry_delay_override : default_entry_delay;

    if (city_gods().ra_no_traders_months_left > 0) {
        return false;
    }

    if (city.is_sea_trade) {
        const bool has_doks = city_building_stats().has_working_dock();
        const bool has_river_entry = scenario().map.river_entry_point.valid();
        if (!has_doks || !has_river_entry || city_trade().has_sea_problems()) {
            return false;
        }
    } else if (city_trade().has_land_problems()) {
        return false;
    }

    return empire_traders().send_trader(static_cast<int>(std::distance(cities, &city)));
}
