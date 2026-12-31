#include "daScript/daScript.h"

#include "building/construction/build_planner.h"
#include "city/city_labor.h"
#include "city/labor_category.h"
#include "core/bstring.h"
#include "core/color.h"
#include "das/das_types.h"
#include "dev/debug.h"
#include "figure/route.h"
#include "figuretype/figure_enemy_archer.h"
#include "figuretype/figure_enemy_fast_sword.h"
#include "graphics/font.h"
#include "graphics/image.h"
#include "graphics/painter.h"
#include "graphics/render_queue.h"
#include "graphics/text.h"
#include "graphics/view/view.h"
#include "graphics/view/zoom.h"
#include "grid/grid.h"
#include "grid/moisture.h"
#include "grid/terrain.h"
#include "scenario/scenario_invasion.h"

DAS_BASE_BIND_ENUM_FACTORY(e_font, "Font")
DAS_BASE_BIND_ENUM_CAST(e_font, "Font")
DAS_BASE_BIND_ENUM_FACTORY(e_grid_id, "GridId")
DAS_BASE_BIND_ENUM_CAST(e_grid_id, "GridId")
DAS_BASE_BIND_ENUM_FACTORY(e_labor_category, "LaborCategory")
DAS_BASE_BIND_ENUM_CAST(e_labor_category, "LaborCategory")

namespace {

    struct das_debug_overlay_bindings {
        static int32_t grid_value(const tile2i& tile, e_grid_id grid) { return grids().get(grid).get(tile); }
        static int32_t grass_level(const tile2i& tile) { return map_grasslevel_get(tile.grid_offset()); }
        static int32_t image_top_height(int32_t image) { return image_get(image)->isometric_top_height; }
        static int32_t invasion_point(const tile2i& tile) { return map_invasion_point(tile); }

        static e_labor_category labor_category(const building& b) { return (e_labor_category)b.labor_category; }
        static e_labor_category expected_labor_category(const building& b) {
            return category_for_building(const_cast<building*>(&b));
        }

        static void draw_number(int32_t value, das::int2 at, e_font font, uint32_t color) {
            painter ctx = make_painter();
            text_draw(ctx, (const uint8_t*)bstring32(value).c_str(), at.x, at.y, font, color);
        }
        static void draw_text(const char* text, das::int2 at, e_font font, uint32_t color, float scale) {
            painter ctx = make_painter();
            text_draw(ctx, (const uint8_t*)(text ? text : ""), at.x, at.y, font, color, scale);
        }
        static void draw_image(int32_t image, das::int2 at, uint32_t mask) {
            painter ctx = make_painter();
            ctx.img_generic(image, {at.x, at.y}, mask);
        }
        static void draw_ghost(int32_t image, das::int2 at, uint32_t mask) {
            painter ctx = make_painter();
            ghost_draw::draw_building_ghost(ctx, image, {at.x, at.y}, mask);
        }
        static void draw_tile(int32_t image, das::int2 at, uint32_t mask, bool whole) {
            painter ctx = make_painter();
            auto& command
              = render_queue().push(ctx, whole ? render_command_t::ert_drawtile_full : render_command_t::ert_drawtile);
            command.image_id = image;
            command.pixel = {at.x, at.y};
            command.mask = mask;
            command.set_location(SOURCE_LOCATION);
        }
        static void draw_tile_box(das::int2 at, uint32_t fill, uint32_t border) {
            debug_draw_tile_box(at.x, at.y, fill, border);
        }
        static void draw_debug_rect(das::int2 at, das::int2 size, uint32_t color) {
            debug_draw_rect_with_contour(at.x, at.y, size.x, size.y, color);
        }
        static void draw_debug_crosshair(das::int2 at) { debug_draw_crosshair(at.x, at.y); }
        static float view_scale() { return camera_zoom().get_scale(); }

        static void add_debug_line(figure& f, const char* line) { f.debug_lines().emplace_back() = line ? line : ""; }
        static das::int2 figure_pixel(const figure& f) {
            const vec2i at = const_cast<figure&>(f).adjust_pixel_offset(camera().lookup_tile_to_pixel(f.tile));
            return das::int2(at.x, at.y);
        }
        static bool is_dead(const figure& f) { return const_cast<figure&>(f).is_dead(); }
        static bool is_enemy_archer(const figure& f) { return const_cast<figure&>(f).dcast<figure_enemy_archer>(); }
        static bool is_fast_sword(const figure& f) { return const_cast<figure&>(f).dcast<figure_enemy_fast_sword>(); }
        static tile2i last_target(const figure& f) {
            auto* archer = const_cast<figure&>(f).dcast<figure_enemy_archer>();
            return archer ? archer->runtime_data().last_target : tile2i::invalid;
        }
        static int32_t figure_slot(const building& b, const figure& f) {
            return const_cast<building&>(b).get_figure_slot(const_cast<figure*>(&f));
        }
        static int32_t route_direction(int32_t path_id, int32_t index) {
            return figure_route_get_direction(path_id, index);
        }

        static void each_visible_tile(const das::TBlock<void, const tile2i, das::int2>& block, das::Context* das_ctx,
          das::LineInfoArg* at) {
            painter ctx = make_painter();
            ctx.view->foreach_valid_map_tile(ctx, [&](vec2i pixel, tile2i tile, painter&) {
                das::das_invoke<void>::invoke<const tile2i&, das::int2>(das_ctx, at, block, tile,
                  das::int2(pixel.x, pixel.y));
            });
        }
    };

} // namespace

void das_bind_debug_overlays(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_debug_overlay_bindings;
    const auto read = SideEffects::accessExternal;
    const auto draw = SideEffects::modifyExternal;

    addConstant(module, "COLOR_GREEN", (uint32_t)COLOR_GREEN);
    addConstant(module, "COLOR_WHITE", (uint32_t)COLOR_WHITE);
    addConstant(module, "COLOR_BLUE", (uint32_t)COLOR_BLUE);
    addConstant(module, "COLOR_FONT_ORANGE_LIGHT", (uint32_t)COLOR_FONT_ORANGE_LIGHT);
    addConstant(module, "COLOR_FONT_YELLOW", (uint32_t)COLOR_FONT_YELLOW);
    addConstant(module, "COLOR_MASK_AMBER", (uint32_t)COLOR_MASK_AMBER);
    addConstant(module, "COLOR_MASK_RED", (uint32_t)COLOR_MASK_RED);
    addConstant(module, "COLOR_MASK_GREEN", (uint32_t)COLOR_MASK_GREEN);
    addConstant(module, "COLOR_MASK_GREEN_10", (uint32_t)COLOR_MASK_GREEN_10);
    addConstant(module, "COLOR_MASK_BLUE", (uint32_t)COLOR_MASK_BLUE);
    addConstant(module, "COLOR_NULL", (uint32_t)COLOR_NULL);
    addConstant(module, "FIGURE_DRAW_OVERLAY", (int32_t)e_figure_draw_overlay);
    addConstant(module, "FIGURE_DRAW_ROUTING", (int32_t)e_figure_draw_routing);
    addConstant(module, "FIGURE_DRAW_CARRY", (int32_t)e_figure_draw_carry);
    addConstant(module, "FIGURE_DRAW_BUILDING", (int32_t)e_figure_draw_building);
    addConstant(module, "FIGURE_DRAW_CROSS_COUNTRY", (int32_t)e_figure_cross_country_move);
    addConstant(module, "DIR_FIGURE_NONE", (int32_t)DIR_FIGURE_NONE);
    addConstant(module, "DIR_FIGURE_REROUTE", (int32_t)DIR_FIGURE_REROUTE);
    addConstant(module, "DIR_FIGURE_CAN_NOT_REACH", (int32_t)DIR_FIGURE_CAN_NOT_REACH);
    addConstant(module, "MOISTURE_GRASS", (int32_t)MOISTURE_GRASS);
    addConstant(module, "MOISTURE_TRANSITION", (int32_t)MOISTURE_TRANSITION);
    addConstant(module, "MOISTURE_SHORE_TALLGRASS", (int32_t)MOISTURE_SHORE_TALLGRASS);
    addConstant(module, "TERRAIN_SUBMERGED_ROAD", (int32_t)TERRAIN_SUBMERGED_ROAD);
    addConstant(module, "TERRAIN_SHORE", (int32_t)TERRAIN_SHORE);

    addExtern<DAS_BIND_FUN(B::grid_value)>(module, lib, "grid_value", read, "B::grid_value")->args({"tile", "grid"});
    addExtern<DAS_BIND_FUN(B::grass_level)>(module, lib, "grass_level", read, "B::grass_level")->args({"tile"});
    addExtern<DAS_BIND_FUN(B::image_top_height)>(module, lib, "image_top_height", read, "B::image_top_height")
      ->args({"image"});
    addExtern<DAS_BIND_FUN(B::invasion_point)>(module, lib, "invasion_point", read, "B::invasion_point")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::labor_category)>(module, lib, ".`labor_category", read, "B::labor_category")->args({"b"});
    addExtern<DAS_BIND_FUN(B::expected_labor_category)>(module, lib, ".`expected_labor_category", read,
      "B::expected_labor_category")
      ->args({"b"});

    addExtern<DAS_BIND_FUN(B::draw_number)>(module, lib, "draw_map_number", draw, "B::draw_number")
      ->args({"value", "at", "font", "color"});
    addExtern<DAS_BIND_FUN(B::draw_text)>(module, lib, "draw_map_text", draw, "B::draw_text")
      ->args({"text", "at", "font", "color", "scale"})
      ->arg_init(4, new ExprConstFloat(1.f));
    addExtern<DAS_BIND_FUN(B::draw_image)>(module, lib, "draw_map_image", draw, "B::draw_image")
      ->args({"image", "at", "mask"});
    addExtern<DAS_BIND_FUN(B::draw_ghost)>(module, lib, "draw_map_ghost", draw, "B::draw_ghost")
      ->args({"image", "at", "mask"});
    addExtern<DAS_BIND_FUN(B::draw_tile)>(module, lib, "draw_map_tile", draw, "B::draw_tile")
      ->args({"image", "at", "mask", "whole"});
    addExtern<DAS_BIND_FUN(B::draw_tile_box)>(module, lib, "draw_tile_box", draw, "B::draw_tile_box")
      ->args({"at", "fill", "border"});
    addExtern<DAS_BIND_FUN(B::draw_debug_rect)>(module, lib, "draw_debug_rect", draw, "B::draw_debug_rect")
      ->args({"at", "size", "color"});
    addExtern<DAS_BIND_FUN(B::draw_debug_crosshair)>(module, lib, "draw_debug_crosshair", draw,
      "B::draw_debug_crosshair")
      ->args({"at"});
    addExtern<DAS_BIND_FUN(B::view_scale)>(module, lib, "view_scale", read, "B::view_scale");

    addExtern<DAS_BIND_FUN(B::add_debug_line)>(module, lib, "add_debug_line", SideEffects::modifyArgumentAndExternal,
      "B::add_debug_line")
      ->args({"f", "line"});
    addExtern<DAS_BIND_FUN(B::figure_pixel)>(module, lib, ".`pixel", read, "B::figure_pixel")->args({"f"});
    addExtern<DAS_BIND_FUN(B::is_dead)>(module, lib, ".`is_dead", read, "B::is_dead")->args({"f"});
    addExtern<DAS_BIND_FUN(B::is_enemy_archer)>(module, lib, ".`is_enemy_archer", read, "B::is_enemy_archer")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::is_fast_sword)>(module, lib, ".`is_fast_sword", read, "B::is_fast_sword")->args({"f"});
    addExtern<DAS_BIND_FUN(B::last_target), SimNode_ExtFuncCallAndCopyOrMove>(module, lib, ".`last_target", read,
      "B::last_target")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::figure_slot)>(module, lib, "figure_slot", read, "B::figure_slot")->args({"b", "f"});
    addExtern<DAS_BIND_FUN(B::route_direction)>(module, lib, "route_direction", read, "B::route_direction")
      ->args({"path_id", "index"});
    addExtern<DAS_BIND_FUN(B::each_visible_tile)>(module, lib, "each_visible_tile", draw, "B::each_visible_tile")
      ->args({"block", "context", "at"});
}
