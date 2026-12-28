#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building_bandstand.h"
#include "building/building_entertainment.h"
#include "building/building_impl.h"
#include "building/building_pavilion.h"
#include "building/construction/build_planner.h"
#include "building/planner_preview.h"
#include "city/buildings.h"
#include "city/city_buildings.h"
#include "city/city_figures.h"
#include "city/map_desirability.h"
#include "core/hvector.h"
#include "core/image_desc.h"
#include "core/image_groups.h"
#include "core/random.h"
#include "das/das_types.h"
#include "editor/editor.h"
#include "figure/figure.h"
#include "game/simulation_time.h"
#include "graphics/image.h"
#include "graphics/view/view.h"
#include "grid/building_tiles.h"
#include "grid/grid.h"
#include "grid/moisture.h"
#include "grid/orientation.h"
#include "grid/terrain.h"
#include "grid/water_supply.h"

using entertainment_data = building_entertainment::runtime_data_t;

MAKE_TYPE_FACTORY(building_static_params, building_static_params);
MAKE_TYPE_FACTORY(PlannerPreview, das_planner_preview);
MAKE_TYPE_FACTORY(EntertainmentData, entertainment_data);
DAS_BASE_BIND_ENUM_FACTORY(e_venue_mode_orientation, "VenueModeOrientation")
DAS_BASE_BIND_ENUM_CAST(e_venue_mode_orientation, "VenueModeOrientation")
DAS_BASE_BIND_ENUM_FACTORY(e_pack, "Pack")
DAS_BASE_BIND_ENUM_CAST(e_pack, "Pack")

namespace {

    struct das_building_bindings {
        static int32_t tile_desirability(const tile2i& tile) { return desirability().get(tile); }
        static int32_t tile_desirability_avg(const tile2i& tile, int32_t size) {
            return desirability().get_avg(tile, size);
        }
        static int32_t tile_moisture(const tile2i& tile) { return map_moisture_get(tile.grid_offset()); }

        static void tile_add_terrain_in_radius(const tile2i& tile, int32_t size, int32_t radius, int32_t terrain) {
            map_terrain_add_with_radius(tile, size, radius, terrain);
        }

        static bool building_is_fancy(const building& b) { return b.get_flag(e_building_fancy); }

        static void building_set_tiles_image(building& b, const char* key) {
            const int image = b.params().first_img(xstring(key ? key : ""));
            map_building_tiles_add(b.id, b.tile, b.params().building_size, image, TERRAIN_BUILDING);
        }

        static bool building_is_well_needed(const building& b, int32_t radius) {
            return map_water_supply_is_well_unnecessary(b.id, radius) == WELL_NECESSARY;
        }

        static int32_t building_venue_destination(building& b, e_figure_type type, e_building_type venue1,
          e_building_type venue2, e_building_type venue3) {
            return building_entertainment::find_venue(b.road_access, type, {venue1, venue2, venue3});
        }

        static void building_create_figure_to(building& b, e_figure_type type, int32_t destination, int32_t action,
          e_building_slot slot) {
            b.dcast()->create_figure_with_destination(type, building_get(destination), (e_figure_action)action, slot);
        }

        static e_building_type figure_home_type(int32_t figure_id) {
            const figure* f = figure_id > 0 ? figure_get(figure_id) : nullptr;
            const building* home = f && f->is_valid() ? building_get(f->home_building_id) : nullptr;
            return home && home->is_valid() ? home->type : BUILDING_NONE;
        }

        static entertainment_data* building_entertainment_data(const building& b) {
            auto* venue = const_cast<building&>(b).dcast_entertainment();
            return venue ? &venue->runtime_data() : nullptr;
        }

        static int32_t booth_play_roll(const building& b) {
            return (int32_t)((random_hash(simtime().absolute_day(true), b.id, RANDOM_SALT_BOOTH_PLAY) >> 1) % 10);
        }

        static const building_static_params& params_of(e_building_type type) {
            return building_static_params::get(type);
        }

        static int32_t params_first_image(const building_static_params& params, const char* key) {
            return params.first_img(xstring(key ? key : ""));
        }

        template <typename T>
        static void place_item(building_static_params& p, int32_t dir, e_building_type type, das::int2 offset,
          bool main) {
            auto& dirs = static_cast<typename T::static_params&>(p).place_dir;
            while ((int32_t)dirs.size() <= dir && !dirs.full()) {
                dirs.push_back({});
            }
            if (dir >= 0 && dir < (int32_t)dirs.size() && !dirs[dir].items.full()) {
                dirs[dir].items.push_back({type, {offset.x, offset.y}, main});
            }
        }

        static void pavilion_preview(building_static_params& p, das::int2 stand, das::int2 stand_b, das::int2 stand_e,
          das::int2 booth, int32_t stand_b_img, int32_t stand_e_img) {
            auto& dirs = static_cast<building_pavilion::static_params&>(p).preview_dir;
            if (!dirs.full()) {
                dirs.push_back({{stand.x, stand.y}, {stand_b.x, stand_b.y}, {stand_e.x, stand_e.y}, {booth.x, booth.y},
                  stand_b_img, stand_e_img});
            }
        }

        static das::int2 preview_pixel(const das_planner_preview& p) { return das::int2(p.pixel.x, p.pixel.y); }
        static tile2i preview_tile(const das_planner_preview& p) { return tile2i(p.tile.x(), p.tile.y()); }

        static void preview_init_tiles(das_planner_preview& p, int32_t x, int32_t y) { p.planner.init_tiles(x, y); }
        static das::int2 preview_pivot(const das_planner_preview& p) {
            return das::int2(p.planner.pivot.x, p.planner.pivot.y);
        }
        static void preview_set_pivot(das_planner_preview& p, das::int2 pivot) { p.planner.pivot = {pivot.x, pivot.y}; }

        static void preview_draw_ghost(das_planner_preview& p, das::int2 pixel, int32_t image) {
            if (p.ctx) {
                ghost_draw::draw_building_ghost(*p.ctx, image, {pixel.x, pixel.y});
            }
        }

        static void preview_draw_ghost_overlay(das_planner_preview& p, das::int2 pixel, int32_t image) {
            if (p.ctx) {
                ghost_draw::draw_ghost_overlay(*p.ctx, image, {pixel.x, pixel.y});
            }
        }

        static int32_t camera_orientation() { return camera().orientation; }

        static void preview_draw_ground(das_planner_preview& p, das::int2 pixel, int32_t image) {
            if (p.ctx) {
                ghost_draw::draw_ground_isometric(*p.ctx, image, {pixel.x, pixel.y}, COLOR_MASK_GREEN);
            }
        }

        static void preview_draw_ground_blocked(das_planner_preview& p, das::int2 pixel, int32_t image) {
            if (p.ctx) {
                ghost_draw::draw_ground_isometric(*p.ctx, image, {pixel.x, pixel.y}, COLOR_MASK_RED);
            }
        }

        static void preview_set_tiles(das_planner_preview& p, int32_t image, int32_t size) {
            p.planner.set_tiles_building(image, size);
        }

        template <int build_planner::* Field>
        static int32_t planner_get(const das_planner_preview& p) {
            return p.planner.*Field;
        }

        template <int build_planner::* Field>
        static void planner_set(das_planner_preview& p, int32_t value) {
            p.planner.*Field = value;
        }

        static e_building_type preview_building_type(const das_planner_preview& p) { return p.planner.build_type; }

        static int32_t pack_image(e_pack pack, int32_t id, int32_t offset) {
            return image_desc{(int16_t)pack, (int16_t)id, (int16_t)offset}.tid();
        }

        static bool image_exists(int32_t image) { return image_get(image) != nullptr; }
        static int32_t building_orientation(const building& b) { return b.orientation; }
        static void building_set_orientation(building& b, int32_t value) { b.orientation = (uint8_t)value; }

        static void building_place_tiles(building& b, int32_t image) {
            map_building_tiles_add(b.id, b.tile, b.size, image, TERRAIN_BUILDING);
        }

        static int32_t building_tick_roll(const building& b, int32_t salt, int32_t sides) {
            return (int32_t)(random_hash(simtime().absolute_tick(), b.id, (uint32_t)salt) % (uint32_t)sides);
        }

        static bool editor_active() { return editor_is_active() != 0; }
        static int32_t count_buildings(e_building_type type) { return city_building_stats().count_total(type); }

        static void draw_footprint(das_planner_preview& p, das::int2 pixel, int32_t count, color mask) {
            for (int i = 0; p.ctx && i < count; i++) {
                ghost_draw::draw_ground_tile(*p.ctx, vec2i{pixel.x, pixel.y} + VIEW_OFFSETS[i], mask);
            }
        }

        static void preview_draw_blocked(das_planner_preview& p, das::int2 pixel, int32_t count) {
            draw_footprint(p, pixel, count, COLOR_MASK_RED);
        }

        static void preview_draw_allowed(das_planner_preview& p, das::int2 pixel, int32_t count) {
            draw_footprint(p, pixel, count, COLOR_MASK_GREEN);
        }

        static void preview_draw_range(das_planner_preview& p, const tile2i& tile, int32_t size, int32_t radius) {
            if (!p.ctx) {
                return;
            }
            const int image = image_desc{PACK_TERRAIN, 21, 0}.tid();
            hvector<vec2i, 256> pixels;
            camera().foreach_tile_in_range(*p.ctx, tile.grid_offset(), size, radius,
              [&pixels](vec2i, tile2i point, painter&) { pixels.push_back(camera().lookup_tile_to_pixel(point)); });
            for (const vec2i& pixel : pixels) {
                ghost_draw::draw_overlay_tile(*p.ctx, image, pixel, COLOR_MASK_BLUE, 1.f);
            }
        }

        static int32_t venue_orientation(const tile2i& tile, e_venue_mode_orientation mode) {
            int orientation = 0;
            return map_venue_ghost_orientation(tile, mode, &orientation) ? orientation : -1;
        }
    };

} // namespace

namespace das {

    struct PlannerPreviewAnnotation : ManagedStructureAnnotation<das_planner_preview, false, false> {
        PlannerPreviewAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("PlannerPreview", ml) {
            addField<DAS_BIND_MANAGED_FIELD(allow)>("allow", "allow");
            addField<DAS_BIND_MANAGED_FIELD(variant)>("current_variant", "variant");
            addField<DAS_BIND_MANAGED_FIELD(state)>("state", "state");
            addField<DAS_BIND_MANAGED_FIELD(items)>("items", "items");
        }
    };

    struct EntertainmentDataAnnotation : ManagedStructureAnnotation<entertainment_data, false, false> {
        EntertainmentDataAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("EntertainmentData", ml) {
            addField<DAS_BIND_MANAGED_FIELD(num_shows)>("num_shows", "num_shows");
            addField<DAS_BIND_MANAGED_FIELD(juggler_visited)>("juggler_visited", "juggler_visited");
            addField<DAS_BIND_MANAGED_FIELD(musician_visited)>("musician_visited", "musician_visited");
            addField<DAS_BIND_MANAGED_FIELD(dancer_visited)>("dancer_visited", "dancer_visited");
            addField<DAS_BIND_MANAGED_FIELD(play_index)>("play_index", "play_index");
            addField<DAS_BIND_MANAGED_FIELD(conservatory_help)>("conservatory_help", "conservatory_help");
            addField<DAS_BIND_MANAGED_FIELD(spawned_entertainer_days)>("spawned_entertainer_days",
              "spawned_entertainer_days");
            addField<DAS_BIND_MANAGED_FIELD(spawned_special_figure)>("spawned_special_figure",
              "spawned_special_figure");
            addField<DAS_BIND_MANAGED_FIELD(months_until_square_send)>("months_until_square_send",
              "months_until_square_send");
        }
    };

} // namespace das

template <int build_planner::* Field>
static void das_bind_planner_field(das::Module& module, das::ModuleLibrary& lib, const std::string& name) {
    using namespace das;
    using B = das_building_bindings;
    addExtern<DAS_BIND_FUN(B::planner_get<Field>)>(module, lib, (".`" + name).c_str(), SideEffects::accessExternal,
      "B::planner_get")
      ->args({"p"});
    addExtern<DAS_BIND_FUN(B::planner_set<Field>)>(module, lib, (".`" + name + "`clone").c_str(),
      SideEffects::modifyArgumentAndExternal, "B::planner_set")
      ->args({"p", "value"});
}

void das_bind_buildings(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_building_bindings;
    const auto read = SideEffects::accessExternal;
    const auto write = SideEffects::modifyExternal;
    const auto change = SideEffects::modifyArgumentAndExternal;

    module.addAnnotation(new PlannerPreviewAnnotation(lib));
    module.addAnnotation(new EntertainmentDataAnnotation(lib));

    addExtern<DAS_BIND_FUN(B::tile_desirability)>(module, lib, "desirability", read, "B::tile_desirability")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_desirability_avg)>(module, lib, "desirability_avg", read, "B::tile_desirability_avg")
      ->args({"tile", "size"});
    addExtern<DAS_BIND_FUN(B::tile_moisture)>(module, lib, "moisture", read, "B::tile_moisture")->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_add_terrain_in_radius)>(module, lib, "add_terrain_in_radius", write,
      "B::tile_add_terrain_in_radius")
      ->args({"tile", "size", "radius", "terrain"});
    addExtern<DAS_BIND_FUN(B::venue_orientation)>(module, lib, "venue_orientation", read, "B::venue_orientation")
      ->args({"tile", "mode"});

    addExtern<DAS_BIND_FUN(B::building_is_fancy)>(module, lib, ".`is_fancy", read, "B::building_is_fancy")->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_set_tiles_image)>(module, lib, "set_tiles_image", change,
      "B::building_set_tiles_image")
      ->args({"b", "key"});
    addExtern<DAS_BIND_FUN(B::building_is_well_needed)>(module, lib, "is_well_needed", read,
      "B::building_is_well_needed")
      ->args({"b", "radius"});
    addExtern<DAS_BIND_FUN(B::building_venue_destination)>(module, lib, "venue_destination", read,
      "B::building_venue_destination")
      ->args({"b", "type", "venue1", "venue2", "venue3"});
    addExtern<DAS_BIND_FUN(B::building_create_figure_to)>(module, lib, "create_figure_to", change,
      "B::building_create_figure_to")
      ->args({"b", "type", "destination", "action", "slot"});
    addExtern<DAS_BIND_FUN(B::figure_home_type)>(module, lib, "figure_home_type", read, "B::figure_home_type")
      ->args({"figure_id"});
    addExtern<DAS_BIND_FUN(B::building_entertainment_data)>(module, lib, "entertainment", read,
      "B::building_entertainment_data")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::booth_play_roll)>(module, lib, "booth_play_roll", read, "B::booth_play_roll")
      ->args({"b"});

    addExtern<DAS_BIND_FUN(B::params_of), SimNode_ExtFuncCallRef>(module, lib, "building_params", read, "B::params_of")
      ->args({"type"});
    addExtern<DAS_BIND_FUN(B::params_first_image)>(module, lib, "first_image", read, "B::params_first_image")
      ->args({"params", "key"});

    addExtern<DAS_BIND_FUN(B::place_item<building_bandstand>)>(module, lib, "bandstand_item",
      SideEffects::modifyArgument, "B::place_item<building_bandstand>")
      ->args({"p", "dir", "type", "offset", "main"});
    addExtern<DAS_BIND_FUN(B::place_item<building_pavilion>)>(module, lib, "pavilion_item", SideEffects::modifyArgument,
      "B::place_item<building_pavilion>")
      ->args({"p", "dir", "type", "offset", "main"});
    addExtern<DAS_BIND_FUN(B::pavilion_preview)>(module, lib, "pavilion_preview", SideEffects::modifyArgument,
      "B::pavilion_preview")
      ->args({"p", "stand", "stand_b", "stand_e", "booth", "stand_b_img", "stand_e_img"});

    addExtern<DAS_BIND_FUN(B::preview_pixel)>(module, lib, ".`pixel", SideEffects::none, "B::preview_pixel")
      ->args({"p"});
    addExtern<DAS_BIND_FUN(B::preview_tile), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, ".`tile", SideEffects::none,
      "B::preview_tile")
      ->args({"p"});
    addExtern<DAS_BIND_FUN(B::preview_pivot)>(module, lib, ".`pivot", read, "B::preview_pivot")->args({"p"});
    addExtern<DAS_BIND_FUN(B::preview_set_pivot)>(module, lib, ".`pivot`clone", change, "B::preview_set_pivot")
      ->args({"p", "value"});
    addExtern<DAS_BIND_FUN(B::preview_init_tiles)>(module, lib, "init_tiles", change, "B::preview_init_tiles")
      ->args({"p", "x", "y"});
    addExtern<DAS_BIND_FUN(B::preview_draw_ghost)>(module, lib, "draw_ghost", change, "B::preview_draw_ghost")
      ->args({"p", "pixel", "image"});
    addExtern<DAS_BIND_FUN(B::preview_draw_ghost_overlay)>(module, lib, "draw_ghost_overlay", change,
      "B::preview_draw_ghost_overlay")
      ->args({"p", "pixel", "image"});
    addExtern<DAS_BIND_FUN(B::camera_orientation)>(module, lib, "camera_orientation", read, "B::camera_orientation");
    addExtern<DAS_BIND_FUN(B::preview_draw_ground)>(module, lib, "draw_ground", change, "B::preview_draw_ground")
      ->args({"p", "pixel", "image"});
    addExtern<DAS_BIND_FUN(B::preview_draw_ground_blocked)>(module, lib, "draw_ground_blocked", change,
      "B::preview_draw_ground_blocked")
      ->args({"p", "pixel", "image"});
    addExtern<DAS_BIND_FUN(B::preview_set_tiles)>(module, lib, "set_tiles", change, "B::preview_set_tiles")
      ->args({"p", "image", "size"});
    addExtern<DAS_BIND_FUN(B::preview_building_type)>(module, lib, ".`building_type", read, "B::preview_building_type")
      ->args({"p"});
    das_bind_planner_field<&build_planner::global_rotation>(module, lib, "global_rotation");
    das_bind_planner_field<&build_planner::relative_orientation>(module, lib, "relative_orientation");
    das_bind_planner_field<&build_planner::absolute_orientation>(module, lib, "absolute_orientation");
    das_bind_planner_field<&build_planner::building_variant>(module, lib, "building_variant");
    das_bind_planner_field<&build_planner::custom_building_variant>(module, lib, "custom_variant");
    addConstant(module, "RANDOM_SALT_STATUE_OFFSET", (int32_t)RANDOM_SALT_STATUE_OFFSET);
    addConstant(module, "RESOURCES_MAX", (int32_t)RESOURCES_MAX);
    addExtern<DAS_BIND_FUN(B::pack_image)>(module, lib, "pack_image", read, "B::pack_image")
      ->args({"pack", "id", "offset"});
    addExtern<DAS_BIND_FUN(B::image_exists)>(module, lib, "image_exists", read, "B::image_exists")->args({"image"});
    addExtern<DAS_BIND_FUN(::map_view_relative_orientation)>(module, lib, "view_orientation", read,
      "::map_view_relative_orientation")
      ->args({"orientation"});
    addExtern<DAS_BIND_FUN(B::building_orientation)>(module, lib, ".`orientation", read, "B::building_orientation")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_set_orientation)>(module, lib, ".`orientation`clone",
      SideEffects::modifyArgument, "B::building_set_orientation")
      ->args({"b", "value"});
    addExtern<DAS_BIND_FUN(B::building_place_tiles)>(module, lib, "place_tiles", change, "B::building_place_tiles")
      ->args({"b", "image"});
    addExtern<DAS_BIND_FUN(B::building_tick_roll)>(module, lib, "tick_roll", read, "B::building_tick_roll")
      ->args({"b", "salt", "sides"});
    addExtern<DAS_BIND_FUN(B::editor_active)>(module, lib, "editor_is_active", read, "B::editor_active");
    addExtern<DAS_BIND_FUN(B::count_buildings)>(module, lib, "count_buildings", read, "B::count_buildings")
      ->args({"type"});
    addExtern<DAS_BIND_FUN(B::preview_draw_blocked)>(module, lib, "draw_blocked", change, "B::preview_draw_blocked")
      ->args({"p", "pixel", "count"});
    addExtern<DAS_BIND_FUN(B::preview_draw_allowed)>(module, lib, "draw_allowed", change, "B::preview_draw_allowed")
      ->args({"p", "pixel", "count"});
    addExtern<DAS_BIND_FUN(B::preview_draw_range)>(module, lib, "draw_range", change, "B::preview_draw_range")
      ->args({"p", "tile", "size", "radius"});
}
