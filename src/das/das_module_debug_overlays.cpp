#include "daScript/daScript.h"

#include "building/construction/build_planner.h"
#include "city/city_labor.h"
#include "city/labor_category.h"
#include "core/bstring.h"
#include "core/color.h"
#include "das/das_types.h"
#include "graphics/font.h"
#include "graphics/image.h"
#include "graphics/painter.h"
#include "graphics/text.h"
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
    addConstant(module, "COLOR_MASK_RED", (uint32_t)COLOR_MASK_RED);
    addConstant(module, "COLOR_MASK_GREEN", (uint32_t)COLOR_MASK_GREEN);
    addConstant(module, "COLOR_MASK_GREEN_10", (uint32_t)COLOR_MASK_GREEN_10);
    addConstant(module, "COLOR_MASK_BLUE", (uint32_t)COLOR_MASK_BLUE);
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
    addExtern<DAS_BIND_FUN(B::each_visible_tile)>(module, lib, "each_visible_tile", draw, "B::each_visible_tile")
      ->args({"block", "context", "at"});
}
