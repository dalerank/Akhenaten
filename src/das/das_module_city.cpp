#include "daScript/daScript.h"
#include "daScript/ast/ast_generate.h"
#include "daScript/ast/ast_handle.h"

#include "building/building_impl.h"
#include "building/building_industry.h"
#include "building/building_farm.h"
#include "building/building_house.h"
#include "building/building_temple_complex.h"
#include "building/monument_mastaba_engine.h"
#include "building/monument_pyramid_ramp.h"
#include "building/monuments.h"
#include "city/city_finance.h"
#include "game/game_events.h"
#include "game/difficulty.h"
#include "grid/clay.h"
#include "grid/copper.h"
#include "grid/gems.h"
#include "grid/golden.h"
#include "grid/granite.h"
#include "grid/limestone.h"
#include "grid/sandstone.h"
#include "grid/stone.h"
#include "city/buildings.h"
#include "city/city_buildings.h"
#include "city/city_figures.h"
#include "city/city_resource.h"
#include "city/city_temple_complexes.h"
#include "city/city_warnings.h"
#include "core/calc.h"
#include "empire/empire.h"
#include "core/random.h"
#include "core/system_time.h"
#include "das/das_types.h"
#include "figure/figure_static_params.h"
#include "figure/formation.h"
#include "figure/formation_layout.h"
#include "grid/figure.h"
#include "grid/grid.h"
#include "grid/ring.h"
#include "grid/terrain.h"
#include "io/gamestate/boilerplate.h"
#include "scenario/scenario.h"

#include <algorithm>
#include <array>
#include <cstring>

struct das_figure_view {
    int32_t id = 0;

    const figure& record() const { return *figure_get(id); }
    tile2i tile() const { return tile2i(record().tile.x(), record().tile.y()); }
    e_figure_type type() const { return record().type; }
    int32_t category() const { return (int32_t)record().category(); }
    int32_t action_state() const { return (int32_t)record().action_state; }
    bool valid() const { return record().is_valid(); }
    bool alive() const { return record().is_alive(); }
    bool dead() const { return figure_get(id)->is_dead(); }
    int32_t damage() const { return (int32_t)record().damage; }
    int32_t next_on_tile() const { return (int32_t)record().next_figure; }
    int32_t targeted_by_figure_id() const { return (int32_t)record().targeted_by_figure_id; }
};

MAKE_TYPE_FACTORY(FigureView, das_figure_view);

namespace {

    struct das_city_bindings {
        static const das_figure_view* figure_view(int32_t id) {
            static const std::array<das_figure_view, MAX_FIGURES> views = [] {
                std::array<das_figure_view, MAX_FIGURES> result{};
                for (int i = 0; i < MAX_FIGURES; i++) {
                    result[i].id = i;
                }
                return result;
            }();
            return (id > 0 && id < MAX_FIGURES) ? &views[id] : nullptr;
        }

        static tile2i tile_make(int32_t x, int32_t y) { return tile2i(x, y); }
        static tile2i tile_invalid() { return tile2i(); }
        static tile2i tile_copy(const tile2i& tile) { return tile2i(tile.x(), tile.y()); }
        static tile2i tile_rebuilt(tile2i tile) { return tile2i(tile.x(), tile.y()); }
        static int32_t tile_x(const tile2i& tile) { return tile.x(); }
        static int32_t tile_y(const tile2i& tile) { return tile.y(); }
        static bool tile_valid(const tile2i& tile) { return tile.valid(); }
        static bool tile_equal(const tile2i& a, const tile2i& b) { return a.x() == b.x() && a.y() == b.y(); }
        static bool tile_not_equal(const tile2i& a, const tile2i& b) { return !tile_equal(a, b); }

        static tile2i tile_add(const tile2i& tile, das::int2 offset) {
            return tile2i(tile.x() + offset.x, tile.y() + offset.y);
        }

        static das::int2 tile_sub(const tile2i& a, const tile2i& b) { return das::int2(a.x() - b.x(), a.y() - b.y()); }

        static bool tile_inside(const tile2i& tile) { return tile.valid() && map_grid_is_inside(tile, 1); }
        static int32_t tile_terrain(const tile2i& tile) { return tile_inside(tile) ? map_terrain_get(tile) : 0; }
        static int32_t tile_figure_id(const tile2i& tile) { return tile_inside(tile) ? map_figure_id_get(tile) : 0; }
        static int32_t tile_clay(const tile2i& tile) { return tile_inside(tile) ? map_get_clay(tile) : 0; }

        static void tile_deplete_clay(const tile2i& tile, int32_t amount) {
            if (tile_inside(tile)) {
                ::map_clay_deplete(tile, amount);
            }
        }

        static int32_t tile_deposit(const tile2i& tile, e_resource resource) {
            if (!tile_inside(tile)) {
                return 0;
            }
            switch (resource) {
            case RESOURCE_CLAY:
                return map_get_clay(tile);
            case RESOURCE_COPPER:
                return map_get_copper(tile);
            case RESOURCE_GEMS:
                return map_get_gems(tile);
            case RESOURCE_GOLD:
                return map_get_golden(tile);
            case RESOURCE_GRANITE:
                return map_get_granite(tile);
            case RESOURCE_LIMESTONE:
                return map_get_limestone(tile);
            case RESOURCE_SANDSTONE:
                return map_get_sandstone(tile);
            case RESOURCE_STONE:
                return map_get_stone(tile);
            default:
                return 0;
            }
        }

        static void tile_deplete(const tile2i& tile, e_resource resource, int32_t amount) {
            if (!tile_inside(tile)) {
                return;
            }
            switch (resource) {
            case RESOURCE_CLAY:
                map_clay_deplete(tile, amount);
                break;
            case RESOURCE_COPPER:
                map_copper_deplete(tile, amount);
                break;
            case RESOURCE_GEMS:
                map_gems_deplete(tile, amount);
                break;
            case RESOURCE_GOLD:
                map_golden_deplete(tile, amount);
                break;
            case RESOURCE_GRANITE:
                map_granite_deplete(tile, amount);
                break;
            case RESOURCE_LIMESTONE:
                map_limestone_deplete(tile, amount);
                break;
            case RESOURCE_SANDSTONE:
                map_sandstone_deplete(tile, amount);
                break;
            case RESOURCE_STONE:
                map_stone_deplete(tile, amount);
                break;
            default:
                break;
            }
        }

        static bool tile_terrain_in_area(const tile2i& tile, int32_t size, int32_t terrain) {
            return map_terrain_exists_tile_in_area_with_type(tile, size, terrain);
        }

        static bool tile_terrain_in_radius(const tile2i& tile, int32_t size, int32_t radius, int32_t terrain) {
            return map_terrain_exists_tile_in_radius_with_type(tile, size, radius, terrain);
        }

        static int32_t tile_monument_progress(const tile2i& tile) { return (int32_t)map_monuments_get_progress(tile); }

        static tile2i tile_neighbour(const tile2i& tile, int32_t direction) {
            return tile_rebuilt(tile2i(tile.grid_offset() + map_grid_direction_delta(direction)));
        }

        static void figure_move(figure& f, const tile2i& tile) {
            if (!tile_inside(tile)) {
                return;
            }
            f.map_figure_remove();
            f.previous_tile = f.tile;
            f.tile = tile;
            f.cc_coords.x = 15 * tile.x();
            f.cc_coords.y = 15 * tile.y();
            f.map_figure_add();
        }

        static e_figure_type figure_type(const figure& f) { return f.type; }

        static tile2i figure_tile(const figure& f) { return tile_copy(f.tile); }
        static tile2i figure_destination(const figure& f) { return tile_copy(f.destination_tile); }
        static tile2i figure_view_tile(const das_figure_view& view) { return view.tile(); }
        static void figure_set_destination(figure& f, const tile2i& tile) { f.destination_tile = tile; }

        static int32_t figure_spawn(e_figure_type type, const tile2i& tile) {
            if (type <= FIGURE_NONE || type >= FIGURE_MAX) {
                return 0;
            }
            if (!tile_inside(tile)) {
                return 0;
            }
            figure* f = figure_create(type, tile, DIR_0_TOP_RIGHT);
            return (f && f->id > 0 && f->is_alive()) ? f->id : 0;
        }

        static figure* figure_at(int32_t id) {
            if (id <= 0 || id >= MAX_FIGURES) {
                return nullptr;
            }
            figure* f = figure_get(id);
            return f->is_alive() ? f : nullptr;
        }

        static das::int2 to_int2(tile2i tile) { return das::int2(tile.x(), tile.y()); }

        static void figure_route_remove(figure& f) { f.route_remove(); }
        static void figure_move_ticks(figure& f, int32_t ticks) { f.move_ticks(ticks); }
        static void figure_advance_action(figure& f, int32_t action) { f.advance_action((short)action); }
        static void figure_set_move_type(figure& f, int32_t type) { f.allow_move_type = (e_move_type)type; }
        static bool figure_is_boat(figure& f) { return f.is_boat(); }
        static int32_t figure_max_hit_points(figure& f) { return f.dcast()->max_hit_points(); }
        static bool figure_is_soldier(const figure& f) { return f.is_soldier(); }
        static bool figure_is_enemy(const figure& f) { return f.is_enemy(); }
        static void figure_set_flag(figure& f, int32_t flag, bool value) { f.set_flag((e_figure_flag)flag, value); }
        static bool figure_in_attack(const figure& f) { return f.in_attack(); }
        static void figure_fight(figure& f) { f.figure_combat_handle_attack(); }
        static void figure_rot_corpse(figure& f) { f.figure_combat_handle_corpse(); }
        static void figure_poof(figure& f) { f.poof(); }
        static void figure_play_attack_sound(figure& f) { f.play_attack_sound(); }
        static void figure_play_die_sound(figure& f) { f.play_die_sound(); }
        static bool figure_is_scared(const figure& f) { return f.is_scared(); }
        static void figure_default_image(figure& f) { f.dcast()->figure_impl::main_image_update(); }
        static void figure_default_animation(figure& f) { f.dcast()->figure_impl::update_animation(); }
        static void figure_default_post_load(figure& f) { f.dcast()->figure_impl::on_post_load(); }
        static void figure_set_animation_frame(figure& f, int32_t frame) { f.animctx.frame = (uint16_t)frame; }

        static const xstring& animation_key(const char* text) {
            static std::array<xstring, 1024> keys;
            const char* wanted = text ? text : "";
            xstring& key = keys[(uintptr_t(wanted) >> 3) % keys.size()];
            if (!key.equal(wanted) || !key.c_str()) {
                key = wanted;
            }
            return key;
        }

        static void figure_set_animation(figure& f, const char* key) {
            f.dcast()->image_set_animation(animation_key(key));
        }

        static int32_t figure_first_image(figure& f, const char* key) {
            return f.dcast()->anim(animation_key(key)).first_img();
        }

        static void* figure_runtime_data(figure& f) { return f.runtime_data; }

        static void* building_runtime_data(building& b) { return b.runtime_data; }

        static tile2i herd_destination(const figure& f) {
            const formation* herd = formations().get(f.formation_id);
            return tile_rebuilt(herd ? herd->destination : tile2i::invalid);
        }

        static tile2i herd_home(const figure& f) {
            const formation* herd = formations().get(f.formation_id);
            return tile_rebuilt(herd ? herd->home : tile2i::invalid);
        }

        static das::int2 herd_layout_offset(int32_t index) {
            return to_int2(formation_layout_position(FORMATION_HERD, index));
        }

        static void city_add_animal() { city_figures().add_animal(); }

        static void random_reseed_from_clock() { anti_scum_reseed_from_clock(time_get_millis()); }
        static int32_t random_byte() { return ::random_byte(); }

        static das::int2 map_ring_offset(int32_t index) {
            const ring_tile* tile = map_ring_tile(index);
            return das::int2(tile->x, tile->y);
        }

        static das::int2 map_size() { return das::int2(scenario().map.width, scenario().map.height); }

        static bool load_map(const char* path) { return path && GamestateIO::load_map(path, false, true); }

        static e_destroy_reason building_destroy_reason(const building& b) { return b.destroy_reason; }
        static int32_t building_num_workers(const building& b) { return (int32_t)b.num_workers; }

        static void building_set_animation(building& b, const char* key) {
            b.dcast()->set_animation(xstring(key ? key : ""));
        }

        static void building_add_overlay(building& b, const char* name) {
            b.dcast()->add_overlay(xstring(name ? name : ""));
        }

        static void building_remove_overlay(building& b, const char* name) {
            b.dcast()->remove_overlay(xstring(name ? name : ""));
        }

        static void building_set_destroy_reason(building& b, e_destroy_reason value) { b.destroy_reason = value; }
        static void building_set_num_workers(building& b, int32_t value) { b.num_workers = (uint8_t)value; }
        static int32_t building_progress(const building& b) { return b.progress; }
        static void building_set_progress(building& b, int32_t value) { b.progress = (uint16_t)value; }
        static int32_t building_progress_max(const building& b) { return b.progress_max; }
        static tile2i building_tile(const building& b) { return tile_copy(b.tile); }
        static tile2i building_road_access(const building& b) { return tile_copy(b.road_access); }
        static int32_t building_size(const building& b) { return b.size; }
        static void building_set_flag(building& b, e_building_flag flag, bool value) { b.set_flag(flag, value); }

        static void base_on_create(building& b, int32_t orientation) { b.dcast()->base_on_create(orientation); }
        static void base_on_place(building& b, int32_t orientation, int32_t variant) {
            b.dcast()->base_on_place(orientation, variant);
        }
        static void base_on_post_load(building& b) { b.dcast()->base_on_post_load(); }
        static void base_on_place_checks(building& b) { b.dcast()->base_on_place_checks(); }
        static void base_on_destroy(building& b) { b.dcast()->base_on_destroy(); }
        static void base_on_before_collapse(building& b) { b.dcast()->base_on_before_collapse(); }
        static void base_on_before_flooded(building& b) { b.dcast()->base_on_before_flooded(); }
        static void base_spawn_figure(building& b) { b.dcast()->base_spawn_figure(); }
        static void base_update_animation(building& b) { b.dcast()->base_update_animation(); }
        static void base_update_graphic(building& b) { b.dcast()->base_update_graphic(); }
        static void base_update_day(building& b) { b.dcast()->base_update_day(); }
        static void base_update_month(building& b) { b.dcast()->base_update_month(); }
        static void base_update_year(building& b) { b.dcast()->base_update_year(); }
        static void base_highlight_waypoints(building& b) { b.dcast()->base_highlight_waypoints(); }
        static int32_t base_fire_risk(building& b, int32_t value) { return b.dcast()->base_fire_risk(value); }
        static void base_on_tick(building& b, int32_t refresh_only) { b.dcast()->base_on_tick(refresh_only != 0); }
        static void base_update_count(building& b) { b.dcast()->base_update_count(); }
        static void base_on_place_update_tiles(building& b, int32_t orientation, int32_t variant) {
            b.dcast()->base_on_place_update_tiles(orientation, variant);
        }
        static int32_t base_input_consumed(building& b, int32_t resource) {
            const auto* industry = b.dcast_industry();
            return industry ? industry->base_input_consumed((e_resource)resource) : 0;
        }

        static void base_update_production(building& b) {
            if (auto* industry = b.dcast_industry()) {
                industry->base_update_production();
            }
        }

        static void base_produce_uptick_per_day(building& b) {
            if (auto* industry = b.dcast_industry()) {
                industry->base_produce_uptick_per_day();
            }
        }

        static void building_set_slot_animation(building& b, int32_t slot, const char* key) {
            b.dcast()->set_slot_animation(slot, xstring(key ? key : ""));
        }

        static int32_t building_progress_pct(const building& b) {
            return calc_percentage<int>(b.progress, b.progress_max);
        }

        static bool building_has_inputs(building& b) {
            const auto* industry = b.dcast_industry();
            return industry && industry->has_inputs();
        }

        static e_resource building_second_input(const building& b) { return b.input.resource_second; }
        static void building_set_second_input(building& b, e_resource value) { b.input.resource_second = value; }

        static void show_construction_warning(const char* id) {
            events::emit(event_construction_warning{xstring(id ? id : "")});
        }

        static int32_t count_active_industry(e_resource r) { return city_building_stats().count_industry_active(r); }
        static int32_t yards_stored(e_resource r) { return city_resource().yards_stored(r); }
        static bool can_produce_resource(e_resource r) { return empire().can_produce_resource(r); }
        static bool can_import_resource(e_resource r) { return empire().can_import_resource(r, true); }
        static bool is_import_ordered(e_resource r) { return city_resource().trade_status[r] == TRADE_STATUS_IMPORT; }

        static void finance_request(e_finance_request_type type, int32_t deben) {
            events::emit(event_finance_request{type, deben});
        }

        static int32_t building_worker_percentage(const building& b) { return b.worker_percentage(); }
        static bool building_has_figure(const building& b, e_building_slot slot) { return b.has_figure(slot); }
        static void building_check_labor_problem(building& b) { b.dcast()->check_labor_problem(); }
        static int32_t building_figure_spawn_timer(building& b) { return b.dcast()->figure_spawn_timer(); }
        static int32_t building_figure_spawn_delay(const building& b) { return b.figure_spawn_delay; }
        static void building_set_figure_spawn_delay(building& b, int32_t value) { b.figure_spawn_delay = (short)value; }

        static void building_common_spawn_labor_seeker(building& b, int32_t min_houses) {
            b.dcast()->common_spawn_labor_seeker(min_houses);
        }

        static figure* building_create_roaming_figure(building& b, e_figure_type type, int32_t action,
          e_building_slot slot) {
            figure* f = b.dcast()->create_roaming_figure(type, (e_figure_action)action, slot);
            return f->id > 0 ? f : nullptr;
        }

        static bool building_common_spawn_figure_trigger(building& b, int32_t min_houses, e_building_slot slot) {
            return b.dcast()->common_spawn_figure_trigger(min_houses, slot);
        }

        static figure* building_create_cartpusher(building& b, e_resource resource, int32_t quantity, int32_t action,
          e_building_slot slot) {
            return b.dcast()->create_cartpusher(resource, quantity, (e_figure_action)action, slot);
        }

        static int32_t building_stored_resource(const building& b, e_resource resource) {
            return b.stored_amount(resource);
        }

        static void building_consume_resource(building& b, e_resource resource, int32_t amount) {
            b.dcast()->consume_resource(resource, (int16_t)amount);
        }

        static void building_store_resource(building& b, e_resource resource, int32_t amount) {
            b.dcast()->store_resource(resource, (int16_t)amount);
        }

        static void base_add_resource(building& b, int32_t resource, int32_t amount) {
            b.dcast()->base_add_resource((e_resource)resource, amount);
        }

        static bool building_is_main(const building& b) { return b.is_main(); }

        static int32_t temple_complex_id(e_building_type type) { return city_temple_complexes().id(type); }

        static bool temple_complex_has_altar(e_building_type type) {
            return city_temple_complexes().has_upgrade(type, etc_upgrade_altar);
        }

        static bool temple_complex_has_oracle(e_building_type type) {
            return city_temple_complexes().has_upgrade(type, etc_upgrade_oracle);
        }

        static bool resource_is_mothballed(e_resource resource) { return city_resource().is_mothballed(resource); }
        static bool palace_sends_tax_collectors() { return city_building_stats().palace_sends_tax_collectors(); }
        static int32_t difficulty_level() { return (int32_t)difficulty().get(); }

        static building* building_at(int32_t id) {
            if (id <= 0 || id >= (int32_t)MAX_BUILDINGS) {
                return nullptr;
            }
            building* b = building_get(id);
            return (b && b->is_valid()) ? b : nullptr;
        }

        static building_monument* monument_of(const building& b) {
            if (!building_monument_is_alive(b) || !b.is_monument()) {
                return nullptr;
            }
            return const_cast<building*>(b.main())->dcast_monument();
        }

        static bool building_is_farm(const building& b) { return const_cast<building&>(b).dcast_farm() != nullptr; }
        static bool building_is_house(const building& b) { return b.is_house(); }

        static bool building_is_vacant_lot(const building& b) {
            const building_house* house = const_cast<building&>(b).dcast_house();
            return house && house->is_vacant_lot();
        }

        static int32_t building_house_population(const building& b) {
            const building_house* house = const_cast<building&>(b).dcast_house();
            return house ? house->house_population() : 0;
        }

        static bool building_is_monument(const building& b) { return monument_of(b) != nullptr; }

        static int32_t building_monument_phase(const building& b) {
            const building_monument* monument = monument_of(b);
            return monument ? (int32_t)monument->runtime_data().phase : -99;
        }

        static void building_set_tile_progress(building& b, const tile2i& tile, int32_t value) {
            if (building_monument* monument = monument_of(b)) {
                monument->set_tile_progress(tile, value);
            }
        }

        static int32_t building_boost_engine_blocks(building& b, int32_t max_count) {
            building_monument* monument = monument_of(b);
            if (!monument) {
                return 0;
            }
            const int placed = pyramid_engine_boost_blocks(&monument->base, max_count);
            return placed > 0 ? placed : mastaba_engine_boost_blocks(&monument->base, max_count);
        }

        static void building_pyramid_force_show_ramps(building& b, bool enable) {
            pyramid_engine_set_force_show_ramps(b.main(), enable);
        }

        static void building_add_fire_damage(building& b, int32_t value) { b.force_damage(e_damage_fire, value); }
        static void building_add_collapse_damage(building& b, int32_t value) {
            b.force_damage(e_damage_collapse, value);
        }
        static void building_add_structure_damage(building& b, int32_t value) { b.force_damage(e_damage_enemy, value); }
        static void building_destroy_by_fire(building& b) {
            if (b.is_valid()) {
                b.main()->destroy_by_fire();
            }
        }

        static int32_t random_building_id() {
            hvector<building_id, 128> buildings;
            buildings_valid_do([&](building& b) {
                if (b.is_valid()) {
                    buildings.push_back(b.id);
                }
            });
            return buildings.empty() ? 0 : buildings[rand() % buildings.size()];
        }
    };

} // namespace

namespace das {

    struct TileAnnotation : ManagedStructureAnnotation<tile2i, false, false> {
        TileAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("Tile", ml) {}

        bool hasNonTrivialCtor() const override { return false; }
        bool isPod() const override { return true; }
        bool isRawPod() const override { return true; }
    };

    struct FigureAnnotation : ManagedStructureAnnotation<figure, false, false> {
        FigureAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("Figure", ml) {
            addField<DAS_BIND_MANAGED_FIELD(id)>("id", "id");
            addField<DAS_BIND_MANAGED_FIELD(wait_ticks)>("wait_ticks", "wait_ticks");
            addField<DAS_BIND_MANAGED_FIELD(action_state)>("action_state", "action_state");
            addField<DAS_BIND_MANAGED_FIELD(main_image_id)>("main_image_id", "main_image_id");
            addField<DAS_BIND_MANAGED_FIELD(direction)>("direction", "direction");
            addField<DAS_BIND_MANAGED_FIELD(previous_tile_direction)>("previous_tile_direction",
              "previous_tile_direction");
            addField<DAS_BIND_MANAGED_FIELD(speed_multiplier)>("speed_multiplier", "speed_multiplier");
            addField<DAS_BIND_MANAGED_FIELD(faction_id)>("faction_id", "faction_id");
            addField<DAS_BIND_MANAGED_FIELD(formation_id)>("formation_id", "formation_id");
            addField<DAS_BIND_MANAGED_FIELD(index_in_formation)>("index_in_formation", "index_in_formation");
            addField<DAS_BIND_MANAGED_FIELD(formation_at_rest)>("formation_at_rest", "formation_at_rest");
            addField<DAS_BIND_MANAGED_FIELD(attack_image_offset)>("attack_image_offset", "attack_image_offset");
            addField<DAS_BIND_MANAGED_FIELD(target_figure_id)>("target_figure_id", "target_figure_id");
            addField<DAS_BIND_MANAGED_FIELD(opponent_id)>("opponent_id", "opponent_id");
            addField<DAS_BIND_MANAGED_FIELD(use_cross_country)>("use_cross_country", "use_cross_country");
            addField<DAS_BIND_MANAGED_FIELD(roam_wander_freely)>("roam_wander_freely", "roam_wander_freely");
            addField<DAS_BIND_MANAGED_FIELD(terrain_usage)>("terrain_usage", "terrain_usage");
            addField<DAS_BIND_MANAGED_FIELD(sender_building_id)>("sender_building_id", "sender_building_id");
            addField<DAS_BIND_MANAGED_FIELD(home_building_id)>("home_building_id", "home_building_id");
            addField<DAS_BIND_MANAGED_FIELD(min_max_seen)>("min_max_seen", "min_max_seen");
            addField<DAS_BIND_MANAGED_FIELD(destination_building_id)>("destination_building_id",
              "destination_building_id");
            addField<DAS_BIND_MANAGED_FIELD(roam_length)>("roam_length", "roam_length");
            addField<DAS_BIND_MANAGED_FIELD(max_roam_length)>("max_roam_length", "max_roam_length");
            addField<DAS_BIND_MANAGED_FIELD(wait_ticks_missile)>("wait_ticks_missile", "wait_ticks_missile");
            addField<DAS_BIND_MANAGED_FIELD(movement_ticks_watchdog)>("movement_ticks_watchdog",
              "movement_ticks_watchdog");
            addField<DAS_BIND_MANAGED_FIELD(progress_on_tile)>("progress_on_tile", "progress_on_tile");
            addField<DAS_BIND_MANAGED_FIELD(height_adjusted_ticks)>("height_adjusted_ticks", "height_adjusted_ticks");
            addField<DAS_BIND_MANAGED_FIELD(in_building_wait_ticks)>("in_building_wait_ticks",
              "in_building_wait_ticks");
            addField<DAS_BIND_MANAGED_FIELD(attack_direction)>("attack_direction", "attack_direction");
            addField<DAS_BIND_MANAGED_FIELD(routing_try_reroute_counter)>("routing_try_reroute_counter",
              "routing_try_reroute_counter");
        }
    };

    struct FigureViewAnnotation : ManagedStructureAnnotation<das_figure_view, false, false> {
        FigureViewAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("FigureView", ml) {
            addField<DAS_BIND_MANAGED_FIELD(id)>("id", "id");
            addProperty<DAS_BIND_MANAGED_PROP(type)>("figure_type", "type");
            addProperty<DAS_BIND_MANAGED_PROP(category)>("category", "category");
            addProperty<DAS_BIND_MANAGED_PROP(action_state)>("action_state", "action_state");
            addProperty<DAS_BIND_MANAGED_PROP(valid)>("valid", "valid");
            addProperty<DAS_BIND_MANAGED_PROP(alive)>("alive", "alive");
            addProperty<DAS_BIND_MANAGED_PROP(dead)>("dead", "dead");
            addProperty<DAS_BIND_MANAGED_PROP(damage)>("damage", "damage");
            addProperty<DAS_BIND_MANAGED_PROP(next_on_tile)>("next_on_tile", "next_on_tile");
            addProperty<DAS_BIND_MANAGED_PROP(targeted_by_figure_id)>("targeted_by_figure_id", "targeted_by_figure_id");
        }
    };

    struct BuildingAnnotation : ManagedStructureAnnotation<building, false, false> {
        BuildingAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("Building", ml) {
            addField<DAS_BIND_MANAGED_FIELD(id)>("id", "id");
            addField<DAS_BIND_MANAGED_FIELD(produce_uptick)>("produce_uptick", "produce_uptick");
            addField<DAS_BIND_MANAGED_FIELD(play_animation)>("play_animation", "play_animation");
            addField<DAS_BIND_MANAGED_FIELD(has_road_access)>("has_road_access", "has_road_access");
            addField<DAS_BIND_MANAGED_FIELD(fire_risk)>("fire_risk", "fire_risk");
            addField<DAS_BIND_MANAGED_FIELD(collapse_risk)>("collapse_risk", "collapse_risk");
            addField<DAS_BIND_MANAGED_FIELD(structure_damage)>("structure_damage", "structure_damage");
            addField<DAS_BIND_MANAGED_FIELD(prev_part_building_id)>("prev_part_building_id", "prev_part_building_id");
            addField<DAS_BIND_MANAGED_FIELD(next_part_building_id)>("next_part_building_id", "next_part_building_id");
            addField<DAS_BIND_MANAGED_FIELD(deben_storage)>("deben_storage", "deben_storage");
            addField<DAS_BIND_MANAGED_FIELD(max_workers)>("max_workers", "max_workers");
            addField<DAS_BIND_MANAGED_FIELD(formation_id)>("formation_id", "formation_id");
            addField<DAS_BIND_MANAGED_FIELD(tax_income_or_storage)>("tax_income_or_storage", "tax_income_or_storage");
            addField<DAS_BIND_MANAGED_FIELD(curse_days_left)>("curse_days_left", "curse_days_left");
            addField<DAS_BIND_MANAGED_FIELD(distance_from_entry)>("distance_from_entry", "distance_from_entry");
            addField<DAS_BIND_MANAGED_FIELD(native_meeting_center_id)>("native_meeting_center_id",
              "native_meeting_center_id");
            addField<DAS_BIND_MANAGED_FIELD(residents_served_this_month)>("residents_served_this_month",
              "residents_served_this_month");
            addField<DAS_BIND_MANAGED_FIELD(buildings_served_this_month)>("buildings_served_this_month",
              "buildings_served_this_month");
            addField<DAS_BIND_MANAGED_FIELD(buildings_served_this_year)>("buildings_served_this_year",
              "buildings_served_this_year");
            addField<DAS_BIND_MANAGED_FIELD(total_buildings_served)>("total_buildings_served",
              "total_buildings_served");
            addField<DAS_BIND_MANAGED_FIELD(months_active)>("months_active", "months_active");
            addField<DAS_BIND_MANAGED_FIELD(has_water_access)>("has_water_access", "has_water_access");
            addField<DAS_BIND_MANAGED_FIELD(has_open_water_access)>("has_open_water_access", "has_open_water_access");
            addField<DAS_BIND_MANAGED_FIELD(road_network_id)>("road_network_id", "road_network_id");
            addField<DAS_BIND_MANAGED_FIELD(show_on_problem_overlay)>("show_on_problem_overlay",
              "show_on_problem_overlay");
            addField<DAS_BIND_MANAGED_FIELD(fire_duration)>("fire_duration", "fire_duration");
            addField<DAS_BIND_MANAGED_FIELD(map_random_7bit)>("map_random_7bit", "map_random_7bit");
            addField<DAS_BIND_MANAGED_FIELD(exceptions)>("exceptions", "exceptions");
            addField<DAS_BIND_MANAGED_FIELD(anim)>("anim", "anim");
        }
    };

} // namespace das

const std::array<das_hook_spec, DAS_FIGURE_HOOKS> das_figure_hook_specs = {{
  {"create", 0},
  {"post_load", 0},
  {"action", 0},
  {"animation", 0},
  {"image", 0},
  {"acquire_attack", 0},
  {"herd_moved", 0},
  {"herd_rest", 0},
  {"move_to", 0},
  {"herd_scare", 0},
  {"damaged", 1},
  {"config", 0, "figure_static_params"},
  {"setup_phrase", 0},
  {"update_day", 0},
  {"before_poof", 0},
  {"start_raid", 1},
  {"herd_spawn", 0, "Formation"},
  {"herd_update", 0, "Formation"},
  {"before_action", 0},
  {"roaming", 0},
  {"provide_service", 0, nullptr, das::Type::tInt},
  {"destroy", 0},
  {"kill", 0},
  {"dying_action", 0},
  {"start_animation", 0},
  {"flight", 1},
}};

const std::array<das_hook_spec, DAS_BUILDING_HOOKS> das_building_hook_specs = {{
  {"on_create", 1},
  {"on_place_checks", 0},
  {"on_before_collapse", 0},
  {"on_destroy", 0},
  {"spawn_figure", 0},
  {"update_day", 0},
  {"update_month", 0},
  {"update_year", 0},
  {"update_animation", 0},
  {"update_graphic", 0},
  {"update_production", 0},
  {"produce_uptick_per_day", 0},
  {"config", 0, "building_static_params"},
  {"on_before_flooded", 0},
  {"fire_risk", 1, nullptr, das::Type::tInt},
  {"add_resource", 2},
  {"planner_needs", 0, "building_planner_need_rule"},
  {"consume_food_weekly", 0},
  {"add_gold", 2},
  {"ghost_preview", 0, "PlannerPreview"},
  {"ghost_allow_tile", 0, "PlannerPreview"},
  {"setup_preview_graphics", 0, "PlannerPreview"},
  {"setup_building_variant", 0, "PlannerPreview"},
  {"next_building_variant", 0, "PlannerPreview"},
  {"update_relative_orientation", 0, "PlannerPreview"},
  {"update_building_variant", 0, "PlannerPreview"},
  {"can_place", 0, "PlannerPreview"},
  {"finalize_check", 0, "PlannerPreview"},
  {"highlight_waypoints", 0},
  {"can_construction_start", 0, "PlannerPreview"},
  {"construction_update", 0, "PlannerPreview"},
  {"construction_place", 0, "PlannerPreview"},
  {"ghost_blocked", 0, "PlannerPreview"},
  {"draw_tooltip", 2},
  {"on_tick", 1},
  {"on_undo", 0},
  {"update_count", 0},
  {"on_place_update_tiles", 2},
  {"update_map_orientation", 1},
  {"update_preproduction", 0},
  {"input_consumed", 1, nullptr, das::Type::tInt},
  {"complete_construction", 0},
  {"on_place", 2},
  {"on_post_load", 0},
  {"on_map_start", 1},
  {"finalize_cost", 0, "PlannerPreview"},
  {"saved_bytes", 0, nullptr, das::Type::tInt},
  {"needs_worker", 1, nullptr, das::Type::tBool},
  {"work_tick", 1, nullptr, das::Type::tBool},
  {"on_phase_changed", 2},
  {"draw_ornaments", 0},
  {"draw_visitor_paths", 0},
}};

const das_es_kind das_figure_es = {0, "figure", "Figure", "f", "type", "types", "FIGURE_", FIGURE_MAX,
  [](int type) { return e_figure_type_tokens.name((e_figure_type)type); }, das_figure_hook_specs.data(),
  DAS_FIGURE_HOOKS, nullptr};

const das_es_kind das_building_es = {1, "building", "Building", "b", "building", "buildings", "BUILDING_", BUILDING_MAX,
  [](int type) { return e_building_type_tokens.name((e_building_type)type); }, das_building_hook_specs.data(),
  DAS_BUILDING_HOOKS, "BuildingBase"};

int das_es_kind::type_by_name(const das::string& name) const {
    const size_t prefix = strlen(token_prefix);
    for (int type = 1; type < types_count; type++) {
        pcstr type_token = token(type);
        if (!type_token || strncmp(type_token, token_prefix, prefix) != 0) {
            continue;
        }
        bstring64 es_name(type_token + prefix);
        es_name.tolower();
        if (name == es_name.c_str()) {
            return type;
        }
    }
    return 0;
}

das::string das_es_kind::arg_handle(const das_hook_spec& spec, int type) const {
    if (id == das_figure_es.id && &spec == &das_figure_hook_specs[DAS_FIGURE_CONFIG]) {
        if (const auto* own = figure_static_params::config_model((e_figure_type)type).own_params) {
            return das_config_type_name(own->name);
        }
    }
    return spec.arg_handle ? spec.arg_handle : handle;
}

bool das_es_target::add_type(const das_es_kind& record, const das::AnnotationArgument& arg, pcstr annotation,
  das::string& err) {
    const int type = arg.type == das::Type::tString ? record.type_by_name(arg.sValue) : 0;
    if (!type) {
        err = das::string(annotation) + ": unknown " + record.annotation + " type '" + arg.sValue + "'";
        return false;
    }
    types.push_back(type);
    return true;
}

bool das_es_target::parse_types(const das_es_kind& record, const das::AnnotationArgumentList& args, das::string& err) {
    kind = &record;
    types.clear();
    for (const das::AnnotationArgument& arg : args) {
        if (arg.name != "type" && arg.name != "types") {
            err = das::string(record.annotation) + ": unknown argument '" + arg.name + "', expected type or types";
            return false;
        }
        if (!add_type(record, arg, record.annotation, err)) {
            return false;
        }
    }
    if (types.empty()) {
        err = das::string(record.annotation) + ": no " + record.annotation
              + " type, write type=<name> or types=(<name>, ...)";
        return false;
    }
    return true;
}

bool das_es_target::parse(const das::AnnotationArgumentList& args, das::string& err) {
    kind = nullptr;
    types.clear();
    hook = -1;
    base.clear();
    const das::AnnotationArgument* on = nullptr;
    int hooks = 0;
    for (const das::AnnotationArgument& arg : args) {
        if (arg.name == "on") {
            on = &arg;
            hooks++;
            continue;
        }
        if (arg.name == "base") {
            base = arg.sValue;
            continue;
        }
        const das_es_kind* arg_kind = nullptr;
        for (const das_es_kind* record : {&das_figure_es, &das_building_es, &das_overlay_es}) {
            if (arg.name == record->type_arg || arg.name == record->types_arg) {
                arg_kind = record;
            }
        }
        if (!arg_kind) {
            err = "es: unknown argument '" + arg.name
                  + "', expected type, types, building, buildings, overlay, overlays or on";
            return false;
        }
        if (kind && kind != arg_kind) {
            err = das::string("es: ") + kind->annotation + " and " + arg_kind->annotation + " types in one binding";
            return false;
        }
        kind = arg_kind;
        if (!add_type(*kind, arg, "es", err)) {
            return false;
        }
    }
    if (!kind) {
        err = "es: no type, write type=<figure>, building=<building> or overlay=<overlay>";
        return false;
    }
    if (hooks != 1) {
        err = "es: write exactly one on=<hook>";
        return false;
    }
    for (int i = 0; i < kind->hooks_count; i++) {
        if (on->type == das::Type::tString && on->sValue == kind->hooks[i].name) {
            hook = i;
        }
    }
    if (hook < 0) {
        err = das::string("es: unknown ") + kind->annotation + " hook '" + on->sValue + "'";
        return false;
    }
    return true;
}

namespace das {

    static bool is_hook_result(const TypeDecl* result, const das_hook_spec& spec) {
        if (spec.result == Type::tVoid) {
            return !result || result->isVoid();
        }
        return result && result->baseType == spec.result && !result->ref;
    }

    struct EsBindings : ModuleGroupUserData {
        EsBindings() : ModuleGroupUserData("akhenaten_es") {}
        das_map<int, string> functions;

        static EsBindings& of(ModuleGroup& group) {
            auto* bindings = static_cast<EsBindings*>(group.getUserData("akhenaten_es"));
            if (!bindings) {
                bindings = new EsBindings();
                group.setUserData(bindings);
            }
            return *bindings;
        }
    };

    struct EsFunctionAnnotation : FunctionAnnotation {
        EsFunctionAnnotation() : FunctionAnnotation("es") {}

        bool apply(const FunctionPtr& func, ModuleGroup&, AnnotationArgumentList& args, string& err) override {
            das_es_target target;
            if (!target.parse(args, err)) {
                return false;
            }
            func->exports = true;
            return true;
        }

        bool finalize(const FunctionPtr& func, ModuleGroup& group, AnnotationArgumentList& args,
          const AnnotationArgumentList&, string& err) override {
            das_es_target target;
            if (!target.parse(args, err)) {
                return false;
            }
            const das_es_kind& record = *target.kind;
            const das_hook_spec& spec = record.hooks[target.hook];
            for (int type : target.types) {
                const string handle = record.arg_handle(spec, type);
                if (!is_hook_signature(*func, handle, spec)) {
                    const string arg = string(spec.arg_handle ? "p" : record.record_field) + " : " + handle;
                    err = string("es: ") + func->name + " must be (var " + arg + (spec.int_args ? "; " : "")
                          + spec.int_args_text() + ") : " + spec.result_text() + " for " + record.token(type)
                          + " on=" + spec.name;
                    return false;
                }
            }
            const string name = (func->module ? func->module->name + "::" : string()) + func->name;
            EsBindings& bindings = EsBindings::of(group);
            for (int type : target.types) {
                const int key = (record.id * 4096 + type) * 64 + target.hook;
                auto it = bindings.functions.emplace(key, name).first;
                if (it->second != name) {
                    err
                      = string("es: ") + record.token(type) + " on=" + spec.name + " is already bound to " + it->second;
                    return false;
                }
            }
            return true;
        }

        bool apply(ExprBlock*, ModuleGroup&, AnnotationArgumentList&, string& err) override {
            err = "es is not supported for blocks";
            return false;
        }

        bool finalize(ExprBlock*, ModuleGroup&, AnnotationArgumentList&, const AnnotationArgumentList&,
          string&) override {
            return true;
        }

        static bool is_hook_signature(const Function& func, const string& handle, const das_hook_spec& spec) {
            const int int_args = spec.int_args;
            if (func.arguments.size() != size_t(1 + int_args) || !is_hook_result(func.result, spec)) {
                return false;
            }
            const TypeDeclPtr& rec = func.arguments[0]->type;
            if (!rec || rec->baseType != Type::tHandle || rec->constant || !rec->annotation
                || rec->annotation->name != handle) {
                return false;
            }
            for (int i = 1; i <= int_args; i++) {
                const TypeDeclPtr& value = func.arguments[i]->type;
                if (!value || value->baseType != Type::tInt || value->ref) {
                    return false;
                }
            }
            return true;
        }
    };

    struct RecordStructureAnnotation : StructureAnnotation {
        RecordStructureAnnotation(const das_es_kind& record_kind, const AnnotationPtr& es_annotation)
          : StructureAnnotation(record_kind.annotation), kind(record_kind), es(es_annotation) {}

        const das_es_kind& kind;
        AnnotationPtr es;

        using Field = Structure::FieldDeclaration;

        bool touch(const StructurePtr& st, ModuleGroup&, AnnotationArgumentList& args, string& err) override {
            das_es_target target;
            if (!target.parse_types(kind, args, err)) {
                return false;
            }
            const string prefix = string(kind.annotation) + ": ";
            const Field* record_field = st->findField(kind.record_field);
            if (!record_field || !is_record_pointer(record_field->type)) {
                err = prefix + st->name + " must have the field " + kind.record_field + " : " + kind.handle + "?";
                return false;
            }
            if (kind.root_struct && root_struct_name(*st) != kind.root_struct) {
                err = prefix + st->name + " must derive from " + kind.root_struct;
                return false;
            }
            for (const Field& field : st->fields) {
                if (const char* hook = field.classMethod ? near_hook(field.name) : nullptr) {
                    err = prefix + st->name + "." + field.name + " is not a " + kind.annotation + " hook, did you mean "
                          + hook + "?";
                    return false;
                }
            }
            for (int i = 0; i < kind.hooks_count; i++) {
                const das_hook_spec& spec = kind.hooks[i];
                const Field* method = st->findField(spec.name);
                const string handle = kind.arg_handle(spec, target.types.front());
                if (method && !is_hook_method(*st, *method, spec, handle)) {
                    err = prefix + st->name + "." + spec.name + " must be a method " + hook_signature(spec, handle)
                          + " for the hook " + spec.name;
                    return false;
                }
            }
            const bool has_pattern = add_pattern(st);
            for (int i = 0; i < kind.hooks_count; i++) {
                const das_hook_spec& spec = kind.hooks[i];
                const Field* method = st->findField(spec.name);
                const string handle = kind.arg_handle(spec, target.types.front());
                if (method && !is_root_default(*method)
                    && !add_hook(st, *record_field, *method, spec, handle, has_pattern, args, err)) {
                    return false;
                }
            }
            return true;
        }

        bool look(const StructurePtr&, ModuleGroup&, AnnotationArgumentList&, string&) override { return true; }

        static int edit_distance(const string& a, const string& b) {
            vector<int> row(b.size() + 1);
            for (size_t j = 0; j <= b.size(); j++) {
                row[j] = int(j);
            }
            for (size_t i = 1; i <= a.size(); i++) {
                int diagonal = row[0];
                row[0] = int(i);
                for (size_t j = 1; j <= b.size(); j++) {
                    const int above = row[j];
                    row[j] = std::min({row[j] + 1, row[j - 1] + 1, diagonal + (a[i - 1] != b[j - 1] ? 1 : 0)});
                    diagonal = above;
                }
            }
            return row[b.size()];
        }

        const char* near_hook(const string& name) const {
            for (int i = 0; i < kind.hooks_count; i++) {
                if (name == kind.hooks[i].name) {
                    return nullptr;
                }
            }
            for (int i = 0; i < kind.hooks_count; i++) {
                if (edit_distance(name, kind.hooks[i].name) <= 2) {
                    return kind.hooks[i].name;
                }
            }
            return nullptr;
        }

        static string root_struct_name(const Structure& st) {
            const Structure* root = &st;
            while (root->parent) {
                root = root->parent;
            }
            return root->name;
        }

        static string base_struct_names(const Structure& st) {
            string names = ",";
            for (const Structure* base_struct = st.parent; base_struct; base_struct = base_struct->parent) {
                names += base_struct->name + ",";
            }
            return names;
        }

        static string method_owner(const Field& field) {
            Expression* init = field.init;
            if (init && init->rtti_isCast()) {
                init = static_cast<ExprCast*>(init)->subexpr;
            }
            if (!init || !init->rtti_isAddr()) {
                return string();
            }
            const ExprAddr* addr = static_cast<const ExprAddr*>(init);
            string name = addr->func ? addr->func->name : addr->target;
            if (const auto at = name.rfind("::"); at != string::npos) {
                name = name.substr(at + 2);
            }
            const auto tick = name.find('`');
            return tick == string::npos ? string() : name.substr(0, tick);
        }

        bool is_root_default(const Field& method) const {
            return kind.root_struct && method_owner(method) == kind.root_struct;
        }

        static string hook_signature(const das_hook_spec& spec, const string& handle) {
            if (spec.arg_handle) {
                return string("(var p : ") + handle + ") : void";
            }
            return "(" + spec.int_args_text() + ") : " + spec.result_text();
        }

        static bool names_handle(const TypeDecl* type, const string& handle) {
            if (!type || type->constant) {
                return false;
            }
            if (type->baseType == Type::tHandle) {
                return type->annotation && type->annotation->name == handle;
            }
            return type->baseType == Type::alias && type->alias == handle;
        }

        bool is_record_pointer(const TypeDeclPtr& type) const {
            return type && type->baseType == Type::tPointer && type->firstType
                   && type->firstType->baseType == Type::tHandle && type->firstType->annotation
                   && type->firstType->annotation->name == kind.handle;
        }

        static bool is_data_pointer(const Field& field) {
            return !field.classMethod && field.type && field.type->baseType == Type::tPointer && field.type->firstType
                   && field.type->firstType->baseType == Type::tStructure;
        }

        static const Function* method_function(const Structure& st, const Field& field) {
            Expression* init = field.init;
            if (init && init->rtti_isCast()) {
                init = static_cast<ExprCast*>(init)->subexpr;
            }
            if (!init || !init->rtti_isAddr()) {
                return nullptr;
            }
            const ExprAddr* addr = static_cast<const ExprAddr*>(init);
            if (addr->func) {
                return addr->func;
            }
            string name = addr->target;
            if (name.compare(0, 3, "_::") == 0) {
                name = name.substr(3);
            }
            if (!st.module) {
                return nullptr;
            }
            auto* overloads = st.module->functionsByName.find(hash64z(name.c_str()));
            return overloads && overloads->second.size() == 1 ? overloads->second.front() : nullptr;
        }

        static bool is_hook_method(const Structure& st, const Field& field, const das_hook_spec& spec,
          const string& handle) {
            const int int_args = spec.int_args;
            if (!field.classMethod) {
                return false;
            }
            vector<TypeDecl*> types;
            TypeDecl* result = nullptr;
            if (field.type && field.type->baseType == Type::tFunction) {
                result = field.type->firstType;
                for (const TypeDeclPtr& arg : field.type->argTypes) {
                    types.push_back(arg);
                }
            } else if (const Function* fn = method_function(st, field)) {
                result = fn->result;
                for (const VariablePtr& arg : fn->arguments) {
                    types.push_back(arg->type);
                }
            } else {
                return false;
            }
            if (result && !result->isAuto() && !is_hook_result(result, spec)) {
                return false;
            }
            if (spec.arg_handle) {
                return types.size() == 2 && names_handle(types[1], handle);
            }
            if (types.size() != size_t(1 + int_args)) {
                return false;
            }
            for (int i = 1; i <= int_args; i++) {
                if (!types[i] || types[i]->baseType != Type::tInt || types[i]->ref) {
                    return false;
                }
            }
            return true;
        }

        static string pattern_name(const Structure& st) { return st.name + "`pattern"; }

        static ExprMakeStruct* make_record(const StructurePtr& st, MakeStruct* fields, const LineInfo& at) {
            auto* make = new ExprMakeStruct(at);
            make->makeType = new TypeDecl(st, at);
            make->useInitializer = true;
            make->structs.push_back(fields);
            return make;
        }

        static bool add_pattern(const StructurePtr& st) {
            for (const Field& field : st->fields) {
                const Type type = field.type ? field.type->baseType : Type::none;
                if (type == Type::tArray || type == Type::tTable || type == Type::tBlock || type == Type::tLambda) {
                    return false;
                }
            }
            auto* pattern = new Variable();
            pattern->name = pattern_name(*st);
            pattern->at = st->at;
            pattern->type = new TypeDecl(st, st->at);
            pattern->type->constant = true;
            pattern->init = make_record(st, new MakeStruct(), st->at);
            pattern->init_via_move = true;
            pattern->generated = true;
            pattern->private_variable = true;
            st->module->addVariable(pattern, true);
            return true;
        }

        bool add_hook(const StructurePtr& st, const Field& record_field, const Field& method, const das_hook_spec& spec,
          const string& handle, bool has_pattern, const AnnotationArgumentList& args, string& err) const {
            const LineInfo at = method.inherited ? st->at : method.at;
            FunctionPtr fn = new Function();
            fn->name = st->name + "`" + kind.annotation + "`" + spec.name;
            fn->at = fn->atDecl = at;
            fn->result = new TypeDecl(spec.result, at);
            fn->exports = true;

            auto* rec = new Variable();
            rec->name = spec.arg_handle ? "p" : "rec";
            rec->at = at;
            if (spec.arg_handle) {
                rec->type = new TypeDecl(Type::alias, at);
                rec->type->alias = handle;
            } else {
                rec->type = new TypeDecl(*record_field.type->firstType);
                rec->type->constant = false;
                rec->type->at = at;
            }
            fn->arguments.push_back(rec);
            for (int i = 0; i < spec.int_args; i++) {
                auto* value = new Variable();
                value->name = das_hook_spec::int_arg_name(i);
                value->at = at;
                value->type = new TypeDecl(Type::tInt, at);
                fn->arguments.push_back(value);
            }

            auto* fields = new MakeStruct();
            if (!spec.arg_handle) {
                auto* record_ptr = new ExprRef2Ptr(at, new ExprVar(at, "rec"));
                record_ptr->alwaysSafe = true;
                record_ptr->userSaidItsSafe = true;
                fields->push_back(new MakeFieldDecl(at, record_field.name, record_ptr, false, false));
            }
            for (const Field& field : st->fields) {
                if (spec.arg_handle || &field == &record_field || !is_data_pointer(field)) {
                    continue;
                }
                auto* data = new ExprCall(at, "data");
                data->arguments.push_back(new ExprVar(at, "rec"));
                auto* data_type = new TypeDecl(*field.type->firstType);
                data_type->at = at;
                data->arguments.push_back(new ExprTypeDecl(at, data_type));
                fields->push_back(new MakeFieldDecl(at, field.name, data, false, false));
            }
            auto* self = new Variable();
            self->name = "self";
            self->at = at;
            self->type = new TypeDecl(st, at);
            if (has_pattern) {
                auto* copy = new ExprCast(at, new ExprVar(at, pattern_name(*st)), new TypeDecl(st, at));
                copy->reinterpret = true;
                copy->alwaysSafe = true;
                copy->userSaidItsSafe = true;
                self->init = copy;
            } else {
                self->init = make_record(st, fields, at);
                self->init_via_move = true;
            }
            auto* let = new ExprLet();
            let->at = let->atInit = let->visibility = at;
            let->variables.push_back(self);

            ExprInvoke* call = makeInvokeMethod(at, new ExprVar(at, "self"), spec.name);
            if (spec.arg_handle) {
                call->arguments.push_back(new ExprVar(at, "p"));
            }
            for (int i = 0; i < spec.int_args; i++) {
                call->arguments.push_back(new ExprVar(at, das_hook_spec::int_arg_name(i)));
            }

            auto* block = new ExprBlock();
            block->at = at;
            block->list.push_back(let);
            if (has_pattern) {
                for (const MakeFieldDeclPtr& field : *fields) {
                    block->list.push_back(
                      new ExprCopy(at, new ExprField(at, new ExprVar(at, "self"), field->name), field->value));
                }
            }
            if (spec.result == Type::tVoid) {
                block->list.push_back(call);
            } else {
                block->list.push_back(new ExprReturn(at, call));
            }
            fn->body = block;

            auto* bind = new AnnotationDeclaration();
            bind->annotation = es;
            for (const AnnotationArgument& arg : args) {
                AnnotationArgument es_arg = arg;
                es_arg.name = arg.name == "types" ? kind.types_arg : kind.type_arg;
                bind->arguments.push_back(es_arg);
            }
            bind->arguments.push_back(AnnotationArgument("on", string(spec.name), at));
            bind->arguments.push_back(AnnotationArgument("base", base_struct_names(*st), at));
            bind->at = at;
            fn->annotations.push_back(bind);

            if (!st->module->addFunction(fn, true)) {
                err = string(kind.annotation) + ": " + fn->name + " is already defined";
                return false;
            }
            return true;
        }
    };

} // namespace das

class Module_Akhenaten : public das::Module {
public:
    template <typename FuncT, FuncT fn>
    auto bind_base(das::ModuleLibrary& lib, const char* name) {
        return das::addExtern<FuncT, fn>(*this, lib, name, das::SideEffects::modifyArgumentAndExternal, name);
    }

    template <typename FuncT, FuncT fn>
    auto bind_tile_value(das::ModuleLibrary& lib, const char* name, das::SideEffects side_effects,
      const char* cpp_name) {
        return das::addExtern<FuncT, fn, das::SimNode_ExtFuncCallAndCopyOrMove>(*this, lib, name, side_effects,
          cpp_name);
    }

    void bind_tile(das::ModuleLibrary& lib) {
        using namespace das;
        using B = das_city_bindings;
        bind_tile_value<DAS_BIND_FUN(B::tile_make)>(lib, "Tile", SideEffects::none, "B::tile_make")->args({"x", "y"});
        bind_tile_value<DAS_BIND_FUN(B::tile_invalid)>(lib, "Tile", SideEffects::none, "B::tile_invalid");
        addExtern<DAS_BIND_FUN(B::tile_x)>(*this, lib, ".`x", SideEffects::none, "B::tile_x")->args({"tile"});
        addExtern<DAS_BIND_FUN(B::tile_y)>(*this, lib, ".`y", SideEffects::none, "B::tile_y")->args({"tile"});
        addExtern<DAS_BIND_FUN(B::tile_valid)>(*this, lib, ".`valid", SideEffects::none, "B::tile_valid")
          ->args({"tile"});
        addExtern<DAS_BIND_FUN(B::tile_equal)>(*this, lib, "==", SideEffects::none, "B::tile_equal")->args({"a", "b"});
        addExtern<DAS_BIND_FUN(B::tile_not_equal)>(*this, lib, "!=", SideEffects::none, "B::tile_not_equal")
          ->args({"a", "b"});
        bind_tile_value<DAS_BIND_FUN(B::tile_add)>(lib, "+", SideEffects::none, "B::tile_add")
          ->args({"tile", "offset"});
        addExtern<DAS_BIND_FUN(B::tile_sub)>(*this, lib, "-", SideEffects::none, "B::tile_sub")->args({"a", "b"});
        addExtern<DAS_BIND_FUN(B::tile_inside)>(*this, lib, "inside", SideEffects::accessExternal, "B::tile_inside")
          ->args({"tile"});
        addExtern<DAS_BIND_FUN(B::tile_terrain)>(*this, lib, "terrain", SideEffects::accessExternal, "B::tile_terrain")
          ->args({"tile"});
        addExtern<DAS_BIND_FUN(B::tile_figure_id)>(*this, lib, "figure_id", SideEffects::accessExternal,
          "B::tile_figure_id")
          ->args({"tile"});
        addExtern<DAS_BIND_FUN(B::tile_clay)>(*this, lib, "clay", SideEffects::accessExternal, "B::tile_clay")
          ->args({"tile"});
        addExtern<DAS_BIND_FUN(B::tile_deplete_clay)>(*this, lib, "deplete_clay", SideEffects::modifyExternal,
          "B::tile_deplete_clay")
          ->args({"tile", "amount"});
        addExtern<DAS_BIND_FUN(B::tile_deposit)>(*this, lib, "deposit", SideEffects::accessExternal, "B::tile_deposit")
          ->args({"tile", "resource"});
        addExtern<DAS_BIND_FUN(B::tile_deplete)>(*this, lib, "deplete", SideEffects::modifyExternal, "B::tile_deplete")
          ->args({"tile", "resource", "amount"});
        addExtern<DAS_BIND_FUN(B::tile_terrain_in_area)>(*this, lib, "terrain_in_area", SideEffects::accessExternal,
          "B::tile_terrain_in_area")
          ->args({"tile", "size", "terrain"});
        addExtern<DAS_BIND_FUN(B::tile_terrain_in_radius)>(*this, lib, "terrain_in_radius", SideEffects::accessExternal,
          "B::tile_terrain_in_radius")
          ->args({"tile", "size", "radius", "terrain"});
        addExtern<DAS_BIND_FUN(B::tile_monument_progress)>(*this, lib, "monument_progress", SideEffects::accessExternal,
          "B::tile_monument_progress")
          ->args({"tile"});
        bind_tile_value<DAS_BIND_FUN(B::tile_neighbour)>(lib, "neighbour", SideEffects::accessExternal,
          "B::tile_neighbour")
          ->args({"tile", "direction"});
        bind_tile_value<DAS_BIND_FUN(B::figure_tile)>(lib, ".`tile", SideEffects::accessExternal, "B::figure_tile")
          ->args({"f"});
        bind_tile_value<DAS_BIND_FUN(B::figure_view_tile)>(lib, ".`tile", SideEffects::accessExternal,
          "B::figure_view_tile")
          ->args({"view"});
        bind_tile_value<DAS_BIND_FUN(B::figure_destination)>(lib, ".`destination", SideEffects::accessExternal,
          "B::figure_destination")
          ->args({"f"});
        bind_tile_value<DAS_BIND_FUN(B::herd_destination)>(lib, ".`herd_destination", SideEffects::accessExternal,
          "B::herd_destination")
          ->args({"f"});
        bind_tile_value<DAS_BIND_FUN(B::herd_home)>(lib, ".`herd_home", SideEffects::accessExternal, "B::herd_home")
          ->args({"f"});
    }

    void bind_building_overrides(das::ModuleLibrary& lib) {
        using namespace das;
        using B = das_city_bindings;
        addExtern<DAS_BIND_FUN(B::building_set_destroy_reason)>(*this, lib, ".`destroy_reason`clone",
          SideEffects::modifyArgument, "B::building_set_destroy_reason")
          ->args({"b", "value"});
        addExtern<DAS_BIND_FUN(B::building_set_num_workers)>(*this, lib, ".`num_workers`clone",
          SideEffects::modifyArgument, "B::building_set_num_workers")
          ->args({"b", "value"});
        addExtern<DAS_BIND_FUN(B::building_progress)>(*this, lib, ".`progress", SideEffects::accessExternal,
          "B::building_progress")
          ->args({"b"});
        addExtern<DAS_BIND_FUN(B::building_progress_max)>(*this, lib, ".`progress_max", SideEffects::accessExternal,
          "B::building_progress_max")
          ->args({"b"});
        addExtern<DAS_BIND_FUN(B::building_set_progress)>(*this, lib, ".`progress`clone", SideEffects::modifyArgument,
          "B::building_set_progress")
          ->args({"b", "value"});
        bind_tile_value<DAS_BIND_FUN(B::building_tile)>(lib, ".`tile", SideEffects::accessExternal, "B::building_tile")
          ->args({"b"});
        bind_tile_value<DAS_BIND_FUN(B::building_road_access)>(lib, ".`road_access", SideEffects::accessExternal,
          "B::building_road_access")
          ->args({"b"});
        addExtern<DAS_BIND_FUN(B::building_size)>(*this, lib, ".`size", SideEffects::accessExternal, "B::building_size")
          ->args({"b"});
        addExtern<DAS_BIND_FUN(B::building_set_flag)>(*this, lib, "set_flag", SideEffects::modifyArgument,
          "B::building_set_flag")
          ->args({"b", "flag", "value"});
        bind_base<DAS_BIND_FUN(B::base_on_create)>(lib, "base_on_create")->args({"b", "orientation"});
        bind_base<DAS_BIND_FUN(B::base_on_place)>(lib, "base_on_place")->args({"b", "orientation", "variant"});
        bind_base<DAS_BIND_FUN(B::base_on_post_load)>(lib, "base_on_post_load")->args({"b"});
        bind_base<DAS_BIND_FUN(B::base_on_place_checks)>(lib, "base_on_place_checks")->args({"b"});
        bind_base<DAS_BIND_FUN(B::base_on_destroy)>(lib, "base_on_destroy")->args({"b"});
        bind_base<DAS_BIND_FUN(B::base_on_before_collapse)>(lib, "base_on_before_collapse")->args({"b"});
        bind_base<DAS_BIND_FUN(B::base_on_before_flooded)>(lib, "base_on_before_flooded")->args({"b"});
        bind_base<DAS_BIND_FUN(B::base_spawn_figure)>(lib, "base_spawn_figure")->args({"b"});
        bind_base<DAS_BIND_FUN(B::base_update_animation)>(lib, "base_update_animation")->args({"b"});
        bind_base<DAS_BIND_FUN(B::base_update_graphic)>(lib, "base_update_graphic")->args({"b"});
        bind_base<DAS_BIND_FUN(B::base_update_day)>(lib, "base_update_day")->args({"b"});
        bind_base<DAS_BIND_FUN(B::base_update_month)>(lib, "base_update_month")->args({"b"});
        bind_base<DAS_BIND_FUN(B::base_update_year)>(lib, "base_update_year")->args({"b"});
        bind_base<DAS_BIND_FUN(B::base_highlight_waypoints)>(lib, "base_highlight_waypoints")->args({"b"});
        bind_base<DAS_BIND_FUN(B::base_fire_risk)>(lib, "base_fire_risk")->args({"b", "value"});
        bind_base<DAS_BIND_FUN(B::base_on_tick)>(lib, "base_on_tick")->args({"b", "refresh_only"});
        bind_base<DAS_BIND_FUN(B::base_update_count)>(lib, "base_update_count")->args({"b"});
        bind_base<DAS_BIND_FUN(B::base_on_place_update_tiles)>(lib, "base_on_place_update_tiles")
          ->args({"b", "orientation", "variant"});
        bind_base<DAS_BIND_FUN(B::base_input_consumed)>(lib, "base_input_consumed")->args({"b", "resource"});
        bind_base<DAS_BIND_FUN(B::base_update_production)>(lib, "base_update_production")->args({"b"});
        bind_base<DAS_BIND_FUN(B::base_produce_uptick_per_day)>(lib, "base_produce_uptick_per_day")->args({"b"});
        bind_base<DAS_BIND_FUN(B::building_set_slot_animation)>(lib, "set_slot_animation")->args({"b", "slot", "key"});
        addExtern<DAS_BIND_FUN(B::finance_request)>(*this, lib, "finance_request", SideEffects::modifyExternal,
          "B::finance_request")
          ->args({"type", "deben"});
    }

    void bind_industry(das::ModuleLibrary& lib) {
        using namespace das;
        using B = das_city_bindings;
        const auto read = SideEffects::accessExternal;
        addExtern<DAS_BIND_FUN(B::building_progress_pct)>(*this, lib, ".`progress_pct", read,
          "B::building_progress_pct")
          ->args({"b"});
        addExtern<DAS_BIND_FUN(B::building_has_inputs)>(*this, lib, "has_inputs", read, "B::building_has_inputs")
          ->args({"b"});
        addExtern<DAS_BIND_FUN(B::building_second_input)>(*this, lib, ".`second_input", read,
          "B::building_second_input")
          ->args({"b"});
        addExtern<DAS_BIND_FUN(B::building_set_second_input)>(*this, lib, ".`second_input`clone",
          SideEffects::modifyArgument, "B::building_set_second_input")
          ->args({"b", "value"});
        addExtern<DAS_BIND_FUN(B::show_construction_warning)>(*this, lib, "show_construction_warning",
          SideEffects::modifyExternal, "B::show_construction_warning")
          ->args({"id"});
        addExtern<DAS_BIND_FUN(B::count_active_industry)>(*this, lib, "count_active_industry", read,
          "B::count_active_industry")
          ->args({"resource"});
        addExtern<DAS_BIND_FUN(B::yards_stored)>(*this, lib, "yards_stored", read, "B::yards_stored")
          ->args({"resource"});
        addExtern<DAS_BIND_FUN(B::can_produce_resource)>(*this, lib, "can_produce_resource", read,
          "B::can_produce_resource")
          ->args({"resource"});
        addExtern<DAS_BIND_FUN(B::can_import_resource)>(*this, lib, "can_import_resource", read,
          "B::can_import_resource")
          ->args({"resource"});
        addExtern<DAS_BIND_FUN(B::is_import_ordered)>(*this, lib, "is_import_ordered", read, "B::is_import_ordered")
          ->args({"resource"});
    }

    void bind_building_queries(das::ModuleLibrary& lib) {
        using namespace das;
        using B = das_city_bindings;
        addExtern<DAS_BIND_FUN(B::building_at)>(*this, lib, "building_at", SideEffects::accessExternal,
          "B::building_at")
          ->args({"id"});
        addExtern<DAS_BIND_FUN(B::random_building_id)>(*this, lib, "random_building_id", SideEffects::modifyExternal,
          "B::random_building_id");
        addExtern<DAS_BIND_FUN(B::building_is_farm)>(*this, lib, ".`is_farm", SideEffects::accessExternal,
          "B::building_is_farm")
          ->args({"b"});
        addExtern<DAS_BIND_FUN(B::building_is_house)>(*this, lib, ".`is_house", SideEffects::accessExternal,
          "B::building_is_house")
          ->args({"b"});
        addExtern<DAS_BIND_FUN(B::building_is_vacant_lot)>(*this, lib, ".`is_vacant_lot", SideEffects::accessExternal,
          "B::building_is_vacant_lot")
          ->args({"b"});
        addExtern<DAS_BIND_FUN(B::building_house_population)>(*this, lib, ".`house_population",
          SideEffects::accessExternal, "B::building_house_population")
          ->args({"b"});
        addExtern<DAS_BIND_FUN(B::building_is_monument)>(*this, lib, ".`is_monument", SideEffects::accessExternal,
          "B::building_is_monument")
          ->args({"b"});
        addExtern<DAS_BIND_FUN(B::building_monument_phase)>(*this, lib, ".`monument_phase", SideEffects::accessExternal,
          "B::building_monument_phase")
          ->args({"b"});
        addExtern<DAS_BIND_FUN(B::building_set_tile_progress)>(*this, lib, "set_tile_progress",
          SideEffects::modifyArgumentAndExternal, "B::building_set_tile_progress")
          ->args({"b", "tile", "value"});
        addExtern<DAS_BIND_FUN(B::building_boost_engine_blocks)>(*this, lib, "boost_engine_blocks",
          SideEffects::modifyArgumentAndExternal, "B::building_boost_engine_blocks")
          ->args({"b", "max_count"});
        addExtern<DAS_BIND_FUN(B::building_pyramid_force_show_ramps)>(*this, lib, "pyramid_force_show_ramps",
          SideEffects::modifyArgumentAndExternal, "B::building_pyramid_force_show_ramps")
          ->args({"b", "enable"});
        addExtern<DAS_BIND_FUN(B::building_add_fire_damage)>(*this, lib, "add_fire_damage", SideEffects::modifyArgument,
          "B::building_add_fire_damage")
          ->args({"b", "value"});
        addExtern<DAS_BIND_FUN(B::building_add_collapse_damage)>(*this, lib, "add_collapse_damage",
          SideEffects::modifyArgument, "B::building_add_collapse_damage")
          ->args({"b", "value"});
        addExtern<DAS_BIND_FUN(B::building_add_structure_damage)>(*this, lib, "add_structure_damage",
          SideEffects::modifyArgument, "B::building_add_structure_damage")
          ->args({"b", "value"});
        addExtern<DAS_BIND_FUN(B::building_destroy_by_fire)>(*this, lib, "destroy_by_fire",
          SideEffects::modifyArgumentAndExternal, "B::building_destroy_by_fire")
          ->args({"b"});
    }

    void bind_building_services(das::ModuleLibrary& lib) {
        using namespace das;
        using B = das_city_bindings;
        addExtern<DAS_BIND_FUN(B::building_common_spawn_figure_trigger)>(*this, lib, "common_spawn_figure_trigger",
          SideEffects::modifyArgumentAndExternal, "B::building_common_spawn_figure_trigger")
          ->args({"b", "min_houses", "slot"});
        addExtern<DAS_BIND_FUN(B::building_create_cartpusher)>(*this, lib, "create_cartpusher",
          SideEffects::modifyArgumentAndExternal, "B::building_create_cartpusher")
          ->args({"b", "resource", "quantity", "action", "slot"});
        addExtern<DAS_BIND_FUN(B::building_stored_resource)>(*this, lib, "stored_resource", SideEffects::accessExternal,
          "B::building_stored_resource")
          ->args({"b", "resource"});
        addExtern<DAS_BIND_FUN(B::building_consume_resource)>(*this, lib, "consume_resource",
          SideEffects::modifyArgumentAndExternal, "B::building_consume_resource")
          ->args({"b", "resource", "amount"});
        addExtern<DAS_BIND_FUN(B::building_store_resource)>(*this, lib, "store_resource",
          SideEffects::modifyArgumentAndExternal, "B::building_store_resource")
          ->args({"b", "resource", "amount"});
        bind_base<DAS_BIND_FUN(B::base_add_resource)>(lib, "base_add_resource")->args({"b", "resource", "amount"});
        addExtern<DAS_BIND_FUN(B::building_is_main)>(*this, lib, ".`is_main", SideEffects::accessExternal,
          "B::building_is_main")
          ->args({"b"});
        addExtern<DAS_BIND_FUN(B::temple_complex_has_altar)>(*this, lib, "temple_complex_has_altar",
          SideEffects::accessExternal, "B::temple_complex_has_altar")
          ->args({"type"});
        addExtern<DAS_BIND_FUN(B::temple_complex_has_oracle)>(*this, lib, "temple_complex_has_oracle",
          SideEffects::accessExternal, "B::temple_complex_has_oracle")
          ->args({"type"});
        addExtern<DAS_BIND_FUN(B::resource_is_mothballed)>(*this, lib, "resource_is_mothballed",
          SideEffects::accessExternal, "B::resource_is_mothballed")
          ->args({"resource"});
        addExtern<DAS_BIND_FUN(B::palace_sends_tax_collectors)>(*this, lib, "palace_sends_tax_collectors",
          SideEffects::accessExternal, "B::palace_sends_tax_collectors");
        addExtern<DAS_BIND_FUN(B::difficulty_level)>(*this, lib, "difficulty_level", SideEffects::accessExternal,
          "B::difficulty_level");
    }

    Module_Akhenaten() : Module("akhenaten") {
        using namespace das;
        ModuleLibrary lib(this);
        lib.addBuiltInModule();
        das_bind_enums(*this);
        das_bind_values(*this, lib);

        addAnnotation(new TileAnnotation(lib));
        addAnnotation(new FigureAnnotation(lib));
        addAnnotation(new FigureViewAnnotation(lib));
        addAnnotation(new BuildingAnnotation(lib));
        AnnotationPtr es = new EsFunctionAnnotation();
        addAnnotation(es);
        addAnnotation(new RecordStructureAnnotation(das_figure_es, es));
        addAnnotation(new RecordStructureAnnotation(das_building_es, es));
        addAnnotation(new RecordStructureAnnotation(das_overlay_es, es));

        addConstant(*this, "FIGURE_DATA_SIZE", (int32_t)sizeof(figure::runtime_data));
        addConstant(*this, "BUILDING_DATA_SIZE", (int32_t)sizeof(building::runtime_data));
        addConstant(*this, "FIGURE_CATEGORY_INACTIVE", (int32_t)figure_category_inactive);
        addConstant(*this, "FIGURE_FLAG_ENEMY", (int32_t)e_figure_flag_enemy);
        addConstant(*this, "FIGURE_FLAG_FRIENDLY", (int32_t)e_figure_flag_friendly);
        addConstant(*this, "FIGURE_FLAG_IN_ATTACK", (int32_t)e_figure_flag_inattack);
        addConstant(*this, "FIGURE_FLAG_INVISIBLE", (int32_t)e_figure_flag_invisible);
        addConstant(*this, "FIGURE_FLAG_SCARED", (int32_t)e_figure_flag_scared);
        addConstant(*this, "ACTION_CORPSE", (int32_t)FIGURE_ACTION_149_CORPSE);
        addConstant(*this, "ACTION_FOLLOWER_RUNAWAY", (int32_t)FIGURE_ACTION_132_FOLLOWER_RUNAWAY);
        addConstant(*this, "ACTION_HUNTED", (int32_t)ACTION_12_HERD_HUNTED);
        addConstant(*this, "MOVE_AMPHIBIAN", (int32_t)EMOVE_AMPHIBIAN);
        addConstant(*this, "DIR_NONE", (int32_t)DIR_FIGURE_NONE);
        addConstant(*this, "DIR_REROUTE", (int32_t)DIR_FIGURE_REROUTE);
        addConstant(*this, "DIR_CAN_NOT_REACH", (int32_t)DIR_FIGURE_CAN_NOT_REACH);
        addConstant(*this, "DIR_ATTACK", (int32_t)DIR_FIGURE_ATTACK);
        addConstant(*this, "HERD_LAYOUT_SPOTS", (int32_t)FORMATION_LAYOUT_SPOTS);
        addConstant(*this, "TERRAIN_USAGE_AMPHIBIA", (int32_t)TERRAIN_USAGE_AMPHIBIA);
        addConstant(*this, "TERRAIN_USAGE_ANIMAL", (int32_t)TERRAIN_USAGE_ANIMAL);
        addConstant(*this, "MAX_FIGURES", (int32_t)MAX_FIGURES);
        addConstant(*this, "MAX_BUILDINGS", (int32_t)MAX_BUILDINGS);
        addConstant(*this, "TERRAIN_WATER", (int32_t)TERRAIN_WATER);
        addConstant(*this, "TERRAIN_DIKE", (int32_t)TERRAIN_DIKE);
        addConstant(*this, "TERRAIN_ROAD", (int32_t)TERRAIN_ROAD);
        addConstant(*this, "TERRAIN_GROUNDWATER", (int32_t)TERRAIN_GROUNDWATER);
        addConstant(*this, "TERRAIN_FOUNTAIN_RANGE", (int32_t)TERRAIN_FOUNTAIN_RANGE);
        addConstant(*this, "TERRAIN_FLOODPLAIN", (int32_t)TERRAIN_FLOODPLAIN);
        addConstant(*this, "TERRAIN_MEADOW", (int32_t)TERRAIN_MEADOW);
        addConstant(*this, "TERRAIN_IMPASSABLE_HIPPO", (int32_t)TERRAIN_IMPASSABLE_HIPPO);
        addConstant(*this, "TERRAIN_IMPASSABLE_OSTRICH", (int32_t)TERRAIN_IMPASSABLE_OSTRICH);

        addExtern<DAS_BIND_FUN(das_city_bindings::figure_type)>(*this, lib, ".`figure_type",
          SideEffects::accessExternal, "das_city_bindings::figure_type")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_set_destination)>(*this, lib, "set_destination",
          SideEffects::modifyArgument, "das_city_bindings::figure_set_destination")
          ->args({"f", "tile"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_spawn)>(*this, lib, "figure_spawn",
          SideEffects::modifyExternal, "das_city_bindings::figure_spawn")
          ->args({"type", "tile"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_at)>(*this, lib, "figure_at", SideEffects::accessExternal,
          "das_city_bindings::figure_at")
          ->args({"id"});
        addExtern<DAS_BIND_FUN(das_city_bindings::map_size)>(*this, lib, "map_size", SideEffects::accessExternal,
          "das_city_bindings::map_size");
        addExtern<DAS_BIND_FUN(das_city_bindings::load_map)>(*this, lib, "load_map", SideEffects::modifyExternal,
          "das_city_bindings::load_map")
          ->args({"path"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_view)>(*this, lib, "figure_view", SideEffects::accessExternal,
          "das_city_bindings::figure_view")
          ->args({"id"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_move)>(*this, lib, "set_tile", SideEffects::modifyArgument,
          "das_city_bindings::figure_move")
          ->args({"f", "tile"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_route_remove)>(*this, lib, "route_remove",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::figure_route_remove")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_move_ticks)>(*this, lib, "move_ticks",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::figure_move_ticks")
          ->args({"f", "ticks"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_advance_action)>(*this, lib, "advance_action",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::figure_advance_action")
          ->args({"f", "action"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_set_move_type)>(*this, lib, "set_move_type",
          SideEffects::modifyArgument, "das_city_bindings::figure_set_move_type")
          ->args({"f", "type"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_is_boat)>(*this, lib, ".`is_boat", SideEffects::none,
          "das_city_bindings::figure_is_boat")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_max_hit_points)>(*this, lib, ".`max_hit_points",
          SideEffects::none, "das_city_bindings::figure_max_hit_points")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_is_soldier)>(*this, lib, ".`is_soldier", SideEffects::none,
          "das_city_bindings::figure_is_soldier")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_is_enemy)>(*this, lib, ".`is_enemy", SideEffects::none,
          "das_city_bindings::figure_is_enemy")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_set_flag)>(*this, lib, "set_flag", SideEffects::modifyArgument,
          "das_city_bindings::figure_set_flag")
          ->args({"f", "flag", "value"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_in_attack)>(*this, lib, ".`in_attack",
          SideEffects::accessExternal, "das_city_bindings::figure_in_attack")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_is_scared)>(*this, lib, ".`is_scared",
          SideEffects::accessExternal, "das_city_bindings::figure_is_scared")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_fight)>(*this, lib, "fight",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::figure_fight")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_rot_corpse)>(*this, lib, "rot_corpse",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::figure_rot_corpse")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_poof)>(*this, lib, "poof",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::figure_poof")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_play_attack_sound)>(*this, lib, "play_attack_sound",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::figure_play_attack_sound")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_play_die_sound)>(*this, lib, "play_die_sound",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::figure_play_die_sound")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_default_image)>(*this, lib, "set_default_image",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::figure_default_image")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_default_animation)>(*this, lib, "set_default_animation",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::figure_default_animation")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_default_post_load)>(*this, lib, "default_post_load",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::figure_default_post_load")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_set_animation_frame)>(*this, lib, "set_animation_frame",
          SideEffects::modifyArgument, "das_city_bindings::figure_set_animation_frame")
          ->args({"f", "frame"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_set_animation)>(*this, lib, "set_animation",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::figure_set_animation")
          ->args({"f", "key"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_first_image)>(*this, lib, "first_image",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::figure_first_image")
          ->args({"f", "key"});
        addExtern<DAS_BIND_FUN(das_city_bindings::figure_runtime_data)>(*this, lib, "runtime_data",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::figure_runtime_data")
          ->args({"f"});
        addExtern<DAS_BIND_FUN(das_city_bindings::building_runtime_data)>(*this, lib, "runtime_data",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::building_runtime_data")
          ->args({"b"});
        addExtern<DAS_BIND_FUN(das_city_bindings::herd_layout_offset)>(*this, lib, "herd_layout_offset",
          SideEffects::accessExternal, "das_city_bindings::herd_layout_offset")
          ->args({"index"});
        addExtern<DAS_BIND_FUN(das_city_bindings::city_add_animal)>(*this, lib, "city_add_animal",
          SideEffects::modifyExternal, "das_city_bindings::city_add_animal");
        addExtern<DAS_BIND_FUN(::random_generate_next)>(*this, lib, "random_next", SideEffects::modifyExternal,
          "::random_generate_next");
        addExtern<DAS_BIND_FUN(das_city_bindings::random_byte)>(*this, lib, "random_byte", SideEffects::accessExternal,
          "das_city_bindings::random_byte");
        addExtern<DAS_BIND_FUN(das_city_bindings::random_reseed_from_clock)>(*this, lib, "random_reseed_from_clock",
          SideEffects::modifyExternal, "das_city_bindings::random_reseed_from_clock");
        addExtern<DAS_BIND_FUN(::map_ring_start)>(*this, lib, "map_ring_start", SideEffects::accessExternal,
          "::map_ring_start")
          ->args({"size", "distance"});
        addExtern<DAS_BIND_FUN(::map_ring_end)>(*this, lib, "map_ring_end", SideEffects::accessExternal,
          "::map_ring_end")
          ->args({"size", "distance"});
        addExtern<DAS_BIND_FUN(das_city_bindings::map_ring_offset)>(*this, lib, "map_ring_offset",
          SideEffects::accessExternal, "das_city_bindings::map_ring_offset")
          ->args({"index"});
        addExtern<DAS_BIND_FUN(das_city_bindings::building_destroy_reason)>(*this, lib, ".`destroy_reason",
          SideEffects::accessExternal, "das_city_bindings::building_destroy_reason")
          ->args({"b"});
        addExtern<DAS_BIND_FUN(das_city_bindings::building_num_workers)>(*this, lib, ".`num_workers",
          SideEffects::accessExternal, "das_city_bindings::building_num_workers")
          ->args({"b"});
        addExtern<DAS_BIND_FUN(das_city_bindings::building_set_animation)>(*this, lib, "set_animation",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::building_set_animation")
          ->args({"b", "key"});
        addExtern<DAS_BIND_FUN(das_city_bindings::building_add_overlay)>(*this, lib, "add_overlay",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::building_add_overlay")
          ->args({"b", "name"});
        addExtern<DAS_BIND_FUN(das_city_bindings::building_remove_overlay)>(*this, lib, "remove_overlay",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::building_remove_overlay")
          ->args({"b", "name"});
        addExtern<DAS_BIND_FUN(das_city_bindings::temple_complex_id)>(*this, lib, "temple_complex_id",
          SideEffects::accessExternal, "das_city_bindings::temple_complex_id")
          ->args({"type"});
        addExtern<DAS_BIND_FUN(das_city_bindings::building_worker_percentage)>(*this, lib, ".`worker_percentage",
          SideEffects::accessExternal, "das_city_bindings::building_worker_percentage")
          ->args({"b"});
        addExtern<DAS_BIND_FUN(das_city_bindings::building_has_figure)>(*this, lib, "has_figure",
          SideEffects::accessExternal, "das_city_bindings::building_has_figure")
          ->args({"b", "slot"});
        addExtern<DAS_BIND_FUN(das_city_bindings::building_check_labor_problem)>(*this, lib, "check_labor_problem",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::building_check_labor_problem")
          ->args({"b"});
        addExtern<DAS_BIND_FUN(das_city_bindings::building_figure_spawn_timer)>(*this, lib, "figure_spawn_timer",
          SideEffects::accessExternal, "das_city_bindings::building_figure_spawn_timer")
          ->args({"b"});
        addExtern<DAS_BIND_FUN(das_city_bindings::building_figure_spawn_delay)>(*this, lib, ".`figure_spawn_delay",
          SideEffects::accessExternal, "das_city_bindings::building_figure_spawn_delay")
          ->args({"b"});
        addExtern<DAS_BIND_FUN(das_city_bindings::building_set_figure_spawn_delay)>(*this, lib,
          ".`figure_spawn_delay`clone", SideEffects::modifyArgument,
          "das_city_bindings::building_set_figure_spawn_delay")
          ->args({"b", "value"});
        addExtern<DAS_BIND_FUN(das_city_bindings::building_common_spawn_labor_seeker)>(*this, lib,
          "common_spawn_labor_seeker", SideEffects::modifyArgumentAndExternal,
          "das_city_bindings::building_common_spawn_labor_seeker")
          ->args({"b", "min_houses"});
        addExtern<DAS_BIND_FUN(das_city_bindings::building_create_roaming_figure)>(*this, lib, "create_roaming_figure",
          SideEffects::modifyArgumentAndExternal, "das_city_bindings::building_create_roaming_figure")
          ->args({"b", "type", "action", "slot"});
        bind_tile(lib);
        bind_building_overrides(lib);
        bind_building_queries(lib);
        bind_building_services(lib);
        bind_industry(lib);
        das_bind_config(*this, lib);
        das_bind_tables(*this, lib);
        das_bind_reference(*this, lib);
        das_bind_city_state(*this, lib);
        das_bind_buildings(*this, lib);
        das_bind_overlays(*this, lib);
        das_bind_console(*this, lib);
        das_bind_gatherers(*this, lib);
        das_bind_civic(*this, lib);
        das_bind_houses(*this, lib);
        das_bind_docks(*this, lib);
        das_bind_farms(*this, lib);
        das_bind_roads(*this, lib);
        das_bind_walkers(*this, lib);
        das_bind_animals(*this, lib);
        das_bind_placement(*this, lib);
        das_bind_services(*this, lib);
        das_bind_city_services(*this, lib);
        das_bind_monuments(*this, lib);
        das_bind_windows(*this, lib);
        das_bind_building_info(*this, lib);
        das_bind_figure_info(*this, lib);
        das_bind_controls(*this, lib);
        das_bind_advisors(*this, lib);
        das_bind_menus(*this, lib);
        das_bind_empire(*this, lib);
        das_bind_hud(*this, lib);
        das_bind_government(*this, lib);
        das_bind_orders(*this, lib);
        das_bind_build_menu(*this, lib);
        das_bind_missions(*this, lib);
        das_bind_mission_scripts(*this, lib);
        das_bind_nature(*this, lib);
        das_bind_ceremonies(*this, lib);
        das_bind_crime(*this, lib);
        das_bind_migrants(*this, lib);
        das_bind_military(*this, lib);
        das_bind_estates(*this, lib);
        das_bind_features(*this, lib);
        das_bind_venues(*this, lib);
        das_bind_ferries(*this, lib);
        das_bind_fishing(*this, lib);
        das_bind_stores(*this, lib);
        das_bind_saved_state(*this, lib);
        das_bind_clouds(*this, lib);
        das_bind_debug(*this, lib);
        das_bind_debug_overlays(*this, lib);
        das_bind_debug_windows(*this, lib);
        das_bind_cheats(*this, lib);
        das_bind_hooks(*this);
    }
};

REGISTER_MODULE(Module_Akhenaten);
