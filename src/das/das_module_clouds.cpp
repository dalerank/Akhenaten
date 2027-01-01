#include "daScript/daScript.h"

#include "core/log.h"
#include "core/system_time.h"
#include "das/das_types.h"
#include "graphics/img_flags.h"
#include "graphics/painter.h"
#include "graphics/render_device.h"
#include "graphics/view/zoom.h"

namespace {

    struct das_cloud_bindings {
        static inline texture_handle texture;

        static void create_texture(das::int2 size) {
            g_render.create_custom_texture(CUSTOM_IMAGE_CLOUDS, size.x, size.y);
            texture = g_render.get_custom_texture(CUSTOM_IMAGE_CLOUDS);
        }
        static bool has_texture() { return g_render.has_custom_texture(CUSTOM_IMAGE_CLOUDS); }

        static void update_texture(das::int2 at, das::int2 size, const das::TArray<uint32_t>& pixels) {
            if (at.x < 0 || at.y < 0 || size.x <= 0 || size.y <= 0 || (uint64_t)size.x * size.y > pixels.size) {
                logs::error("[das] %u pixels are not a cloud of %d x %d at %d, %d", pixels.size, size.x, size.y, at.x,
                  at.y);
                return;
            }
            g_render.update_custom_texture_from(CUSTOM_IMAGE_CLOUDS, (const color*)pixels.data, at.x, at.y, size.x,
              size.y);
        }

        static void draw_shadow(das::int2 from, das::int2 size, das::int2 at, das::float2 scale, float angle) {
            painter ctx = make_painter();
            set_render_scale(ctx, camera_zoom().get_scale());
            ctx.draw(sprite_request{texture, {from.x, from.y}, {size.x, size.y}, {at.x, at.y}, scale.x, scale.y,
              COLOR_MASK_NONE, angle, ImgFlag_Alpha | ImgFlag_Linear});
        }
    };

} // namespace

void das_bind_clouds(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_cloud_bindings;
    const auto read = SideEffects::accessExternal;
    const auto draw = SideEffects::modifyExternal;

    addExtern<DAS_BIND_FUN(time_get_millis)>(module, lib, "frame_millis", read, "time_get_millis");
    addExtern<DAS_BIND_FUN(B::create_texture)>(module, lib, "create_cloud_texture", draw, "B::create_texture")
      ->args({"size"});
    addExtern<DAS_BIND_FUN(B::has_texture)>(module, lib, "has_cloud_texture", read, "B::has_texture");
    addExtern<DAS_BIND_FUN(B::update_texture)>(module, lib, "update_cloud_texture", draw, "B::update_texture")
      ->args({"at", "size", "pixels"});
    addExtern<DAS_BIND_FUN(B::draw_shadow)>(module, lib, "draw_cloud_shadow", draw, "B::draw_shadow")
      ->args({"from", "size", "at", "scale", "angle"});
}
