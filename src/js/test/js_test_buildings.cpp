#include "js/test/js_test_common.h"
#include "city/buildings.h"
#include "city/city_houses.h"
#include "city/city_maintenance.h"
#include "widget/city/placement_preview.h"

#include "building/building.h"
#include "building/building_delivery_path.h"
#include "building/building_entertainment.h"
#include "building/building_house.h"
#include "building/building_mansion.h"
#include "building/building_static_params.h"
#include "building/construction/build_planner.h"
#include "building/building_temple_complex.h"
#include "building/monument_obelisk.h"
#include "building/monument_pyramid.h"
#include "building/monument_royal_tomb.h"
#include "building/monuments.h"
#include "city/city.h"
#include "city/city_buildings.h"
#include "city/city_recorded_paths.h"
#include "city/city_warnings.h"
#include "city/object_info.h"
#include "core/bstring.h"
#include "core/xstring.h"
#include "empire/trader_handler.h"
#include "figure/figure.h"
#include "figure/figure_impl.h"
#include "figure/formation.h"
#include "figuretype/figure_cartpusher.h"
#include "figuretype/figure_plagued_citizen.h"
#include "game/simulation_time.h"
#include "game/game_events.h"
#include "game/resource.h"
#include "graphics/render_queue.h"
#include "graphics/image.h"
#include "graphics/painter.h"
#include "grid/grid.h"
#include "grid/road_access.h"
#include "grid/routing/routing.h"
#include "scenario/scenario.h"
#include "sound/sound_city.h"
#include "sound/channel.h"

#include <algorithm>
#include <vector>

int __building_static_building_size(int type) {
    if (type <= BUILDING_NONE || type >= BUILDING_MAX) {
        return 0;
    }
    return std::max(1, (int)building_static_params::get((e_building_type)type).building_size);
}
ANK_FUNCTION_1(__building_static_building_size);

int __building_static_base_img(int type) {
    if (type <= BUILDING_NONE || type >= BUILDING_MAX) {
        return 0;
    }
    return building_static_params::get((e_building_type)type).base_img();
}
ANK_FUNCTION_1(__building_static_base_img);

int __building_static_labor_category(int type) {
    if (type <= BUILDING_NONE || type >= BUILDING_MAX) {
        return LABOR_CATEGORY_INVALID;
    }
    return building_static_params::get((e_building_type)type).labor_category;
}
ANK_FUNCTION_1(__building_static_labor_category);

int __building_static_guild_worker_terrain(int type) {
    if (type <= BUILDING_NONE || type >= BUILDING_MAX) {
        return -1;
    }
    return building_static_params::get((e_building_type)type).guild_worker_terrain;
}
ANK_FUNCTION_1(__building_static_guild_worker_terrain);

int __test_sound_city_mark_building(int bid, int views) {
    building* b = building_get(bid);
    if (!b || !b->is_valid()) {
        return 0;
    }
    for (int i = 0; i < views; ++i) {
        sound_city().mark_building_view(b, SOUND_DIRECTION_CENTER);
    }
    return sound_city().channel(building_static_params::get(b->type).city_sound);
}
ANK_FUNCTION_2(__test_sound_city_mark_building);

int __test_sound_city_channel(pcstr id) {
    return sound_city().channel(xstring(id));
}
ANK_FUNCTION_1(__test_sound_city_channel);

int __test_sound_city_channel_views(int channel) {
    const auto& channels = sound_city().sounds.channels;
    const int slot = channel - SOUND_CHANNEL_CITY_MIN;
    if (slot < 0 || slot >= (int)channels.size()) {
        return -1;
    }
    return channels[slot].total_views;
}
ANK_FUNCTION_1(__test_sound_city_channel_views);

void __test_sound_city_decay_views() {
    sound_city().decay_views();
}
ANK_FUNCTION(__test_sound_city_decay_views);

static int __test_building_create(int type, int x, int y) {
    if (type <= BUILDING_NONE || type >= BUILDING_MAX) {
        return 0;
    }

    tile2i place = (x < 0 || y < 0) ? tile2i::invalid : tile2i(x, y);
    // Reuse only for unspecified tile; explicit coords create a second instance when needed.
    if (!place.valid()) {
        if (building* existing = city_buildings().first((e_building_type)type)) {
            return existing->id;
        }
        place.set(scenario().map.width / 2, scenario().map.height / 2);
    }

    building* b = city_buildings().create((e_building_type)type, place, 0);
    if (!b || b->id <= 0) {
        return 0;
    }

    add_building(b, 0, 0);
    for (building* part = b->main(); part;) {
        part->state = BUILDING_STATE_VALID;
        if (!part->has_next()) {
            break;
        }
        part = part->next();
    }
    return b->id;
}
ANK_FUNCTION_3(__test_building_create);

static bool __test_entertainment_set(int bid, pcstr property, int value) {
    building_entertainment* ent = building_get(bid)->dcast_entertainment();
    if (!ent) {
        return false;
    }
    return archive_helper::set(ent->runtime_data(), property, bvariant(int32_t(value)), true);
}
ANK_FUNCTION_3(__test_entertainment_set);

static int __test_building_destroy_by_enemy(int bid) {
    building* b = building_get(bid);
    if (!b || !b->is_valid()) {
        return 0;
    }
    city_maintenance().destroy_by_enemy(b);
    return 1;
}
ANK_FUNCTION_1(__test_building_destroy_by_enemy);

// Free a slot the way the game does: 0 = destroy_by_poof (slot just marked unused),
// 1 = deleted by the player and removed by building_update_state.
static int __test_building_release_slot(int bid, int via_delete) {
    building* b = building_get(bid);
    if (!b || !b->is_valid()) {
        return 0;
    }
    if (via_delete) {
        b->state = BUILDING_STATE_DELETED_BY_PLAYER;
        city_buildings().update_state();
    } else {
        b->dcast()->destroy_by_poof(false);
    }
    return b->state == BUILDING_STATE_UNUSED ? 1 : 0;
}
ANK_FUNCTION_2(__test_building_release_slot);

static int __test_destroy_buildings_of_type(int type) {
    if (type <= BUILDING_NONE || type >= BUILDING_MAX) {
        return 0;
    }
    svector<int, 64> ids;
    buildings_valid_do([&](building& b) {
        if ((int)b.type == type) {
            ids.push_back(b.id);
        }
    });
    for (int id : ids) {
        building* b = building_get(id);
        if (b && b->is_valid()) {
            city_maintenance().destroy_by_enemy(b);
        }
    }
    return (int)ids.size();
}
ANK_FUNCTION_1(__test_destroy_buildings_of_type);

static void __test_mansion_update_money_values() {
    building_mansion::update_money_values();
}
ANK_FUNCTION(__test_mansion_update_money_values);

static int __test_mansion_spawn_figure(int bid) {
    building* b = building_get(bid);
    if (!b || !b->is_valid()) {
        return 0;
    }
    auto* m = b->dcast_mansion();
    if (!m) {
        return 0;
    }
    m->spawn_figure();
    return b->has_figure_of_type(BUILDING_SLOT_GOVERNOR, FIGURE_GOVERNOR) ? 1 : 0;
}
ANK_FUNCTION_1(__test_mansion_spawn_figure);

static int __test_building_map_random_7bit(int bid) {
    building* b = building_get(bid);
    if (!b || !b->is_valid()) {
        return -1;
    }
    return b->map_random_7bit;
}
ANK_FUNCTION_1(__test_building_map_random_7bit);

static int __test_building_create_cartpusher_wait_ticks(int bid) {
    building* b = building_get(bid);
    if (!b) {
        return -1;
    }
    figure* f = b->dcast()->create_cartpusher(RESOURCE_GRAIN, 100, (e_figure_action)ACTION_20_CARTPUSHER_INITIAL,
      BUILDING_SLOT_CARTPUSHER);
    return f ? f->wait_ticks : -1;
}
ANK_FUNCTION_1(__test_building_create_cartpusher_wait_ticks);

static int __test_building_create_cartpusher_tick_skip(int bid, int amount) {
    building* b = building_get(bid);
    if (!b) {
        return -1;
    }
    figure* f = b->dcast()->create_cartpusher(RESOURCE_GRAIN, amount, (e_figure_action)ACTION_20_CARTPUSHER_INITIAL,
      BUILDING_SLOT_CARTPUSHER);
    return f ? f->progress_inside_speed : -1;
}
ANK_FUNCTION_2(__test_building_create_cartpusher_tick_skip);

static void __test_building_force_road_access(int bid) {
    building* b = building_get(bid);
    if (!b) {
        return;
    }
    b->has_road_access = true;
    if (!b->road_access.valid()) {
        b->road_access = b->tile;
    }
    if (b->road_network_id <= 0) {
        b->road_network_id = 1;
    }
}
ANK_FUNCTION_1(__test_building_force_road_access);

static void __test_building_set_native_meeting(int hut_id, int meeting_id) {
    building* b = building_get(hut_id);
    if (!b) {
        return;
    }
    b->native_meeting_center_id = (int16_t)meeting_id;
}
ANK_FUNCTION_2(__test_building_set_native_meeting);

static void __test_building_set_road_access(int bid, int x, int y) {
    building* b = building_get(bid);
    if (!b) {
        return;
    }
    b->has_road_access = true;
    b->road_access = tile2i(x, y);
    if (b->road_network_id <= 0) {
        b->road_network_id = 1;
    }
}
ANK_FUNCTION_3(__test_building_set_road_access);

static int __test_building_curse_days(int bid) {
    building* b = building_get(bid);
    if (!b || !b->is_valid()) {
        return -1;
    }
    return b->curse_days_left;
}
ANK_FUNCTION_1(__test_building_curse_days);

static int __test_house_set_population(int bid, int pop) {
    building* b = building_get(bid);
    if (!b || !b->is_valid()) {
        return 0;
    }
    auto* house = b->dcast_house();
    if (!house) {
        return 0;
    }
    house->runtime_data().population = (uint16_t)std::max(0, pop);
    return house->house_population();
}
ANK_FUNCTION_2(__test_house_set_population);

static int __test_house_set_tax_visit(int bid, int collector_id) {
    building* b = building_get(bid);
    auto* house = (b && b->is_valid()) ? b->dcast_house() : nullptr;
    if (!house) {
        return -1;
    }
    house->runtime_data().tax_coverage = 50;
    house->runtime_data().tax_collector_id = (building_id)collector_id;
    return house->runtime_data().tax_collector_id;
}
ANK_FUNCTION_2(__test_house_set_tax_visit);

static int __test_house_tax_collector_id(int bid) {
    building* b = building_get(bid);
    auto* house = (b && b->is_valid()) ? b->dcast_house() : nullptr;
    return house ? house->runtime_data().tax_collector_id : -1;
}
ANK_FUNCTION_1(__test_house_tax_collector_id);

static int __test_house_add_population(int bid, int num_people) {
    building* b = building_get(bid);
    if (!b || !b->is_valid()) {
        return -1;
    }
    auto* house = b->dcast_house();
    if (!house) {
        return -1;
    }
    house->add_population(num_people);
    return house->house_population();
}
ANK_FUNCTION_2(__test_house_add_population);

static int __test_house_mark_plague(int bid, int days) {
    building* b = building_get(bid);
    if (!b || !b->is_valid()) {
        return 0;
    }
    building* main = b->main();
    if (!main) {
        return 0;
    }
    main->mark_plague(days);
    return main->has_plague ? 1 : 0;
}
ANK_FUNCTION_2(__test_house_mark_plague);

static int __test_building_has_plague(int bid) {
    building* b = building_get(bid);
    if (!b || !b->is_valid()) {
        return 0;
    }
    return b->main()->has_plague ? 1 : 0;
}
ANK_FUNCTION_1(__test_building_has_plague);

static int __test_building_figure_spawn_delay(int bid) {
    building* b = building_get(bid);
    return b ? b->figure_spawn_delay : -1;
}
ANK_FUNCTION_1(__test_building_figure_spawn_delay);

static int __test_building_figure_spawn_timer(int bid) {
    building* b = building_get(bid);
    return b ? b->dcast()->figure_spawn_timer() : -2;
}
ANK_FUNCTION_1(__test_building_figure_spawn_timer);

static void __test_building_set_figure_spawn_delay(int bid, int delay) {
    building* b = building_get(bid);
    if (!b) {
        return;
    }
    b->figure_spawn_delay = (short)delay;
}
ANK_FUNCTION_2(__test_building_set_figure_spawn_delay);

static void __test_building_set_houses_covered(int bid, int covered) {
    building* b = building_get(bid);
    if (b) {
        b->houses_covered = (short)std::max(0, covered);
    }
}
ANK_FUNCTION_2(__test_building_set_houses_covered);

static void __test_building_set_open_water_access(int bid, int value) {
    building* b = building_get(bid);
    if (b) {
        b->has_open_water_access = value != 0;
    }
}
ANK_FUNCTION_2(__test_building_set_open_water_access);

static void __test_building_set_figure_slot(int bid, int slot, int fid) {
    building* b = building_get(bid);
    if (!b) {
        return;
    }
    b->set_figure(slot, fid);
}
ANK_FUNCTION_3(__test_building_set_figure_slot);

static xstring __test_building_slot_anim_key(int bid, int slot) {
    building* b = building_get(bid);
    if (!b || !b->is_valid() || slot < 0 || slot >= (int)b->anims.size()) {
        return {};
    }
    return b->anims[slot].key;
}
ANK_FUNCTION_2(__test_building_slot_anim_key);

static int __test_building_slot_anim_frame(int bid, int slot) {
    building* b = building_get(bid);
    if (!b || !b->is_valid() || slot < 0 || slot >= (int)b->anims.size()) {
        return -1;
    }
    return b->anims[slot].current_frame();
}
ANK_FUNCTION_2(__test_building_slot_anim_frame);

static xstring __test_building_anim_key(int bid) {
    building* b = building_get(bid);
    if (!b || !b->is_valid()) {
        return {};
    }
    return b->anim.key;
}
ANK_FUNCTION_1(__test_building_anim_key);

static vec2i __test_building_anim_pos(int type, xstring key) {
    return building_static_params::get((e_building_type)type).animations[key].pos;
}
ANK_FUNCTION_2(__test_building_anim_pos);

static vec2i __test_building_anim_timing(int type, xstring key) {
    const animation_t& anim = building_static_params::get((e_building_type)type).animations[key];
    return {anim.max_frames, anim.duration};
}
ANK_FUNCTION_2(__test_building_anim_timing);

// Call building_impl::update_day() (e.g. pyramid phase advance / congrats).
static void __test_building_update_day(int bid) {
    building* b = building_get(bid);
    auto* impl = b ? b->dcast() : nullptr;
    if (!impl) {
        return;
    }
    impl->update_day();
}
ANK_FUNCTION_1(__test_building_update_day);

static int __test_building_dcy(int type, pcstr field, int level) {
    const building_static_params& params = building_static_params::get((e_building_type)type);
    const int_dcy* value = !strcmp(field, "fire_risk")     ? &params.fire_risk
                           : !strcmp(field, "damage_risk") ? &params.damage_risk
                           : !strcmp(field, "cost")        ? &params.cost
                           : !strcmp(field, "laborers")    ? &params.laborers
                                                           : nullptr;
    if (!value || value->value.empty()) {
        return 0;
    }
    return value->value[std::clamp<int>(level, 0, (int)value->value.size() - 1)];
}
ANK_FUNCTION_3(__test_building_dcy);

static void __test_building_call(int bid, pcstr hook) {
    building* b = building_get(bid);
    auto* impl = (b && b->is_valid()) ? b->dcast() : nullptr;
    if (!impl || !hook) {
        return;
    }
    const xstring name(hook);
    if (name == "spawn_figure") {
        impl->spawn_figure();
    } else if (name == "update_animation") {
        impl->update_animation();
    } else if (name == "update_graphic") {
        impl->update_graphic();
    } else if (name == "update_day") {
        impl->update_day();
    } else if (name == "update_month") {
        impl->update_month();
    } else if (name == "update_year") {
        impl->update_year();
    } else {
        logs::error("[test] __test_building_call: unknown hook %s", hook);
    }
}
ANK_FUNCTION_2(__test_building_call);

static void __test_building_flood(int bid) {
    building* b = building_get(bid);
    if (b && b->is_valid()) {
        b->destroy_by_flooded();
    }
}
ANK_FUNCTION_1(__test_building_flood);

static pcstr __test_building_record(int bid) {
    static bstring256 out;
    building* b = building_get(bid);
    out.clear();
    if (b) {
        out.printf("reason=%d workers=%d progress=%d state=%d", (int)b->destroy_reason, (int)b->num_workers,
          (int)b->progress, (int)b->state);
    }
    return out.c_str();
}
ANK_FUNCTION_1(__test_building_record);

static bool __test_building_non_deletable(int bid) {
    building* b = building_get(bid);
    return b && b->get_flag(e_building_non_deletable);
}
ANK_FUNCTION_1(__test_building_non_deletable);

static void __test_building_update_graphic(int bid) {
    building* b = building_get(bid);
    auto* impl = b ? b->dcast() : nullptr;
    if (!impl) {
        return;
    }
    impl->update_graphic();
}
ANK_FUNCTION_1(__test_building_update_graphic);

static int __test_building_current_image(int bid) {
    building* b = building_get(bid);
    auto m = b ? b->dcast_monument() : nullptr;
    if (!m) {
        return 0;
    }
    const int id = m->building_image_get();
    return (id > 0 && image_get(id)) ? id : 0;
}
ANK_FUNCTION_1(__test_building_current_image);

static int __test_building_figure_id(int bid, int slot) {
    building* b = building_get(bid);
    if (!b || !b->is_valid()) {
        return 0;
    }
    return b->get_figure_id(slot);
}
ANK_FUNCTION_2(__test_building_figure_id);

static int __test_building_is_fancy(int bid) {
    building* b = building_get(bid);
    return (b && b->is_valid() && b->get_flag(e_building_fancy)) ? 1 : 0;
}
ANK_FUNCTION_1(__test_building_is_fancy);

static int __test_building_road_access_tile(int bid) {
    building* b = building_get(bid);
    if (!b || !b->is_valid()) {
        return -1;
    }
    building* m = b->main();
    if (!m || !m->road_access.valid()) {
        return -1;
    }
    return m->road_access.grid_offset();
}
ANK_FUNCTION_1(__test_building_road_access_tile);

static void __test_building_road_access_set_stale(int bid) {
    building* b = building_get(bid);
    if (!b || !b->is_valid()) {
        return;
    }
    building* m = b->main();
    if (!m) {
        return;
    }
    m->has_road_access = true;
    m->road_network_id = 1;
    m->distance_from_entry = 1;
    m->road_access = m->tile;
}
ANK_FUNCTION_1(__test_building_road_access_set_stale);

static int __test_building_road_access_fields_cleared(int bid) {
    building* b = building_get(bid);
    if (!b || !b->is_valid()) {
        return 0;
    }
    building* m = b->main();
    if (!m) {
        return 0;
    }
    return (!m->has_road_access && m->road_network_id == 0 && m->distance_from_entry == 0 && !m->road_access.valid())
             ? 1
             : 0;
}
ANK_FUNCTION_1(__test_building_road_access_fields_cleared);

static int __test_building_road_access_match_preview(int bid) {
    building* b = building_get(bid);
    if (!b || !b->is_valid()) {
        return 0;
    }
    building* m = b->main();
    if (!m) {
        return 0;
    }
    int variant = 0;
    if (building_static_params::get(m->type).flags.is_temple_complex) {
        auto complex = m->dcast_temple_complex();
        variant = complex ? complex->runtime_data().variant : 0;
    }
    const bool assume = building_type_ghost_assume_occupied(m->type);
    building_road_ports stored = building_road_ports_stored(*m);
    building_road_ports preview
      = building_road_ports_preview(m->tile, m->type, m->size, m->orientation, variant, assume);
    if (!stored.valid || !preview.valid) {
        return 0;
    }
    return (stored.tile == preview.tile) ? 1 : 0;
}
ANK_FUNCTION_1(__test_building_road_access_match_preview);

static int __test_building_type_ghost_road_access(int type) {
    return building_type_ghost_road_access((e_building_type)type) ? 1 : 0;
}
ANK_FUNCTION_1(__test_building_type_ghost_road_access);

static int __test_building_type_ghost_assume_occupied(int type) {
    return building_type_ghost_assume_occupied((e_building_type)type) ? 1 : 0;
}
ANK_FUNCTION_1(__test_building_type_ghost_assume_occupied);

static int __test_building_type_hover_road_access(int type) {
    return building_type_hover_road_access((e_building_type)type) ? 1 : 0;
}
ANK_FUNCTION_1(__test_building_type_hover_road_access);

// Construction warnings captured since the last __test_construction_warnings_reset().
static std::vector<xstring> g_test_construction_warnings;
static bool g_test_construction_warnings_subscribed = false;

static void __test_construction_warnings_reset() {
    if (!g_test_construction_warnings_subscribed) {
        g_test_construction_warnings_subscribed = true;
        events::subscribe_permanent(
          [](event_construction_warning ev) { g_test_construction_warnings.push_back(ev.id); });
    }
    g_test_construction_warnings.clear();
}
ANK_FUNCTION(__test_construction_warnings_reset);

static int __test_construction_warning_count(pcstr id) {
    int count = 0;
    for (const xstring& w : g_test_construction_warnings) {
        if (w == id) {
            ++count;
        }
    }
    return count;
}
ANK_FUNCTION_1(__test_construction_warning_count);

static void __test_building_set_workers(int bid, int workers) {
    building* b = building_get(bid);
    if (!b) {
        return;
    }
    building* m = b->main();
    if (!m) {
        return;
    }
    m->num_workers = std::max(0, workers);
    for (building* part = m; part;) {
        part->num_workers = m->num_workers;
        if (!part->has_next()) {
            break;
        }
        part = part->next();
    }
}
ANK_FUNCTION_2(__test_building_set_workers);

static void __test_building_spawn_figure(int bid) {
    building* b = building_get(bid);
    if (!b || !b->is_valid()) {
        return;
    }
    b->has_road_access = true;
    if (auto* impl = b->dcast()) {
        impl->spawn_figure();
    }
}
ANK_FUNCTION_1(__test_building_spawn_figure);

static void __test_city_buildings_update_tick() {
    city_building_stats().update_tick(/*refresh_only*/ true);
}
ANK_FUNCTION(__test_city_buildings_update_tick);

static void __test_city_buildings_update_counters() {
    city_building_stats().update_counters();
}
ANK_FUNCTION(__test_city_buildings_update_counters);

static int __test_building_shows_delivery_paths(int bid) {
    building* b = building_get(bid);
    if (!b) {
        return 0;
    }
    return building_shows_delivery_paths(*b) ? 1 : 0;
}
ANK_FUNCTION_1(__test_building_shows_delivery_paths);

static void __test_building_push_recorded_path(int bid, int path_id) {
    building* b = building_get(bid);
    if (!b || !b->is_valid()) {
        return;
    }
    building* main = b->main();
    recorded_paths().building_push(main ? main->id : bid, path_id);
}
ANK_FUNCTION_2(__test_building_push_recorded_path);

static int __test_building_recorded_path_at(int bid, int index) {
    building* b = building_get(bid);
    if (!b || !b->is_valid()) {
        return 0;
    }
    building* main = b->main();
    return recorded_paths().building_path_at(main ? main->id : bid, index);
}
ANK_FUNCTION_2(__test_building_recorded_path_at);

#include "building/building_burning_ruin.h"
#include "grid/random.h"

static int __test_map_random_at(int x, int y) {
    return map_random_get(tile2i(x, y));
}
ANK_FUNCTION_2(__test_map_random_at);

static int __test_burning_ruin_create(int x, int y) {
    building* b = city_buildings().create(BUILDING_BURNING_RUIN, tile2i(x, y), 0);
    return (b && b->id > 0) ? b->id : 0;
}
ANK_FUNCTION_2(__test_burning_ruin_create);

static int __test_burning_ruin_update(int bid) {
    building* b = building_get(bid);
    auto* ruin = b ? b->dcast_burning_ruin() : nullptr;
    return ruin ? (ruin->update() ? 1 : 0) : -1;
}
ANK_FUNCTION_1(__test_burning_ruin_update);

static int __test_building_fire_duration(int bid) {
    building* b = building_get(bid);
    return b ? b->fire_duration : -1000;
}
ANK_FUNCTION_1(__test_building_fire_duration);

static void __test_city_check_building_destroying() {
    city_maintenance().check_building_destroying();
}
ANK_FUNCTION(__test_city_check_building_destroying);

#include "figuretype/figure_fireman.h"

// One ACTION_5_FIREMAN_AT_FIRE tick from a fireman standing next to the ruin; returns the ruin's fire_duration.
static int __test_fireman_extinguish_tick(int ruin_id) {
    building* ruin = building_get(ruin_id);
    if (!ruin || !ruin->dcast_burning_ruin()) {
        return -1000;
    }

    figure* f = figure_create(FIGURE_FIREMAN, ruin->tile.shifted(1, 0), DIR_0_TOP_RIGHT);
    figure_fireman* fireman = f ? f->dcast<figure_fireman>() : nullptr;
    if (!fireman) {
        return -1000;
    }

    f->action_state = ACTION_5_FIREMAN_AT_FIRE;
    f->wait_ticks = 50;
    f->set_destination(ruin_id);
    fireman->extinguish_fire();
    f->poof();
    return ruin->fire_duration;
}
ANK_FUNCTION_1(__test_fireman_extinguish_tick);

// Calls extinguish_fire on a fresh fireman standing `distance` tiles from the ruin until he leaves the fire.
static int __test_fireman_ticks_at_fire(int ruin_id, int distance) {
    building* ruin = building_get(ruin_id);
    if (!ruin || !ruin->dcast_burning_ruin()) {
        return -1000;
    }

    figure* f = figure_create(FIGURE_FIREMAN, ruin->tile.shifted(distance, 0), DIR_0_TOP_RIGHT);
    figure_fireman* fireman = f ? f->dcast<figure_fireman>() : nullptr;
    if (!fireman) {
        return -1000;
    }

    f->action_state = ACTION_5_FIREMAN_AT_FIRE;
    f->wait_ticks = 50;
    f->set_destination(ruin_id);
    fireman->runtime_data().extinguish_ticks = 0;

    int ticks = 0;
    while (f->action_state == ACTION_5_FIREMAN_AT_FIRE && ticks < 1000) {
        fireman->extinguish_fire();
        ++ticks;
    }
    f->poof();
    return ticks;
}
ANK_FUNCTION_2(__test_fireman_ticks_at_fire);

static int __test_building_is_rubble(int bid) {
    building* b = building_get(bid);
    return (b && b->state == BUILDING_STATE_RUBBLE) ? 1 : 0;
}
ANK_FUNCTION_1(__test_building_is_rubble);

static int __test_house_change_to(int bid, int type) {
    building* b = building_get(bid);
    if (!b || !b->dcast_house()) {
        return 0;
    }
    building_house::change_to(*b, (e_building_type)type, true);
    return 1;
}
ANK_FUNCTION_2(__test_house_change_to);

// One day of house evolution for a single house, as city_t::house_process_evolve runs it; returns the new type.
static int __test_house_evolve_day(int bid) {
    building* b = building_get(bid);
    auto* house = b ? b->dcast_house() : nullptr;
    if (!house) {
        return -1;
    }
    city_houses().reset_demands();
    const e_building_type save_type = house->type();
    house->evolve(&city_houses());
    if (house->type() != save_type) {
        house->base.clear_impl();
    }
    return b->type;
}
ANK_FUNCTION_1(__test_house_evolve_day);

static int __test_house_evolve_status(int bid) {
    building* b = building_get(bid);
    auto* house = b ? b->dcast_house() : nullptr;
    if (!house) {
        return -100;
    }
    city_houses().reset_demands();
    return house->check_evolve_status(&city_houses());
}
ANK_FUNCTION_1(__test_house_evolve_status);

// has_required_goods_and_services on fresh demand counters, then the advisor demands from them (city.houses.*).
static int __test_house_has_requirements(int bid, int for_upgrade) {
    building* b = building_get(bid);
    auto* house = b ? b->dcast_house() : nullptr;
    if (!house) {
        return -100;
    }
    city_houses().reset_demands();
    return house->has_required_goods_and_services(for_upgrade, &city_houses());
}
ANK_FUNCTION_2(__test_house_has_requirements);

static int __test_house_consume_goods(int bid, int day) {
    building* b = building_get(bid);
    auto* house = b ? b->dcast_house() : nullptr;
    if (!house) {
        return 0;
    }
    house->consume_goods(day);
    return 1;
}
ANK_FUNCTION_2(__test_house_consume_goods);

// The daily evolve-and-consume pass of every house, as if it ran on `day` of the month.
static void __test_city_house_process_evolve_on_day(int day) {
    const int saved_day = simtime().day;
    simtime().day = day;
    city_houses().process_evolve();
    simtime().day = saved_day;
}
ANK_FUNCTION_1(__test_city_house_process_evolve_on_day);

static xstring __test_house_image_key(int bid) {
    building* b = building_get(bid);
    auto* house = b ? b->dcast_house() : nullptr;
    return house ? house->runtime_data().image_key : xstring{};
}
ANK_FUNCTION_1(__test_house_image_key);

static int __test_house_image_id(int bid) {
    building* b = building_get(bid);
    auto* house = b ? b->dcast_house() : nullptr;
    return house ? house->runtime_data().image_id : 0;
}
ANK_FUNCTION_1(__test_house_image_id);

static int __test_planner_preview_red_tiles() {
    render_command_vec commands;
    render_command_vec subcommands;
    painter ctx = make_painter();
    ctx.recording.commands = &commands;
    ctx.recording.subcommands = &subcommands;
    placement_preview::draw(ctx);
    int red = 0;
    for (const render_command_t& c : commands) {
        if (c.mask == COLOR_MASK_RED || c.mask == COLOR_MASK_RED_30) {
            ++red;
        }
    }
    return red;
}
ANK_FUNCTION(__test_planner_preview_red_tiles);

static int __test_house_expand(int bid) {
    building* b = building_get(bid);
    auto* house = b ? b->dcast_house() : nullptr;
    if (!house) {
        return -1;
    }
    const e_building_type before = b->type;
    const bool expanded = house->evolve_expand();
    if (b->type != before) {
        b->clear_impl();
    }
    return expanded ? b->type : -1;
}
ANK_FUNCTION_1(__test_house_expand);

static int __test_house_devolve(int bid) {
    building* b = building_get(bid);
    auto* house = b ? b->dcast_house() : nullptr;
    if (!house) {
        return -1;
    }
    const e_building_type before = b->type;
    house->devolve_special();
    if (b->type != before) {
        b->clear_impl();
    }
    return b->type;
}
ANK_FUNCTION_1(__test_house_devolve);

static void __test_house_set_goods(int bid, int food, int good) {
    building* b = building_get(bid);
    auto* house = b ? b->dcast_house() : nullptr;
    if (!house) {
        return;
    }
    house->runtime_data().foods[0] = (uint16_t)std::max(0, food);
    house->runtime_data().inventory[INVENTORY_GOOD1] = (uint16_t)std::max(0, good);
}
ANK_FUNCTION_3(__test_house_set_goods);

static pcstr __test_houses_in_area(int x0, int y0, int x1, int y1) {
    static bstring1024 out;
    out.clear();
    for (int y = y0; y <= y1; ++y) {
        for (int x = x0; x <= x1; ++x) {
            building* b = city_buildings().at(tile2i(x, y));
            auto* house = b ? b->dcast_house() : nullptr;
            if (!house || !b->is_valid() || b->tile != tile2i(x, y)) {
                continue;
            }
            const auto& d = house->runtime_data();
            out.append_fmt("%d,%d:%d:%d:%d:%d:%d;", x, y, (int)b->type, (int)b->size, (int)d.population, (int)d.foods[0],
              (int)d.inventory[INVENTORY_GOOD1]);
        }
    }
    return out.c_str();
}
ANK_FUNCTION_4(__test_houses_in_area);

static pcstr __test_building_index_matches_scan() {
    static std::string out;
    out.clear();
    for (int t = BUILDING_NONE + 1; t < BUILDING_MAX; ++t) {
        const e_building_type type = (e_building_type)t;
        std::vector<int> by_index;
        buildings_valid_do([&](building& b) { by_index.push_back(b.id); }, type);
        std::vector<int> by_scan;
        for (int i = 1; i < MAX_BUILDINGS; ++i) {
            building* b = building_get(i);
            if (b->is_valid() && b->type == type) {
                by_scan.push_back(i);
            }
        }
        if (by_index != by_scan) {
            out = "type " + std::to_string(t) + ": index " + std::to_string(by_index.size()) + " scan "
                  + std::to_string(by_scan.size());
            return out.c_str();
        }
    }
    int houses_index = 0;
    buildings_house_do([&](building_house*) { ++houses_index; });
    int houses_scan = 0;
    for (int i = 1; i < MAX_BUILDINGS; ++i) {
        if (building_get(i)->dcast_house()) {
            ++houses_scan;
        }
    }
    if (houses_index != houses_scan) {
        out = "houses: index " + std::to_string(houses_index) + " scan " + std::to_string(houses_scan);
    }
    return out.c_str();
}
ANK_FUNCTION(__test_building_index_matches_scan);
