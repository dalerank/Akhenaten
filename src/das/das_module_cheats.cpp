#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building_house.h"
#include "city/city_animals.h"
#include "city/city_figures.h"
#include "city/city_fishing_points.h"
#include "city/city_floods.h"
#include "city/city_health.h"
#include "city/city_message.h"
#include "city/city_population.h"
#include "city/city_religion.h"
#include "city/city_warnings.h"
#include "city/object_info.h"
#include "city/ratings.h"
#include "core/memory_manager.h"
#include "core/profiler.h"
#include "das/das_types.h"
#include "dev/debug.h"
#include "empire/empire.h"
#include "empire/empire_traders.h"
#include "figuretype/figure_enemy.h"
#include "figuretype/figure_enemy_transport.h"
#include "figuretype/figure_enemy_warship.h"
#include "game/game_config.h"
#include "game/game_events.h"
#include "game/governor_journal.h"
#include "game/reference_playthrough.h"
#include "game/session.h"
#include "game/simulation.h"
#include "game/simulation_time.h"
#include "graphics/elements/ui_imgui.h"
#include "graphics/residency_atlas.h"
#include "grid/copper.h"
#include "grid/gardens.h"
#include "grid/gems.h"
#include "grid/golden.h"
#include "grid/terrain.h"
#include "grid/tiles.h"
#include "grid/water.h"
#include "input/input.h"
#include "io/gamestate/boilerplate.h"
#include "scenario/scenario.h"
#include "scenario/scenario_invasion.h"
#include "sound/sound_music.h"
#include "widget/widget_city.h"
#include "widget/widget_figure_follow.h"
#include "window/figure_info_thumbnails.h"

using imgui_windows = ui::imgui_debug_windows_t;

MAKE_TYPE_FACTORY(GodState, god_state);
MAKE_TYPE_FACTORY(Floods, floods_t);
MAKE_TYPE_FACTORY(ImguiWindows, imgui_windows);
DAS_BASE_BIND_ENUM_FACTORY(e_flood_state, "FloodState")
DAS_BASE_BIND_ENUM_CAST(e_flood_state, "FloodState")

namespace {

    struct das_cheat_bindings {
        static const char* text(const char* value) { return value ? value : ""; }

        static void advance_year() {
            simtime().advance_year();
            g_simulation.advance_year();
        }
        static void show_console_text(const char* value) { events::emit(event_city_console_text{text(value)}); }
        static void show_god_text(int32_t god, const char* id) { messages::god(god, text(id)); }

        static void collapse(building& b) { b.destroy_by_collapse(); }
        static void change_house(building& b, int32_t type) {
            building_house::change_to(b, (e_building_type)type, true);
        }
        static void heal_house(building& b) {
            auto* house = b.dcast_house();
            if (!house) {
                return;
            }
            building& main = house->main()->base;
            main.disease_days = 0;
            main.has_plague = false;
            house->runtime_data().sick_months = 0;
            house->runtime_data().plague_distance = 0;
            if (house->house_population() > 0) {
                main.common_health = 100;
            }
        }
        static void infect_city() { city_health().start_plague(true); }
        static void start_disease(int32_t people, int32_t plague_people) {
            city_health().start_disease(people, true, plague_people);
        }
        static void remove_figures(e_figure_type type) { city_figures().remove_figures(type); }

        static void population_milestone() { city_population().reached_milestone(true); }
        static void set_prosperity_rating(int32_t value) { city_ratings().prosperity = value; }
        static void set_culture_rating(int32_t value) { city_ratings().culture = value; }

        static god_state& god(int32_t id) { return city_gods().gods[std::clamp<int32_t>(id, 0, MAX_GODS - 1)]; }
        static void minor_blessing(int32_t id) { city_gods().perform_minor_blessing((e_god)id, true); }
        static void major_blessing(int32_t id) { city_gods().perform_major_blessing((e_god)id, true); }
        static void minor_curse(int32_t id) { city_gods().perform_minor_curse((e_god)id); }
        static void major_curse(int32_t id) { city_gods().perform_major_curse((e_god)id); }

        static floods_t& flood_state() { return floods(); }
        static int32_t flood_end_cycle() { return floods().end_cycle(); }
        static float flood_period() { return floods().period_length(false); }
        static float flood_next_period() { return floods().period_length(true); }
        static int32_t flood_subcycle() { return floods().current_subcycle(); }

        static void update_fishing_points(int32_t count) { city_fishing_points().update_month(count); }
        static void decay_gardens(int32_t amount) {
            map_tiles_foreach_map_tile([amount](tile2i tile) {
                if (map_terrain_is(tile, TERRAIN_GARDEN)) {
                    map_tiles_garden_decay_update(tile, amount);
                }
            });
        }

        static tile2i tile_under_mouse() {
            const tile2i tile = screen_city().update_city_view_coords(input::mouse_pos());
            return tile2i(tile.x(), tile.y());
        }
        static tile2i free_water_tile(const tile2i& from) {
            tile2i tile = from;
            return tile.valid() && map_water_find_free_tile(tile) ? tile2i(tile.x(), tile.y()) : tile2i::invalid;
        }
        static figure* spawn_figure(int32_t type, const tile2i& tile) {
            if (type <= FIGURE_NONE || type >= FIGURE_MAX || !tile.valid()) {
                return nullptr;
            }
            figure* f = figure_create((e_figure_type)type, tile, DIR_0_TOP_RIGHT);
            return f && f->is_valid() ? f : nullptr;
        }
        static void sink(figure& f) { f.dcast()->kill(); }
        static void set_faction(figure& f, int32_t faction) { f.faction_id = (uint8_t)faction; }
        static bool start_enemy(figure& f) {
            figure_enemy* enemy = f.is_enemy() ? f.dcast_enemy() : nullptr;
            if (enemy) {
                f.action_state = enemy->enemy_initial_action();
            }
            return enemy != nullptr;
        }
        static int32_t enemy_transport_type(int32_t enemy) { return enemy_transport_type_for((e_enemy_type)enemy); }
        static int32_t enemy_warship_type(int32_t enemy) { return enemy_warship_type_for((e_enemy_type)enemy); }

        static void start_invasion(int32_t enemy, int32_t size, int32_t x, int32_t y, int32_t want_destroy,
          bool via_sea) {
            invasion_opts_t opts;
            opts.enemy_type = (e_enemy_type)enemy;
            opts.size = size;
            opts.invasion_point = {x, y};
            opts.invasion_id = 23;
            opts.want_destroy = (uint8_t)want_destroy;
            opts.via_sea = via_sea;
            opts.warships = size / 4;
            opts.kind = opts.enemy_type == ENEMY_12_EGYPTIAN ? INVASION_KIND_PHARAOH : INVASION_KIND_FOREIGN;
            invasions().start(opts);
        }
        static bool launch_invasion(e_enemy_type enemy, int32_t size, int32_t want_destroy, const char* message) {
            invasion_opts_t opts;
            opts.enemy_type = enemy;
            opts.size = size;
            opts.attack_type = FORMATION_ATTACK_FOOD_CHAIN;
            opts.invasion_point = tile2i::invalid;
            opts.invasion_id = 23;
            opts.want_destroy = (uint8_t)want_destroy;
            const tile2i tile = invasions().launch(opts);
            if (tile.valid() && *text(message)) {
                invasions_t::emit_local_invasion_attack_message(text(message),
                  (uint16_t)invasions().last_internal_invasion_id, tile.grid_offset());
            }
            return tile.valid();
        }
        static void run_event(int32_t tag) { scenario().events.run_now(tag); }

        static void besiege(int32_t city_id) {
            if (empire_city* city = empire().city(city_id)) {
                city->set_under_siege(1);
            }
        }
        static void lift_siege(int32_t city_id) { empire().end_siege(city_id); }
        static void lift_all_sieges() { empire().end_all_sieges(); }
        static void clear_empire_traders() { empire_traders().clear_all(); }
        static void send_empire_trader(int32_t city_id) { empire_traders().send_trader(city_id); }
        static void update_empire_traders() { empire_traders().update(); }

        static float memory_total() { return (float)(g_memory.total() / (1024.0 * 1024.0)); }
        static float memory_of_packs() { return (float)(g_memory.used(MEMORY_PACK_TEXTURES) / (1024.0 * 1024.0)); }
        static int32_t memory_pack_textures() { return (int32_t)g_memory.pack_texture_allocs().size(); }
        static void log_memory() { g_memory.log(); }
        static void trace_allocations([[maybe_unused]] bool on) {
#if defined(TRACY_ENABLE) && defined(TRACY_MEMORY_ENABLE)
            TracyProfilerAvailable = on;
#endif
        }
        static void request_script_reload() {
            das_vm().request_reload();
            das_vm().request_refresh();
        }
        static void save_all_features() { game_features::save_all(); }
        static bool save_map_file(const char* file) { return GamestateIO::write_map(text(file)); }
        static bool game_is_running() { return game_session().active; }
        static void play_track(const char* name) { sound_music().play_track(text(name)); }

        static void enable_governor_journal(bool on) {
            game_features::gameopt_governor_journal.set(on);
            if (!on) {
                governor_journal().close(governor_journal().owner());
            }
        }
        static void flush_governor_journal() { governor_journal().flush(); }
        static bool governor_journal_enabled() { return governor_journal().enabled(); }
        static bool governor_journal_open() { return governor_journal().open(); }

        static bool has_reference(int32_t mission) {
            reference_mission_t data;
            return reference_playthrough_t::find(mission, data);
        }
        static bool start_reference(int32_t mission) { return reference_playthrough().load_and_start(mission); }
        static void stop_reference() { reference_playthrough().stop(); }

        static void atlas_enable(int32_t size) { res_atlas::enable(size); }
        static void atlas_disable() { res_atlas::disable(); }
        static void atlas_reset() { res_atlas::reset(); }
        static void atlas_render(bool on) { res_atlas::set_render(on); }
        static void atlas_preview(bool on) { res_atlas::set_preview(on); }
        static void atlas_linear(bool on) { res_atlas::set_page_linear(on); }
        static void atlas_log_stats() { res_atlas::log_stats(); }
        static void atlas_dump(const char* file) { res_atlas::dump(text(file)); }

        static imgui_windows& imgui_debug_windows() { return ui::imgui_debug_windows(); }

        static int32_t& house_update_delay() { return building_house::max_update_delay; }
        static bool& ostriches_allowed() { return city_animals().allow_spawn_ostrich; }
        static int32_t& figure_follow_refresh_ms() { return figure_follow().settings.refresh_ms; }
        static int32_t& figure_follow_size() { return figure_follow().settings.size; }
        static int32_t& figure_follow_offset_x() { return figure_follow().settings.offset.x; }
        static int32_t& figure_follow_offset_y() { return figure_follow().settings.offset.y; }
        static int32_t& thumbnail_offset_x() { return figure_thumbnails().image_offset.x; }
        static int32_t& thumbnail_offset_y() { return figure_thumbnails().image_offset.y; }
        static int32_t& figure_search_radius() { return object_info::figure_search_radius; }
        static int32_t debug_render_mode() { return ::debug_render_mode(); }
        static void set_debug_render_mode(int32_t mode) { ::set_debug_render_mode((e_debug_render)mode); }
        static int32_t debug_building() { return get_debug_building_id(); }
        static void set_debug_building(int32_t id) { set_debug_building_id(id); }
    };

} // namespace

namespace das {

#define DAS_CHEAT_FIELD(name) addField<DAS_BIND_MANAGED_FIELD(name)>(#name, #name)

    struct GodStateAnnotation : ManagedStructureAnnotation<god_state, false, false> {
        GodStateAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("GodState", ml) {
            DAS_CHEAT_FIELD(mood);
            DAS_CHEAT_FIELD(target_mood);
            DAS_CHEAT_FIELD(wrath_bolts);
            DAS_CHEAT_FIELD(happy_ankhs);
            DAS_CHEAT_FIELD(blessing_done);
            DAS_CHEAT_FIELD(curse_done);
            DAS_CHEAT_FIELD(months_since_festival);
            DAS_CHEAT_FIELD(unused1);
            DAS_CHEAT_FIELD(unused2);
            DAS_CHEAT_FIELD(unused3);
            addField<uint8_t, offsetof(god_state, is_known)>("is_known", "is_known");
        }
    };

    struct FloodsAnnotation : ManagedStructureAnnotation<floods_t, false, false> {
        FloodsAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("Floods", ml) {
            DAS_CHEAT_FIELD(season);
            DAS_CHEAT_FIELD(season_initial);
            DAS_CHEAT_FIELD(season_default);
            DAS_CHEAT_FIELD(duration);
            DAS_CHEAT_FIELD(duration_initial);
            DAS_CHEAT_FIELD(duration_default);
            DAS_CHEAT_FIELD(quality_initial);
            DAS_CHEAT_FIELD(quality_current);
            DAS_CHEAT_FIELD(quality_last);
            DAS_CHEAT_FIELD(quality_next);
            DAS_CHEAT_FIELD(flood_progress);
            DAS_CHEAT_FIELD(flood_progress_target);
            DAS_CHEAT_FIELD(flood_progress_tick);
            DAS_CHEAT_FIELD(floodplain_width);
            DAS_CHEAT_FIELD(has_floodplains);
            DAS_CHEAT_FIELD(force_inundation);
            DAS_CHEAT_FIELD(season_month);
            DAS_CHEAT_FIELD(state);
            DAS_CHEAT_FIELD(fticks);
            DAS_CHEAT_FIELD(debug_year_period);
            DAS_CHEAT_FIELD(unk00);
        }
    };

    struct ImguiWindowsAnnotation : ManagedStructureAnnotation<imgui_windows, false, false> {
        ImguiWindowsAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("ImguiWindows", ml) {
            DAS_CHEAT_FIELD(metrics);
            DAS_CHEAT_FIELD(id_stack);
            DAS_CHEAT_FIELD(debug_log);
        }
    };

#undef DAS_CHEAT_FIELD

    template <typename FuncT, FuncT fn>
    static void add_cheat(Module& module, ModuleLibrary& lib, const char* name,
      std::initializer_list<const char*> args = {}) {
        addExtern<FuncT, fn>(module, lib, name, SideEffects::modifyExternal, name)->args(args);
    }

    template <typename FuncT, FuncT fn>
    static void add_figure_cheat(Module& module, ModuleLibrary& lib, const char* name,
      std::initializer_list<const char*> args) {
        addExtern<FuncT, fn>(module, lib, name, SideEffects::modifyArgumentAndExternal, name)->args(args);
    }

    template <typename FuncT, FuncT fn>
    static void add_cheat_ref(Module& module, ModuleLibrary& lib, const char* name,
      std::initializer_list<const char*> args = {}) {
        addExtern<FuncT, fn, SimNode_ExtFuncCallRef>(module, lib, name, SideEffects::accessExternal, name)->args(args);
    }

    template <typename FuncT, FuncT fn>
    static void add_cheat_tile(Module& module, ModuleLibrary& lib, const char* name,
      std::initializer_list<const char*> args = {}) {
        addExtern<FuncT, fn, SimNode_ExtFuncCallAndCopyOrMove>(module, lib, name, SideEffects::accessExternal, name)
          ->args(args);
    }

} // namespace das

static void das_bind_city_cheats(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_cheat_bindings;

    add_cheat<DAS_BIND_FUN(B::advance_year)>(module, lib, "advance_year");
    add_cheat<DAS_BIND_FUN(B::show_console_text)>(module, lib, "show_console_text", {"text"});
    add_cheat<DAS_BIND_FUN(B::show_god_text)>(module, lib, "show_god_text", {"god", "id"});

    add_figure_cheat<DAS_BIND_FUN(B::collapse)>(module, lib, "collapse", {"b"});
    add_figure_cheat<DAS_BIND_FUN(B::change_house)>(module, lib, "change_house", {"b", "type"});
    add_figure_cheat<DAS_BIND_FUN(B::heal_house)>(module, lib, "heal_house", {"b"});
    add_cheat<DAS_BIND_FUN(B::infect_city)>(module, lib, "infect_city");
    add_cheat<DAS_BIND_FUN(B::start_disease)>(module, lib, "start_disease", {"people", "plague_people"});
    add_cheat<DAS_BIND_FUN(B::remove_figures)>(module, lib, "remove_figures", {"type"});
    add_cheat<DAS_BIND_FUN(B::population_milestone)>(module, lib, "population_milestone");
    add_cheat<DAS_BIND_FUN(B::set_prosperity_rating)>(module, lib, "set_prosperity_rating", {"value"});
    add_cheat<DAS_BIND_FUN(B::set_culture_rating)>(module, lib, "set_culture_rating", {"value"});

    add_cheat_ref<DAS_BIND_FUN(B::god)>(module, lib, "god_state", {"god"});
    add_cheat<DAS_BIND_FUN(B::minor_blessing)>(module, lib, "minor_blessing", {"god"});
    add_cheat<DAS_BIND_FUN(B::major_blessing)>(module, lib, "major_blessing", {"god"});
    add_cheat<DAS_BIND_FUN(B::minor_curse)>(module, lib, "minor_curse", {"god"});
    add_cheat<DAS_BIND_FUN(B::major_curse)>(module, lib, "major_curse", {"god"});

    add_cheat_ref<DAS_BIND_FUN(B::flood_state)>(module, lib, "floods");
    add_cheat<DAS_BIND_FUN(B::flood_end_cycle)>(module, lib, "flood_end_cycle");
    add_cheat<DAS_BIND_FUN(B::flood_period)>(module, lib, "flood_period");
    add_cheat<DAS_BIND_FUN(B::flood_next_period)>(module, lib, "flood_next_period");
    add_cheat<DAS_BIND_FUN(B::flood_subcycle)>(module, lib, "flood_subcycle");

    add_cheat<DAS_BIND_FUN(B::update_fishing_points)>(module, lib, "update_fishing_points", {"count"});
    add_cheat<DAS_BIND_FUN(B::decay_gardens)>(module, lib, "decay_gardens", {"amount"});
    add_cheat<DAS_BIND_FUN(map_tiles_gardens_clear_all)>(module, lib, "clear_gardens");
    add_cheat<DAS_BIND_FUN(map_copper_init)>(module, lib, "map_copper_init");
    add_cheat<DAS_BIND_FUN(map_gems_init)>(module, lib, "map_gems_init");
    add_cheat<DAS_BIND_FUN(map_golden_init)>(module, lib, "map_golden_init");
}

static void das_bind_army_cheats(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_cheat_bindings;

    add_cheat_tile<DAS_BIND_FUN(B::tile_under_mouse)>(module, lib, "tile_under_mouse");
    add_cheat_tile<DAS_BIND_FUN(B::free_water_tile)>(module, lib, "free_water_tile", {"tile"});
    add_cheat<DAS_BIND_FUN(B::spawn_figure)>(module, lib, "spawn_figure", {"type", "tile"});
    add_figure_cheat<DAS_BIND_FUN(B::sink)>(module, lib, "sink", {"f"});
    add_figure_cheat<DAS_BIND_FUN(B::set_faction)>(module, lib, "set_faction", {"f", "faction"});
    add_figure_cheat<DAS_BIND_FUN(B::start_enemy)>(module, lib, "start_enemy", {"f"});
    add_cheat<DAS_BIND_FUN(B::enemy_transport_type)>(module, lib, "enemy_transport_type", {"enemy"});
    add_cheat<DAS_BIND_FUN(B::enemy_warship_type)>(module, lib, "enemy_warship_type", {"enemy"});
    add_cheat<DAS_BIND_FUN(B::start_invasion)>(module, lib, "start_invasion",
      {"enemy", "size", "x", "y", "want_destroy", "via_sea"});
    add_cheat<DAS_BIND_FUN(B::launch_invasion)>(module, lib, "launch_invasion",
      {"enemy", "size", "want_destroy", "message"});
    add_cheat<DAS_BIND_FUN(B::run_event)>(module, lib, "run_scenario_event", {"tag"});

    add_cheat<DAS_BIND_FUN(B::besiege)>(module, lib, "besiege", {"city"});
    add_cheat<DAS_BIND_FUN(B::lift_siege)>(module, lib, "lift_siege", {"city"});
    add_cheat<DAS_BIND_FUN(B::lift_all_sieges)>(module, lib, "lift_all_sieges");
    add_cheat<DAS_BIND_FUN(B::clear_empire_traders)>(module, lib, "clear_empire_traders");
    add_cheat<DAS_BIND_FUN(B::send_empire_trader)>(module, lib, "send_empire_trader", {"city"});
    add_cheat<DAS_BIND_FUN(B::update_empire_traders)>(module, lib, "update_empire_traders");
    addConstant(module, "MAX_EMPIRE_CITIES", (int32_t)empire_t::MAX_CITIES);
}

static void das_bind_engine_cheats(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_cheat_bindings;

    add_cheat<DAS_BIND_FUN(B::memory_total)>(module, lib, "memory_total");
    add_cheat<DAS_BIND_FUN(B::memory_of_packs)>(module, lib, "memory_of_packs");
    add_cheat<DAS_BIND_FUN(B::memory_pack_textures)>(module, lib, "memory_pack_textures");
    add_cheat<DAS_BIND_FUN(B::log_memory)>(module, lib, "log_memory");
    add_cheat<DAS_BIND_FUN(B::trace_allocations)>(module, lib, "trace_allocations", {"on"});
    add_cheat<DAS_BIND_FUN(B::request_script_reload)>(module, lib, "request_script_reload");
    add_cheat<DAS_BIND_FUN(B::save_all_features)>(module, lib, "save_all_features");
    add_cheat<DAS_BIND_FUN(B::save_map_file)>(module, lib, "save_map_file", {"file"});
    add_cheat<DAS_BIND_FUN(B::game_is_running)>(module, lib, "game_is_running");
    add_cheat<DAS_BIND_FUN(B::play_track)>(module, lib, "play_track", {"name"});

    add_cheat<DAS_BIND_FUN(B::enable_governor_journal)>(module, lib, "enable_governor_journal", {"on"});
    add_cheat<DAS_BIND_FUN(B::flush_governor_journal)>(module, lib, "flush_governor_journal");
    add_cheat<DAS_BIND_FUN(B::governor_journal_enabled)>(module, lib, "governor_journal_enabled");
    add_cheat<DAS_BIND_FUN(B::governor_journal_open)>(module, lib, "governor_journal_open");
    add_cheat<DAS_BIND_FUN(B::has_reference)>(module, lib, "has_reference", {"mission"});
    add_cheat<DAS_BIND_FUN(B::start_reference)>(module, lib, "start_reference", {"mission"});
    add_cheat<DAS_BIND_FUN(B::stop_reference)>(module, lib, "stop_reference");

    add_cheat<DAS_BIND_FUN(B::atlas_enable)>(module, lib, "atlas_enable", {"size"});
    add_cheat<DAS_BIND_FUN(B::atlas_disable)>(module, lib, "atlas_disable");
    add_cheat<DAS_BIND_FUN(B::atlas_reset)>(module, lib, "atlas_reset");
    add_cheat<DAS_BIND_FUN(B::atlas_render)>(module, lib, "atlas_render", {"on"});
    add_cheat<DAS_BIND_FUN(B::atlas_preview)>(module, lib, "atlas_preview", {"on"});
    add_cheat<DAS_BIND_FUN(B::atlas_linear)>(module, lib, "atlas_linear", {"on"});
    add_cheat<DAS_BIND_FUN(B::atlas_log_stats)>(module, lib, "atlas_log_stats");
    add_cheat<DAS_BIND_FUN(B::atlas_dump)>(module, lib, "atlas_dump", {"file"});
    add_cheat_ref<DAS_BIND_FUN(B::imgui_debug_windows)>(module, lib, "imgui_debug_windows");

    add_cheat_ref<DAS_BIND_FUN(B::house_update_delay)>(module, lib, "house_update_delay");
    add_cheat_ref<DAS_BIND_FUN(B::ostriches_allowed)>(module, lib, "ostriches_allowed");
    add_cheat_ref<DAS_BIND_FUN(B::figure_follow_refresh_ms)>(module, lib, "figure_follow_refresh_ms");
    add_cheat_ref<DAS_BIND_FUN(B::figure_follow_size)>(module, lib, "figure_follow_size");
    add_cheat_ref<DAS_BIND_FUN(B::figure_follow_offset_x)>(module, lib, "figure_follow_offset_x");
    add_cheat_ref<DAS_BIND_FUN(B::figure_follow_offset_y)>(module, lib, "figure_follow_offset_y");
    add_cheat_ref<DAS_BIND_FUN(B::thumbnail_offset_x)>(module, lib, "figure_thumbnail_offset_x");
    add_cheat_ref<DAS_BIND_FUN(B::thumbnail_offset_y)>(module, lib, "figure_thumbnail_offset_y");
    add_cheat_ref<DAS_BIND_FUN(B::figure_search_radius)>(module, lib, "figure_search_radius");
    add_cheat<DAS_BIND_FUN(B::debug_render_mode)>(module, lib, "debug_render_mode");
    add_cheat<DAS_BIND_FUN(B::set_debug_render_mode)>(module, lib, "set_debug_render_mode", {"mode"});
    add_cheat<DAS_BIND_FUN(B::debug_building)>(module, lib, "debug_building");
    add_cheat<DAS_BIND_FUN(B::set_debug_building)>(module, lib, "set_debug_building", {"id"});
}

void das_bind_cheats(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    module.addAnnotation(new GodStateAnnotation(lib));
    module.addAnnotation(new FloodsAnnotation(lib));
    module.addAnnotation(new ImguiWindowsAnnotation(lib));
    das_bind_city_cheats(module, lib);
    das_bind_army_cheats(module, lib);
    das_bind_engine_cheats(module, lib);
}
