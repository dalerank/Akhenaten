#include "building_house.h"
#include "building/construction/construction_warnings.h"
#include "city/city_food_supply.h"
#include "game/game_events.h"
#include "city/city_figures.h"

#include "building/building_temple_complex.h"
#include "city/city.h"
#include "city/city_health.h"
#include "city/city_taxes.h"
#include "city/city_temple_complexes.h"
#include "city/city_warnings.h"
#include "city/city_population.h"
#include "city/city_resource.h"
#include "city/buildings.h"
#include "core/object_property.h"
#include "core/custom_span.hpp"
#include "city/city_labor.h"
#include "core/calc.h"
#include "core/random.h"
#include "game/resource.h"
#include "core/image_ids.h"
#include "grid/building.h"
#include "grid/building_tiles.h"
#include "grid/grid.h"
#include "grid/tiles.h"
#include "grid/image.h"
#include "grid/gardens.h"
#include "grid/random.h"
#include "grid/terrain.h"
#include "grid/routing/routing.h"
#include "game/game_config.h"
#include "io/gamefiles/lang.h"
#include "game/simulation_time.h"
#include "js/js_register.h"
#include "widget/widget_city.h"
#include "core/console_command.h"
#include "das/das_vm.h"
#include "scenario/scenario.h"

#define MAX_DIR 4

BUILDING_RUNTIME_DATA_IMPL(building_house)

declare_console_command_p(house_up) {
    buildings_house_do([] (building_house *house) {
        e_building_type next_level = (e_building_type)(BUILDING_HOUSE_CRUDE_HUT + house->house_level() + 1);
        house->change_to(house->base, next_level, true);
    });
};

declare_console_command_p(house_down) {
    buildings_house_do([] (building_house *house) {
        e_building_type prev_level = (e_building_type)(BUILDING_HOUSE_CRUDE_HUT + house->house_level() - 1);
        if (prev_level < BUILDING_HOUSE_CRUDE_HUT) {
            prev_level = BUILDING_HOUSE_VACANT_LOT;
        }
        house->change_to(house->base, prev_level, true);
    });
};

declare_console_var_int(house_up_delay, 1000)

REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_house_crude_hut)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_house_sturdy_hut)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_house_meager_shanty)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_house_common_shanty)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_house_rough_cottage)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_house_ordinary_cottage)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_house_modest_homestead)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_house_spacious_homestead)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_house_modest_apartment)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_house_spacious_apartment)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_house_common_residence)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_house_spacious_residence)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_house_elegant_residence)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_house_fancy_residence)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_house_common_manor)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_house_spacious_manor)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_house_elegant_manor)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_house_stately_manor)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_house_modest_estate)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_house_palatial_estate)

static const int HOUSE_TILE_OFFSETS_PH[] = {
  GRID_OFFSET(0, 0),
  GRID_OFFSET(1, 0),
  GRID_OFFSET(0, 1),
  GRID_OFFSET(1, 1), // 2x2
  GRID_OFFSET(2, 0),
  GRID_OFFSET(2, 1),
  GRID_OFFSET(2, 2),
  GRID_OFFSET(1, 2),
  GRID_OFFSET(0, 2), // 3x3
  GRID_OFFSET(3, 0),
  GRID_OFFSET(3, 1),
  GRID_OFFSET(3, 2),
  GRID_OFFSET(3, 3),
  GRID_OFFSET(2, 3),
  GRID_OFFSET(1, 3),
  GRID_OFFSET(0, 3) // 4x4
};

struct house_image_t : public image_desc {
    int num_types;
};

struct expand_direction_t {
    int x;
    int y;
    int offset;
};

expand_direction_t expand_direction;

const expand_direction_t EXPAND_DIRECTION_DELTA_PH[MAX_DIR] = {
    {0, 0, 0}, {-1, -1, -GRID_LENGTH - 1}, {-1, 0, -1}, {0, -1, -GRID_LENGTH}
};

struct merge_data_t {
    int inventory[INVENTORY_MAX];
    int foods[INVENTORY_MAX];
    int population;
};

int house_tile_offsets(int i) {
    return HOUSE_TILE_OFFSETS_PH[i];
}
expand_direction_t expand_delta(int i) {
    return EXPAND_DIRECTION_DELTA_PH[i];
}

void building_house::on_undo() {
    /*nothing*/
}

void building_house::update_day() {
    base.has_well_access = (uint8_t)std::clamp((int)base.has_well_access + (map_terrain_is(base.tile, TERRAIN_FOUNTAIN_RANGE) ? 1 : -1), 0, 5);
    base.has_water_access = runtime_data().water_supply ? 1 : 0;
    building_impl::update_day();
}

void building_house::update_count() const {
    city_building_stats().increase_count(type(), house_population() > 0);
}

uint8_t& building_house::coverage(e_house_coverage kind) {
    auto& d = runtime_data();
    switch (kind) {
    case HOUSE_COVERAGE_BOOTH_JUGGLER:
        return d.booth_juggler;
    case HOUSE_COVERAGE_BANDSTAND_JUGGLER:
        return d.bandstand_juggler;
    case HOUSE_COVERAGE_BANDSTAND_MUSICIAN:
        return d.bandstand_musician;
    case HOUSE_COVERAGE_PAVILION_MUSICIAN:
        return d.pavillion_musician;
    case HOUSE_COVERAGE_PAVILION_DANCER:
        return d.pavillion_dancer;
    case HOUSE_COVERAGE_SENET_PLAYER:
        return d.senet_player;
    case HOUSE_COVERAGE_MAGISTRATE:
        return d.magistrate;
    case HOUSE_COVERAGE_SCHOOL:
        return d.school;
    case HOUSE_COVERAGE_LIBRARY:
        return d.library;
    case HOUSE_COVERAGE_ACADEMY:
        return d.academy;
    case HOUSE_COVERAGE_APOTHECARY:
        return d.apothecary;
    case HOUSE_COVERAGE_MORTUARY:
        return d.mortuary;
    case HOUSE_COVERAGE_PHYSICIAN:
        return d.physician;
    case HOUSE_COVERAGE_BAZAAR:
        return d.bazaar_access;
    case HOUSE_COVERAGE_TEMPLE_OSIRIS:
        return d.temple_osiris;
    case HOUSE_COVERAGE_TEMPLE_RA:
        return d.temple_ra;
    case HOUSE_COVERAGE_TEMPLE_PTAH:
        return d.temple_ptah;
    case HOUSE_COVERAGE_TEMPLE_SETH:
        return d.temple_seth;
    case HOUSE_COVERAGE_TEMPLE_BAST:
        return d.temple_bast;
    case HOUSE_COVERAGE_DENTIST:
        return d.dentist;
    case HOUSE_COVERAGE_ZOOKEEPER:
        return d.zookeeper;
    default:
        return d.water_supply;
    }
}

void building_house::bind_dynamic(io_buffer* iob) {
    auto &d = runtime_data();

    for (int i = 0; i < 4; ++i) {
        iob->bind(BIND_SIGNATURE_UINT16, &d.foods[i]);
    }

    // OG house tax income (1/10000 deben) in 4 of the 6 bytes that were padding; older saves hold 0 here.
    int32_t og_tax_income = d.tax_income;
    iob->bind_i32(og_tax_income);
    uint16_t tmp = 0;
    iob->bind(BIND_SIGNATURE_UINT16, &tmp);
    iob->bind_u16(d.image_id);

    for (int i = 0; i < 4; ++i) {
        iob->bind(BIND_SIGNATURE_UINT16, &d.inventory[i + 4]);
    }

    iob->bind_u8(d.booth_juggler);
    iob->bind_u8(d.bandstand_juggler);
    iob->bind_u8(d.bandstand_musician);
    iob->bind_u8(d.senet_player);
    iob->bind_u8(d.magistrate);
    iob->bind_u8(d.bullfighter);
    iob->bind_u8(d.school);
    iob->bind_u8(d.library);
    iob->bind_u8(d.academy);
    iob->bind_u8(d.apothecary);
    iob->bind_u8(d.dentist);
    iob->bind_u8(d.mortuary);
    iob->bind_u8(d.physician);
    iob->bind_u8(d.temple_osiris);
    iob->bind_u8(d.temple_ra);
    iob->bind_u8(d.temple_ptah);
    iob->bind_u8(d.temple_seth);
    iob->bind_u8(d.temple_bast);
    iob->bind_u8(d.no_space_to_expand);
    iob->bind_u8(d.num_foods);
    iob->bind_u8(d.entertainment);
    iob->bind_u8(d.education);
    iob->bind_u8(d.health);
    iob->bind_u8(d.num_gods);
    iob->bind_u8(d.devolve_delay);
    iob->bind_u8(d.fancy_bazaar_access);
    iob->bind_u8(d.shrine_access);
    iob->bind_u8(d.bazaar_access);
    iob->bind_u8(d.water_supply);
    iob->bind_u8(d.pavillion_dancer);
    iob->bind_u8(d.pavillion_musician);
    iob->bind_u8(d.house_happiness);
    iob->bind_u8(d.is_merged);
    uint8_t criminal_active_unsaved = 0;
    iob->bind_u8(criminal_active_unsaved);
    iob->bind_u16(d.highest_population);
    iob->bind_u16(d.population);
    iob->bind_u8(d.tax_coverage);
    iob->bind_u16((uint16_t&)d.tax_collector_id);
    // Legacy tax units (people * model tax) for saves without the OG int32 above.
    int16_t legacy_tax_units
      = (int16_t)std::min<int>(city_taxes().house_tax_units_from_income(d.tax_income), INT16_MAX);
    iob->bind_i16(legacy_tax_units);
    if (iob->is_read_access()) {
        d.tax_income = og_tax_income ? og_tax_income : city_taxes().house_tax_income(legacy_tax_units);
    }
    iob->bind_u8(d.days_without_food);
    iob->bind_u8(d.hsize);
    iob->bind_u16(d.unreachable_ticks);
    iob->bind_u16(tmp);
    iob->bind_u8(d.drunkard_active);
    iob->bind_u8(d.nobles_with_bad_teeth);
    iob->bind_u8(d.toothache_probability);
    uint8_t fade_alpha_unsaved = 0;
    iob->bind_u8(fade_alpha_unsaved);
    iob->bind_xstr<8>(d.image_key);
    iob->bind_u8(d.zookeeper);
    iob->bind_u8(d.frog_infest_days);
    iob->bind_u32(d.last_update_day);
    iob->bind_u8(d.tax_bonus);
    iob->bind_u16(d.disease_risk);
    iob->bind_u16(d.malaria_risk);
    iob->bind_u8(d.sick_months);
    iob->bind_u8(d.plague_distance);
    iob->bind_u16(d.crime_risk);
}

void building_house::highlight_waypoints() {
    // nothing
}

void building_house::spawn_figure() {
    // OG spawn_house_walker: manor/estate only, every 41 days, one house per generate pass.
    // Does not bind figure_id / labor spawn timer / population gate.
    if (!is_nobles() || !has_road_access()) {
        return;
    }

    base.figure_spawn_delay++;
    if (base.figure_spawn_delay <= 40 || city_figures().house_noble_spawned_this_tick) {
        return;
    }

    base.figure_spawn_delay = 0;
    city_figures().house_noble_spawned_this_tick = true;

    tile2i spawn_tile = base.road_access.valid() ? base.road_access : base.tile;
    figure *f = figure_create(FIGURE_NOBLES, spawn_tile, DIR_4_BOTTOM_LEFT);
    f->set_home(base.id);
    f->init_roaming_from_building(DIR_4_BOTTOM_LEFT);
}

template<typename T>
const building_house::house_params_t &house_static_params(const building_static_params &params) {
    using static_params = typename T::static_params;
    const auto &bparams = (const static_params &)params;
    return (const building_house::house_params_t &)bparams;
}

const building_house::house_params_t &get_house_params(e_building_type type) {
    const auto &params = building_static_params::get(type);
    return house_static_params<building_house_crude_hut>(params);
};

const model_house &building_house::get_model(int level) {
    const auto &params = get_house_params(e_building_type(BUILDING_HOUSE_CRUDE_HUT + level));
    return params.model;
}

building* building_house::create_vacant_lot(tile2i tile, int image_id) {
    building* b = city_buildings().create(BUILDING_HOUSE_VACANT_LOT, tile, 0);

    b->distance_from_entry = 0;
    map_building_tiles_add(b->id, b->tile, 1, image_id, TERRAIN_BUILDING);
    return b;
}

void building_house::consume_food_weekly() {
    if (!hsize()) {
        return;
    }

    if (!das_hook(DAS_BUILDING_CONSUME_FOOD_WEEKLY)) {
        es(__func__);
    }
}

// OG house_evolve.c house_consume_goods (days 0 and 7): a house bigger than 1x1 uses 4x the model's amounts, and
// eats a quarter of that per call. An amount that is not a multiple of 4 eats 0 or 1, by its remainder and the day.
void building_house::consume_goods(int day) {
    if (!hsize()) {
        return;
    }

    const model_house& m = model();
    const int mul = (base.size > 1) ? 4 : 1;
    int by_remainder[4] = {0, 0, 0, 0};
    switch (day % 4) {
    case 0:
        by_remainder[1] = 1;
        by_remainder[2] = 1;
        break;
    case 1:
    case 3:
        by_remainder[3] = 1;
        break;
    case 2:
        by_remainder[2] = 1;
        by_remainder[3] = 1;
        break;
    }

    auto consume = [&](int slot, int value, e_resource resource) {
        const int remainder = value % 4;
        const int amount = (remainder == 0) ? value / 4 : by_remainder[std::max(remainder, 0)];
        if (amount <= 0) {
            return;
        }
        uint16_t& stock = runtime_data().inventory[slot];
        const int spent = std::min<int>(amount, stock);
        stock = (uint16_t)(stock - spent);
        city_resource().res_this_month.consumed[resource] += (uint16_t)spent;
    };

    consume(INVENTORY_GOOD4, m.beer * mul, RESOURCE_BEER);
    consume(INVENTORY_GOOD1, m.pottery * mul, RESOURCE_POTTERY);
    consume(INVENTORY_GOOD3, m.linen * mul, RESOURCE_LINEN);
    consume(INVENTORY_GOOD2, m.jewelry * mul, RESOURCE_LUXURY_GOODS);
}

template<bool use_offset>
static int house_image_group(int level) {
    const e_building_type btype = e_building_type(BUILDING_HOUSE_CRUDE_HUT + level);
    const auto &params = building_static_params::get(btype);
    const auto anim = params.animations["house"];
    int image_id = image_id_from_group(anim.pack, anim.id);

    return image_id + (use_offset ? anim.offset : 0);
}

void building_house::add_population(int num_people, bool as_homeless) {
    int room = population_room();
    if (room <= 0 || num_people <= 0) {
        return;
    }
    if (room < num_people) {
        num_people = room;
    }

    if (house_population() <= 0) {
        // Split first so change_to doesn't leave a 1x1 image on a multi-tile footprint.
        if (base.size > 1) {
            change_to_vacant_lot();
        }
        change_to(base, BUILDING_HOUSE_CRUDE_HUT);
    }

    auto &d = runtime_data();
    d.population += num_people;
    // OG migrant_enter_house: homeless → add_homeless, immigrant → add
    if (as_homeless) {
        city_population().add_homeless(num_people);
    } else {
        city_population().add(num_people);
    }
    base.remove_figure(2);
}

static void split_size2(building* b, e_building_type new_type);

void building_house::change_to(building &b, e_building_type new_type, bool force) {
    auto &d = *(building_house::runtime_data_t*)b.runtime_data;

    // OG has no delay between two evolutions; the 7-day one is a remake change.
    if (!force && new_type > b.type && game_features::gameplay_change_house_evolve_delay.to_bool()) {
        const int house_update_delay = std::min(house_up_delay(), 7);
        const int absolute_day = simtime().absolute_day(true);
        if (house_update_delay > 0 && absolute_day - d.last_update_day < house_update_delay) {
            return;
        }
    }

    const bool target_is_1x1_tier = (new_type >= BUILDING_HOUSE_CRUDE_HUT && new_type <= BUILDING_HOUSE_SPACIOUS_APARTMENT);
    if (target_is_1x1_tier && b.size == 2 && !d.is_merged) {
        split_size2(&b, new_type);
        return;
    }

    b.clear_impl(); // clear old impl
    b.set_type(new_type);

    auto house = b.dcast_house();
    int image_id = house_image_group<false>(house->house_level());

    const auto &house_params = get_house_params(new_type);

    const auto &variants_data = house->is_merged() ? house_params.variants_merged.data : house_params.variants.data;
    if (!variants_data.empty()) {
        // OG variant index follows config order (_1, _2, ...); unordered_map iteration order is arbitrary.
        std::vector<const std::pair<const xstring, animation_t>*> ordered;
        ordered.reserve(variants_data.size());
        for (const auto& variant : variants_data) {
            ordered.push_back(&variant);
        }
        std::sort(ordered.begin(), ordered.end(),
          [](auto lhs, auto rhs) { return strcmp(lhs->first.c_str(), rhs->first.c_str()) < 0; });

        const size_t n = ordered.size();
        const size_t start = map_random_get(b.tile) % n;
        // Without art no variant has an image: keep the random pick so the key does not depend on data.
        d.image_key = ordered[start]->first;
        image_id = ordered[start]->second.first_img();
        for (size_t i = 0; i < n; i++) {
            const auto& variant = *ordered[(start + i) % n];
            const int candidate = variant.second.first_img();
            if (candidate > 0) {
                d.image_key = variant.first;
                image_id = candidate;
                break;
            }
        }
    }

    map_building_tiles_add(b.id, b.tile, b.size, image_id, TERRAIN_BUILDING);
    d.last_update_day = simtime().absolute_day(true);
    d.image_id = image_id;
}

int building_house::tax_income_deben() const {
    constexpr int income_unit = 10000;
    return (runtime_data().tax_income + income_unit / 2) / income_unit;
}

int16_t building_house::population_room() const {
    if (runtime_data().frog_infest_days > 0 || base.has_plague) {
        return 0;
    }

    const int mul = is_merged() ? 4 : 1;
    const int max_people = model().max_people * mul;
    const int house_pop = house_population();

    return (max_people - house_pop);
}

void building_house::change_to_vacant_lot() {
    auto &d = runtime_data();
    base.set_type(BUILDING_HOUSE_VACANT_LOT);

    d.population = 0;
    d.frog_infest_days = 0;
    int vacant_lot_id = anim(animkeys().house).first_img();

    // size>1 covers both merged 1x1's and non-merged residences/manors/estates;
    // is_merged is false on Common Residence and above.
    if (base.size <= 1) {
        map_image_set(base.tile, vacant_lot_id);
        return;
    }

    const int original_size = base.size;
    map_building_tiles_remove(base.id, base.tile);
    d.is_merged = 0;
    d.hsize = 1;
    base.size = 1;
    map_building_tiles_add(base.id, base.tile, 1, vacant_lot_id, TERRAIN_BUILDING);

    for (int dy = 0; dy < original_size; dy++) {
        for (int dx = 0; dx < original_size; dx++) {
            if (dx == 0 && dy == 0) {
                continue;
            }
            building* lot = building_house::create_vacant_lot(base.tile.shifted(dx, dy), vacant_lot_id);
            city_health().start_house_risks(*lot);
        }
    }
}

bool building_house::is_vacant_lot() const {
    if (runtime_data().frog_infest_days > 0 || base.has_plague) {
        return false;
    }
    return house_population() == 0;
}

static merge_data_t prepare_for_merge(int building_id, tile2i target, int num_tiles) {
    merge_data_t merged = {};
    int grid_offset = MAP_OFFSET(target);
    for (int i = 0; i < num_tiles; i++) {
        int house_offset = grid_offset + house_tile_offsets(i);
        if (map_terrain_is(house_offset, TERRAIN_BUILDING)) {
            auto house = city_buildings().at(house_offset)->dcast_house();
            if (house && house->id() != building_id && house->runtime_data().hsize) {
                if (house->runtime_data().frog_infest_days > 0) {
                    continue;
                }
                merged.population += house->house_population();
                for (int inv = 0; inv < INVENTORY_MAX; inv++) {
                    auto &housed = house->runtime_data();
                    merged.inventory[inv] += housed.inventory[inv];
                    merged.foods[inv] += housed.foods[inv];
                    housed.population = 0;
                    house->base.state = BUILDING_STATE_DELETED_BY_GAME;
                }
            }
        }
    }
    return merged;
}

void building_house::merge_impl(tile2i target) {
    const merge_data_t merged = prepare_for_merge(id(), target, 4);

    auto &d = runtime_data();
    base.size = 2;
    d.hsize = 2;
    d.population += merged.population;

    for (int i = 0; i < INVENTORY_MAX; i++) {
        d.foods[i] += merged.foods[i];
        d.inventory[i] += merged.inventory[i];
    }
    int image_id = house_image_group<false>(house_level()) + 4;

    if (anim("house").offset) {
        image_id += 1;
    }

    map_building_tiles_remove(id(), tile());
    base.tile = target;

    d.is_merged = true;
    map_building_tiles_add(id(), tile(), 2, image_id, TERRAIN_BUILDING);
}

void building_house::merge() {
    if (is_merged()) {
        return;
    }

    if (base.size > 1) {
        return;
    }

    if (runtime_data().frog_infest_days > 0) {
        return;
    }

    if (!game_features::gameplay_change_all_houses_merge) {
        if ((map_random_get(base.tile) & 7) >= 5)
            return;
    }

    int num_house_tiles = 0;
    for (int i = 0; i < 4; i++) {
        int tile_offset = base.tile.grid_offset() + house_tile_offsets(i);
        if (map_terrain_is(tile_offset, TERRAIN_BUILDING)) {
            auto other_house = city_buildings().at(tile_offset)->dcast_house();
            if (!other_house) {
                continue;
            }

            if (other_house->id() == base.id) {
                num_house_tiles++;
            } else if (other_house->state() == BUILDING_STATE_VALID && other_house->runtime_data().hsize
                     && (other_house->house_level() == house_level())
                     && !other_house->is_merged()
                     && other_house->runtime_data().frog_infest_days == 0) {
                num_house_tiles++;
            }
        }
    }

    if (num_house_tiles == 4) {
        merge_impl(tile2i(tilex() + expand_delta(0).x, tiley() + expand_delta(0).y));
    }
}

e_house_progress building_house::check_requirements(house_demands* demands) {
    auto &d = runtime_data();
    const model_house& model = this->model();

    // If house requires food and has been without food for too long, it should devolve
    if (model.food_types > 0 && model.days_without_food_devolve_threshold > 0) {
        if (d.days_without_food >= model.days_without_food_devolve_threshold) {
            return e_house_decay;
        }
    }

    e_house_progress status = check_evolve_desirability();
    if (!has_required_goods_and_services(0, demands)) { // check if it will devolve to previous step
        status = e_house_decay;
    } else if (status == e_house_evolve) { // check if it can evolve to the next step
        status = has_required_goods_and_services(1, demands);

        // House cannot evolve if it's been without food (only for houses that require food)
        if (model.food_types > 0 && d.days_without_food > 0) {
            status = e_house_none;
        }
    }

    return status;
}

// OG house_good_requirement: the model's goods amounts are for houses bigger than 1x1; a 1x1 house needs a quarter,
// rounded, but at least one.
static int house_good_requirement(int value, int size) {
    if (size == 1 && value > 0) {
        return std::max((value + 2) / 4, 1);
    }
    return value;
}

e_house_progress building_house::has_required_goods_and_services(int for_upgrade, house_demands* demands) {
    int level = house_level();
    if (for_upgrade) {
        ++level;
    }

    const model_house& model = get_model(level);
    // water
    int water = model.water;
    if (!base.has_water_access) {
        if (water >= 2) {
            ++demands->missing.fountain;
            return e_house_none;
        }
        if (water == 1 && !base.has_well_access) {
            ++demands->missing.well;
            return e_house_none;
        }
    }
    // entertainment
    int entertainment = model.entertainment;
    auto &d = runtime_data();
    if (d.entertainment < entertainment) {
        if (d.entertainment)
            ++demands->missing.more_entertainment;
        else {
            ++demands->missing.entertainment;
        }
        return e_house_none;
    }
    // education
    int education = model.education;
    if (d.education < education) {
        if (d.education)
            ++demands->missing.more_education;
        else {
            ++demands->missing.education;
        }
        return e_house_none;
    }

    if (education == 2) {
        ++demands->requiring.school;
        ++demands->requiring.library;
    } else if (education == 1)
        ++demands->requiring.school;

    // religion
    int religion = model.religion;
    if (d.num_gods < religion) {
        if (religion == 1) {
            ++demands->missing.religion;
            return e_house_none;
        } else if (religion == 2) {
            ++demands->missing.second_religion;
            return e_house_none;
        } else if (religion == 3) {
            ++demands->missing.third_religion;
            return e_house_none;
        }
    } else if (religion > 0)
        ++demands->requiring.religion;

    int dentist = model.dentist;
    if (d.dentist < dentist) {
        ++demands->missing.dentist;
        return e_house_none;
    }
    if (dentist == 1) {
        ++demands->requiring.dentist;
    }

    // OG house_evolve_checks.c: the model's "courthouse" column is checked against magistrate access.
    int courthouse = model.courthouse;
    if (d.magistrate < courthouse) {
        if (d.magistrate != 0) {
            ++demands->missing.courthouse;
        } else {
            ++demands->missing.any_courthouse;
        }
        return e_house_none;
    }
    if (courthouse == 2) {
        ++demands->requiring.courthouse;
        ++demands->requiring.more_courthouse;
    } else if (courthouse == 1) {
        ++demands->requiring.courthouse;
    }

    int health_need = model.health;
    if (d.health < health_need) {
        if (health_need >= 2) {
            ++demands->missing.more_health;
        } else {
            ++demands->missing.health;
        }
        return e_house_none;
    }
    if (health_need > 0) {
        ++demands->requiring.health;
    }

    int foodtypes_required = model.food_types;
    int foodtypes_available = 0;
    for (int i = INVENTORY_MIN_FOOD; i < INVENTORY_MAX_FOOD; i++) {
        foodtypes_available += (d.foods[i] > 0) ? 1 : 0;
    }

    if (foodtypes_available < foodtypes_required) {
        ++demands->missing.food;
        return e_house_none;
    }

    const int size = base.size;
    if (d.inventory[INVENTORY_GOOD1] < house_good_requirement(model.pottery, size)) {
        return e_house_none;
    }

    if (house_good_requirement(model.beer, size) != 0 && d.inventory[INVENTORY_GOOD4] <= 0) {
        return e_house_none;
    }

    if (d.inventory[INVENTORY_GOOD3] < house_good_requirement(model.linen, size)) {
        return e_house_none;
    }

    const int jewelry = house_good_requirement(model.jewelry, size);
    if (d.inventory[INVENTORY_GOOD2] < jewelry) {
        return e_house_none;
    }

    if (jewelry >= 2 && city_resource().luxury_goods_kinds < 2) {
        ++demands->missing.second_luxury;
        return e_house_none;
    }

    // fancy bazaar access (for high-level houses)
    if (model.fancy_bazaar && d.fancy_bazaar_access <= 0) {
        return e_house_none;
    }

    return e_house_evolve;
}

bool building_house::has_devolve_delay(int status) {
    auto &d = runtime_data();
    const int max_delay = model().devolve_delay;
    if (status == e_house_decay && d.devolve_delay < max_delay) {
        d.devolve_delay++;
        return true;
    } else {
        d.devolve_delay = 0;
        return false;
    }
}

void building_house::decay_tax_coverage() {
    if (!is_valid() || !hsize()) {
        return;
    }

    auto &housed = runtime_data();
    if (housed.tax_coverage) {
        housed.tax_coverage--;
    }
}

void building_house::update_monthly_nobles_toothache() {
    if (!game_features::gameplay_change_dentist_toothache.to_bool()) {
        return;
    }

    if (!is_nobles() || house_population() <= 0) {
        return;
    }

    auto &housed = runtime_data();
    housed.toothache_probability = std::min<uint8_t>(housed.toothache_probability + 10, 100);

    const int random_value = random_hash(simtime().absolute_day(true), id(), RANDOM_SALT_HOUSE_TOOTHACHE) % 100;
    if (random_value < housed.toothache_probability) {
        housed.toothache_probability = 0;
        housed.nobles_with_bad_teeth = std::min<uint8_t>(housed.nobles_with_bad_teeth + 1, 255);
    }
}

void building_house::decay_services() {
    if (!hsize()) {
        return;
    }

    auto &housed = runtime_data();

    // OG Bast complex: entertainers / educators / health providers last longer.
    bool decay_extended_services = true;
    const building_id complex_id = city_temple_complexes().id(BUILDING_TEMPLE_COMPLEX_BAST);
    if (complex_id) {
        const auto &params = building_temple_complex_bast::current_params();
        if (params.service_decay_skip_odd_months && (simtime().month & 1)) {
            decay_extended_services = false;
        }
    }

    if (decay_extended_services) {
        decay_service(housed.booth_juggler);
        decay_service(housed.bandstand_juggler);
        decay_service(housed.bandstand_musician);
        decay_service(housed.pavillion_musician);
        decay_service(housed.senet_player);
        decay_service(housed.zookeeper);
        decay_service(housed.bullfighter);
        decay_service(housed.school);
        decay_service(housed.library);
        decay_service(housed.academy);
        decay_service(housed.apothecary);
        decay_service(housed.dentist);
        decay_service(housed.mortuary);
        decay_service(housed.physician);
    }

    decay_service(housed.magistrate);
    decay_service(housed.water_supply);
    decay_service(housed.temple_osiris);
    decay_service(housed.temple_ra);
    decay_service(housed.temple_ptah);
    decay_service(housed.temple_seth);
    decay_service(housed.temple_bast);
    decay_service(housed.bazaar_access);
    decay_service(housed.drunkard_active);
}

bool building_house::can_expand(int num_tiles, tile2i& target) {
    if (runtime_data().frog_infest_days > 0) {
        return false;
    }

    auto absorbable = [this](building_house *other) {
        if (!other || other->id() == id()) {
            return false;
        }
        if (!other->is_valid() || !other->hsize()) {
            return false;
        }
        if (other->runtime_data().frog_infest_days > 0) {
            return false;
        }
        return other->house_level() <= house_level();
    };

    // merge with other houses
    for (int dir = 0; dir < MAX_DIR; dir++) {
        int base_offset = expand_delta(dir).offset + base.tile.grid_offset();
        int ok_tiles = 0;
        for (int i = 0; i < num_tiles; i++) {
            int tile_offset = base_offset + house_tile_offsets(i);
            if (map_terrain_is(tile_offset, TERRAIN_BUILDING)) {
                auto other_house = city_buildings().at(tile_offset)->dcast_house();
                if (!other_house) {
                    continue;
                }

                if (other_house->id() == id()) {
                    ok_tiles++;
                } else if (absorbable(other_house)) {
                    ok_tiles++;
                }
            }
        }
        if (ok_tiles == num_tiles) {
            target = tile2i(tilex() + expand_delta(dir).x, tiley() + expand_delta(dir).y);
            return true;
        }
    }
    // merge with houses and empty terrain
    for (int dir = 0; dir < MAX_DIR; dir++) {
        int base_offset = expand_delta(dir).offset + base.tile.grid_offset();
        int ok_tiles = 0;
        for (int i = 0; i < num_tiles; i++) {
            int tile_offset = base_offset + house_tile_offsets(i);
            if (!map_terrain_is(tile_offset, TERRAIN_NOT_CLEAR)) {
                ok_tiles++;
                continue;
            }

            if (!map_terrain_is(tile_offset, TERRAIN_BUILDING)) {
                continue;
            }

            auto other_house = city_buildings().at(tile_offset)->dcast_house();
            if (!other_house) {
                continue;
            }

            if (other_house->id() == id()) {
                ok_tiles++;
                continue;
            }

            if (absorbable(other_house)) {
                ok_tiles++;
            }
        }

        if (ok_tiles == num_tiles) {
            target = tile2i(tilex() + expand_delta(dir).x, tiley() + expand_delta(dir).y);
            return true;
        }
    }
    // merge with houses, empty terrain and gardens
    for (int dir = 0; dir < MAX_DIR; dir++) {
        int base_offset = expand_delta(dir).offset + base.tile.grid_offset();
        int ok_tiles = 0;
        for (int i = 0; i < num_tiles; i++) {
            int tile_offset = base_offset + house_tile_offsets(i);
            if (!map_terrain_is(tile_offset, TERRAIN_NOT_CLEAR)) {
                ok_tiles++;
                continue;
            }

            if (map_terrain_is(tile_offset, TERRAIN_GARDEN) && !game_features::gameplay_change_houses_dont_expand_into_gardens) {
                ok_tiles++;
                continue;
            }

            if (!map_terrain_is(tile_offset, TERRAIN_BUILDING)) {
                continue;
            }

            auto other_house = city_buildings().at(tile_offset)->dcast_house();
            if (!other_house) {
                continue;
            }

            if (other_house->id() == id()) {
                ok_tiles++;
                continue;
            }

            ok_tiles += absorbable(other_house) ? 1 : 0;
        }
        if (ok_tiles == num_tiles) {
            target = tile2i(tilex() + expand_delta(dir).x, tiley() + expand_delta(dir).y);
            return true;
        }
    }

    runtime_data().no_space_to_expand = 1;
    return false;
}

e_house_progress building_house::check_evolve_desirability() {
    const int level = house_level();
    const int evolve_des = (level >= HOUSE_PALATIAL_ESTATE) ? 1000 : model() .evolve_desirability;

    const int current_des = base.current_desirability;
    e_house_progress status;

    auto &d = runtime_data();
    if (current_des <= model().devolve_desirability) {
        status = e_house_decay;
        d.evolve_text = "#cannot_evolve_cause_low_desirability";
    } else if (current_des >= evolve_des) {
        status = e_house_evolve;
        d.evolve_text = "#house_upgrade_inprogress";
    } else {
        status = e_house_none;
        d.evolve_text = "#house_upgrade_inprogress";
    }

    return status;
}

static void create_house_tile(e_building_type type, tile2i tile, int image_id, int population, xspan<int> inventory, xspan<int> foods) {
    auto house = city_buildings().create(type, tile, 0)->dcast_house();
    city_health().start_house_risks(house->base);

    auto &housed = house->runtime_data();
    housed.population = population;
    for (int i = 0; i < INVENTORY_MAX; i++) {
        housed.foods[i] = foods[i];
        housed.inventory[i] = inventory[i];
    }
    house->base.distance_from_entry = 0;
    map_building_tiles_add(house->id(), house->tile(), 1, image_id + (map_random_get(house->tile()) & 1), TERRAIN_BUILDING);
}

static void split_size2(building* b, e_building_type new_type) {
    int inventory_per_tile[INVENTORY_MAX];
    int inventory_remainder[INVENTORY_MAX];
    int foods_per_tile[INVENTORY_MAX];
    int foods_remainder[INVENTORY_MAX];

    auto house = b->dcast_house();
    auto &housed = house->runtime_data();
    for (int i = 0; i < INVENTORY_MAX; i++) {
        inventory_per_tile[i] = housed.inventory[i] / 4;
        inventory_remainder[i] = housed.inventory[i] % 4;
        foods_per_tile[i] = housed.foods[i] / 4;
        foods_remainder[i] = housed.foods[i] % 4;
    }

    int population_per_tile = housed.population / 4;
    int population_remainder = housed.population % 4;

    map_building_tiles_remove(b->id, b->tile);

    // main tile
    b->set_type(new_type);
    b->size = 1;
    housed.hsize = 1;
    housed.is_merged = false;
    housed.population = population_per_tile + population_remainder;
    for (int i = 0; i < INVENTORY_MAX; i++) {
        housed.inventory[i] = inventory_per_tile[i] + inventory_remainder[i];
        housed.foods[i] = foods_per_tile[i] + foods_remainder[i];
    }
    b->distance_from_entry = 0;

    const int image_id = house_image_group<true>(house->house_level());
    map_building_tiles_add(b->id, b->tile, b->size, image_id + (map_random_get(b->tile) & 1), TERRAIN_BUILDING);

    // the other tiles (new buildings)
    create_house_tile(b->type, b->tile.shifted(1, 0), image_id, population_per_tile, inventory_per_tile, foods_per_tile);
    create_house_tile(b->type, b->tile.shifted(0, 1), image_id, population_per_tile, inventory_per_tile, foods_per_tile);
    create_house_tile(b->type, b->tile.shifted(1, 1), image_id, population_per_tile, inventory_per_tile, foods_per_tile);
}

static void split_size3(building* b) {
    int inventory_per_tile[INVENTORY_MAX];
    int inventory_remainder[INVENTORY_MAX];
    int foods_per_tile[INVENTORY_MAX];
    int foods_remainder[INVENTORY_MAX];

    auto house = b->dcast_house();
    auto &housed = house->runtime_data();
    for (int i = 0; i < INVENTORY_MAX; i++) {
        inventory_per_tile[i] = housed.inventory[i] / 9;
        inventory_remainder[i] = housed.inventory[i] % 9;
        foods_per_tile[i] = housed.foods[i] / 9;
        foods_remainder[i] = housed.foods[i] % 9;
    }

    int population_per_tile = housed.population / 9;
    int population_remainder = housed.population % 9;

    map_building_tiles_remove(b->id, b->tile);

    // main tile
    b->set_type(BUILDING_HOUSE_SPACIOUS_APARTMENT);
    b->size = 1;
    housed.hsize = 1;
    housed.is_merged = false;
    housed.population = population_per_tile + population_remainder;
    for (int i = 0; i < INVENTORY_MAX; i++) {
        housed.inventory[i] = inventory_per_tile[i] + inventory_remainder[i];
        housed.foods[i] = foods_per_tile[i] + foods_remainder[i];
    }
    b->distance_from_entry = 0;

    const int image_id = house_image_group<true>(house->house_level());
    map_building_tiles_add(b->id, b->tile, b->size, image_id + (map_random_get(b->tile) & 1), TERRAIN_BUILDING);

    // the other tiles (new buildings)
    create_house_tile(b->type, b->tile.shifted(0, 1), image_id, population_per_tile, inventory_per_tile, foods_per_tile);
    create_house_tile(b->type, b->tile.shifted(1, 1), image_id, population_per_tile, inventory_per_tile, foods_per_tile);
    create_house_tile(b->type, b->tile.shifted(2, 1), image_id, population_per_tile, inventory_per_tile, foods_per_tile);
    create_house_tile(b->type, b->tile.shifted(0, 2), image_id, population_per_tile, inventory_per_tile, foods_per_tile);
    create_house_tile(b->type, b->tile.shifted(1, 2), image_id, population_per_tile, inventory_per_tile, foods_per_tile);
    create_house_tile(b->type, b->tile.shifted(2, 2), image_id, population_per_tile, inventory_per_tile, foods_per_tile);
}

void building_house::split(tile2i target, int num_tiles) {
    int grid_offset = MAP_OFFSET(target);
    for (int i = 0; i < num_tiles; i++) {
        int tile_offset = grid_offset + house_tile_offsets(i);
        if (!map_terrain_is(tile_offset, TERRAIN_BUILDING)) {
            continue;
        }

        auto other_house = city_buildings().at(tile_offset)->dcast_house();
        if (!other_house) {
            continue;
        }

        if (other_house->id() != id() && (other_house->runtime_data().hsize > 0)) {
            if (other_house->is_merged()) {
                split_size2(&other_house->base, other_house->type());
            } else if (other_house->runtime_data().hsize == 2) {
                split_size2(&other_house->base, BUILDING_HOUSE_SPACIOUS_APARTMENT);
            } else if (other_house->runtime_data().hsize == 3) {
                split_size3(&other_house->base);
            }
        }
    }
}

const model_house &building_house::model() const {
    return get_model(house_level());
}

void building_house::devolve_to_smaller(e_building_type new_type, int new_size, int divisor, bool random_variant) {
    auto &housed = runtime_data();
    const int population = house_population();

    map_building_tiles_remove(id(), tile());
    base.set_type(new_type);
    base.size = new_size;
    housed.hsize = new_size;
    housed.is_merged = false;
    housed.population = population / divisor + population % divisor;
    for (int i = 0; i < INVENTORY_MAX; i++) {
        housed.inventory[i] = housed.inventory[i] / divisor + housed.inventory[i] % divisor;
        housed.foods[i] = housed.foods[i] / divisor + housed.foods[i] % divisor;
    }
    base.distance_from_entry = 0;

    int image_id = house_image_group<true>(house_level());
    if (random_variant) {
        image_id += map_random_get(tile()) & 1;
    }
    map_building_tiles_add(id(), tile(), new_size, image_id, TERRAIN_BUILDING);

    for (int i = 0; i <= new_size; i++) {
        map_terrain_add(tile().shifted(new_size, i), TERRAIN_GARDEN);
        map_terrain_add(tile().shifted(i, new_size), TERRAIN_GARDEN);
    }
    map_tiles_gardens_update_all();
    routing().update_land();
}

void building_house_common_manor::devolve_to_fancy_residence() {
    devolve_to_smaller(BUILDING_HOUSE_FANCY_RESIDENCE, 2, 6, true);
}

void building_house_modest_estate::devolve_to_statel_manor() {
    devolve_to_smaller(BUILDING_HOUSE_STATELY_MANOR, 3, 8, false);
}

void building_house::check_for_corruption() {
    //data.house.no_space_to_expand = 0;
    //
    //// house offset is corrupted??
    //if (tile().grid_offset() != MAP_OFFSET(tilex(), tiley())
    //    || map_building_at(tile().grid_offset()) != house->id) {
    //    int map_width = scenario_map_data()->width;
    //    int map_height = scenario_map_data()->height;
    //    //        int map_width, map_height;
    //    //        map_grid_size(&map_width, &map_height); // get map size and store in temp vars
    //
    //    // go through tiles and find tile belonging to the house
    //    for (int y = 0; y < map_height; y++) {
    //        for (int x = 0; x < map_width; x++) {
    //            int grid_offset = MAP_OFFSET(x, y); // get offset of current tile (global map tile offset)
    //            if (map_building_at(grid_offset) == house->id) { // does this tile belong to the house I'm searching for??
    //                house->tile.set(grid_offset);
    //                //                    house->tile.grid_offset() = grid_offset; // set house offset to this tile's
    //                //                    offset (i.e. lowest x & y; north-west corner) house->tile.x() =
    //                //                    MAP_X(grid_offset); // set house coords (x) to tile's coords (x)
    //                //                    house->tile.y() = MAP_Y(grid_offset); // set house coords (y) to tile's coords
    //                //                    (y) building_totals_add_corrupted_house(0);
    //                return;
    //            }
    //        }
    //    }
    //    //        building_totals_add_corrupted_house(1);
    //    house->state = BUILDING_STATE_RUBBLE;
    //}
}

void building_house::on_create(int orientation) {
    auto &d = runtime_data();
    base.common_health = 100;
    d.house_happiness = 50;
    d.crime_risk = (uint16_t)model().crime_risk_base;

    if (house_level() == 0) {
        d.population = 0;
    }

    d.hsize = 0;
    d.fade_alpha = 0;
    if (type() >= BUILDING_HOUSE_CRUDE_HUT && type() <= BUILDING_HOUSE_SPACIOUS_APARTMENT) {
        d.hsize = 1;
    } else if (type() >= BUILDING_HOUSE_COMMON_RESIDENCE && type() <= BUILDING_HOUSE_FANCY_RESIDENCE) {
        d.hsize = 2;
    } else if (type() >= BUILDING_HOUSE_COMMON_MANOR && type() <= BUILDING_HOUSE_STATELY_MANOR) {
        d.hsize = 3;
    } else if (type() >= BUILDING_HOUSE_MODEST_ESTATE && type() <= BUILDING_HOUSE_PALATIAL_ESTATE) {
        d.hsize = 4;
    }
}

void building_house::on_map_start(const scenario_map_building_t& row) {
    auto& d = runtime_data();
    if (row.size > 1) {
        base.size = row.size;
        d.hsize = row.size;
        d.is_merged = 1;
        change_to(base, type(), true);
    }

    d.population = row.population;
    d.highest_population = row.population;
    city_population().add(row.population);

    const auto& services = row.services;
    d.water_supply = services.water_supply;
    d.booth_juggler = services.booth_juggler;
    d.bandstand_musician = services.bandstand_musician;
    d.pavillion_dancer = services.pavillion_dancer;
    d.senet_player = services.senet_player;
    d.magistrate = services.magistrate;
    d.school = services.school;
    d.library = services.library;
    d.apothecary = services.apothecary;
    d.dentist = services.dentist;
    d.mortuary = services.mortuary;
    d.physician = services.physician;
    d.zookeeper = services.zookeeper;
    d.temple_osiris = services.temple_osiris;
    d.temple_ra = services.temple_ra;
    d.temple_ptah = services.temple_ptah;
    d.temple_seth = services.temple_seth;
    d.temple_bast = services.temple_bast;
    d.house_happiness = services.house_happiness;
    for (const auto& stored : row.stored) {
        for (int slot = INVENTORY_MIN_FOOD; slot < INVENTORY_MAX_FOOD; ++slot) {
            if (city_resource().allowed_foods(slot) == stored.type) {
                d.foods[slot] = stored.value;
            }
        }
    }
}

void building_house::on_destroy() {
    city_population().remove_home_removed(house_population());
}

void building_house::on_post_load() {
    building_impl::on_post_load();

    auto &d = runtime_data();

    // Repair pre-fix corrupt state: a 1x1-tier type on a 2x2 non-merged
    // footprint can persist from saves that hit the old Common Residence
    // devolve bug. Split before re-binding tiles or hunting for the image_key.
    const bool target_is_1x1_tier = (base.type >= BUILDING_HOUSE_CRUDE_HUT && base.type <= BUILDING_HOUSE_SPACIOUS_APARTMENT);
    if (target_is_1x1_tier && base.size == 2 && !d.is_merged) {
        split_size2(&base, base.type);
        return;
    }

    const int imgid = map_image_at(tile());
    map_building_tiles_add(id(), tile(), size(), imgid, TERRAIN_BUILDING);

    const auto &house_params = get_house_params(base.type);
    // Without art imgid and every variant are IMAGE_ID_MISSING: leave the key empty rather than guess.
    const bool has_art = imgid > 0;
    if (d.image_key.empty() && has_art) {
        const auto &variants = house_params.variants.data;
        auto it = std::find_if(variants.begin(), variants.end(), [imgid] (auto &i) { return i.second.first_img() == imgid; });
        if (it != variants.end()) {
            d.image_key = it->first;
        }
    }

    if (d.image_key.empty() && has_art) {
        const auto &variants_merged = house_params.variants_merged.data;
        auto it = std::find_if(variants_merged.begin(), variants_merged.end(), [imgid] (auto &i) { return i.second.first_img() == imgid; });
        if (it != variants_merged.end()) {
            d.image_key = it->first;
        }
    }
}

e_house_progress building_house::check_evolve_status(house_demands *demands) {
    return check_requirements(demands);
}


bool building_house::evolve(house_demands *demands) {
    if (house_population() <= 0) {
        return false;
    }

    const house_params_t &params = get_house_params(type());
    if (params.merge_before_evolve) {
        merge();
    }

    const e_house_progress status = check_evolve_status(demands);
    if (!params.skip_devolve_delay && has_devolve_delay(status)) {
        return false;
    }

    if (status == e_house_evolve) {
        if (evolve_expand()) {
            return true;
        }

        if (params.evolve_to != BUILDING_NONE) {
            change_to(base, params.evolve_to);
        }
    } else if (status == e_house_decay) {
        if (params.devolve_to != BUILDING_NONE) {
            change_to(base, params.devolve_to);
        } else {
            devolve_special();
        }
    }

    return false;
}

bool building_house_spacious_apartment::evolve_expand() {
    tile2i target;
    if (!can_expand(4, target)) {
        return false;
    }

    runtime_data().is_merged = false;
    expand_to_common_residence(target);
    map_tiles_gardens_update_all();
    return true;
}

void building_house_common_residence::devolve_special() {
    // 2x2 -> 1x1: split the footprint, otherwise 3 tiles render black.
    split_size2(&base, BUILDING_HOUSE_SPACIOUS_APARTMENT);
}

bool building_house_fancy_residence::evolve_expand() {
    tile2i target;
    if (!can_expand(9, target)) {
        return false;
    }

    expand_to_common_manor(target);
    map_tiles_gardens_update_all();
    return true;
}

void building_house_common_manor::devolve_special() {
    devolve_to_fancy_residence();
}

bool building_house_stately_manor::evolve_expand() {
    tile2i target;
    if (!can_expand(16, target)) {
        return false;
    }

    expand_to_modest_estate(target);
    map_tiles_gardens_update_all();
    return true;
}

void building_house_modest_estate::devolve_special() {
    devolve_to_statel_manor();
}

e_house_progress building_house_palatial_estate::check_evolve_status(house_demands *demands) {
    e_house_progress status = check_evolve_desirability();
    if (!has_required_goods_and_services(0, demands)) {
        status = e_house_decay;
    }

    return status;
}

void building_house_spacious_apartment::expand_to_common_residence(tile2i target) {
    split(target, 4);
    const merge_data_t merged = prepare_for_merge(id(), target, 4);

    auto &housed = runtime_data();

    base.set_type(BUILDING_HOUSE_COMMON_RESIDENCE);
    base.size = 2;
    housed.hsize = 2;
    housed.population += merged.population;
    for (int i = 0; i < INVENTORY_MAX; i++) {
        housed.foods[i] += merged.foods[i];
        housed.inventory[i] += merged.inventory[i];
    }
    int image_id = house_image_group<true>(house_level()) + (map_random_get(tile().grid_offset()) & 1);
    map_building_tiles_remove(id(), tile());
    base.tile = target;
    map_building_tiles_add(id(), tile(), base.size, image_id, TERRAIN_BUILDING);
}

void building_house_fancy_residence::expand_to_common_manor(tile2i target) {
    split(target, 9);
    const merge_data_t merged = prepare_for_merge(id(), target, 9);

    auto &housed = runtime_data();
    base.set_type(BUILDING_HOUSE_COMMON_MANOR);
    base.size = 3;
    housed.hsize = 3;
    housed.population += merged.population;

    for (int i = 0; i < INVENTORY_MAX; i++) {
        housed.foods[i] += merged.foods[i];
        housed.inventory[i] += merged.inventory[i];
    }

    int image_id = house_image_group<true>(house_level());
    map_building_tiles_remove(id(), base.tile);
    base.tile = target;
    map_building_tiles_add(id(), base.tile, base.size, image_id, TERRAIN_BUILDING);
}

void building_house_common_manor::update_month() {
    building_house::update_month();
    update_monthly_nobles_toothache();
}

void building_house_spacious_manor::update_month() {
    building_house::update_month();
    update_monthly_nobles_toothache();
}

void building_house_elegant_manor::update_month() {
    building_house::update_month();
    update_monthly_nobles_toothache();
}

void building_house_stately_manor::expand_to_modest_estate(tile2i target) {
    split(target, 16);
    const merge_data_t merged = prepare_for_merge(id(), target, 16);

    auto &housed = runtime_data();

    base.set_type(BUILDING_HOUSE_MODEST_ESTATE);
    base.size = 4;
    housed.hsize = 4;
    housed.population += merged.population;
    for (int i = 0; i < INVENTORY_MAX; i++) {
        housed.foods[i] += merged.foods[i];
        housed.inventory[i] += merged.inventory[i];
    }
    int image_id = house_image_group<true>(house_level());
    map_building_tiles_remove(id(), tile());
    base.tile = target;
    map_building_tiles_add(id(), tile(), base.size, image_id, TERRAIN_BUILDING);
}

void building_house_stately_manor::update_month() {
    building_house::update_month();
    update_monthly_nobles_toothache();
}

void building_house_modest_estate::update_month() {
    building_house::update_month();
    update_monthly_nobles_toothache();
}

void building_house_palatial_estate::update_month() {
    building_house::update_month();
    update_monthly_nobles_toothache();
}

void building_house::update_fade_alpha() {
    auto &d = runtime_data();

    // Check if cursor is over this house building
    screen_city_t& screen_city();
    tile2i current_tile = screen_city().current_tile;

    bool is_hovered = false;
    if (current_tile.valid()) {
        int hover_building_id = map_building_at(current_tile);
        building* hover_b = building_get(hover_building_id);

        if (hover_b && hover_b->main()->id == base.main()->id && hover_b->dcast_house()) {
            is_hovered = true;
        }
    }

    if (is_hovered) {
        if (d.fade_alpha < 255) {
            d.fade_alpha = std::min<int>(255, d.fade_alpha + 15); // Increase by 15 per frame
        }
    } else {
        if (d.fade_alpha > 0) {
            d.fade_alpha = std::max<int>(0, d.fade_alpha - 10); // Decrease by 10 per frame
        }
    }
}

bool building_house::draw_ornaments_and_animations_height(painter &ctx, vec2i point, tile2i tile, color color_mask) {
    building_impl::draw_ornaments_and_animations_height(ctx, point, tile, color_mask);

    if (!game_features::gameui_house_interior) {
        return true;
    }

    update_fade_alpha();

    auto &d = runtime_data();
    if (d.fade_alpha > 0) {
        const auto &params = get_house_params(base.type);

        if (!params.variants_merged_inside.empty() && is_merged()) {
            const auto& ranim = params.variants_merged_inside[d.image_key];

            if (ranim.first_img() > 0) {
                auto& command = render_queue().push_sub(ctx, render_command_t::ert_drawtile);
                command.image_id = ranim.first_img();
                command.pixel = point;
                command.mask = (d.fade_alpha << COLOR_BITSHIFT_ALPHA) | (color_mask != 0 ? (color_mask & 0x00FFFFFF) : 0x00FFFFFF);
                command.flags = ImgFlag_Alpha;
            }
        }
    }

    return true;
}

bool building_house::target_route_tile_blocked(int grid_offset) const {
    return house_level() > 0 || house_population() > 0;
}

svector<e_building_type, BUILDING_MAX> building_house_types() {
    svector<e_building_type, BUILDING_MAX> types;
    for (int type = BUILDING_NONE + 1; type < BUILDING_MAX; ++type) {
        if (building_static_params::get((e_building_type)type).flags.is_house) {
            types.push_back((e_building_type)type);
        }
    }
    return types;
}
void building_house::warn_after_plots_placed() {
    const auto& rules = construction_warnings_t::params();
    if (city_population().current < rules.min_population) {
        return;
    }

    auto warn = [](const xstring& id) {
        if (!id.empty()) {
            events::emit(event_construction_warning{id});
        }
    };
    const int produced
      = calc_percentage<int>(city_food_supply().percentage(), city_resource().food_consumed_last_month());
    if (!scenario().kingdom_supplies_grain && produced < rules.min_food_produced_percent) {
        warn(rules.eating_more_than_produced);
    }
    const bool first_mission = scenario().mode() == e_scenario_normal && scenario().campaign_scenario_id == 0;
    if (!first_mission && city_labor().unemployment_percentage > rules.max_unemployment_percent) {
        warn(rules.too_few_jobs);
    }
    if ((int)city_resource().granary_total_stored <= city_resource().food_needed_per_month / 2) {
        warn(rules.low_food);
    }
}
