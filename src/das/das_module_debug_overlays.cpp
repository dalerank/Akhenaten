#include "daScript/daScript.h"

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

DAS_BASE_BIND_ENUM_FACTORY(e_font, "Font")
DAS_BASE_BIND_ENUM_CAST(e_font, "Font")
DAS_BASE_BIND_ENUM_FACTORY(e_grid_id, "GridId")
DAS_BASE_BIND_ENUM_CAST(e_grid_id, "GridId")

namespace {

    struct das_debug_overlay_bindings {
        static int32_t grid_value(const tile2i& tile, e_grid_id grid) { return grids().get(grid).get(tile); }
        static int32_t grass_level(const tile2i& tile) { return map_grasslevel_get(tile.grid_offset()); }
        static int32_t image_top_height(int32_t image) { return image_get(image)->isometric_top_height; }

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
    addConstant(module, "MOISTURE_GRASS", (int32_t)MOISTURE_GRASS);
    addConstant(module, "MOISTURE_TRANSITION", (int32_t)MOISTURE_TRANSITION);
    addConstant(module, "MOISTURE_SHORE_TALLGRASS", (int32_t)MOISTURE_SHORE_TALLGRASS);
    addConstant(module, "TERRAIN_SUBMERGED_ROAD", (int32_t)TERRAIN_SUBMERGED_ROAD);
    addConstant(module, "TERRAIN_SHORE", (int32_t)TERRAIN_SHORE);

    addExtern<DAS_BIND_FUN(B::grid_value)>(module, lib, "grid_value", read, "B::grid_value")->args({"tile", "grid"});
    addExtern<DAS_BIND_FUN(B::grass_level)>(module, lib, "grass_level", read, "B::grass_level")->args({"tile"});
    addExtern<DAS_BIND_FUN(B::image_top_height)>(module, lib, "image_top_height", read, "B::image_top_height")
      ->args({"image"});

    addExtern<DAS_BIND_FUN(B::draw_number)>(module, lib, "draw_map_number", draw, "B::draw_number")
      ->args({"value", "at", "font", "color"});
    addExtern<DAS_BIND_FUN(B::draw_text)>(module, lib, "draw_map_text", draw, "B::draw_text")
      ->args({"text", "at", "font", "color", "scale"})
      ->arg_init(4, new ExprConstFloat(1.f));
    addExtern<DAS_BIND_FUN(B::draw_image)>(module, lib, "draw_map_image", draw, "B::draw_image")
      ->args({"image", "at", "mask"});
}
