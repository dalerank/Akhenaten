#include "graphics/view/view.h"
#include "graphics/view/zoom.h"
#include "graphics/image.h"
#include "graphics/painter.h"
#include "core/hvector.h"
#include "core/profiler.h"
#include "grid/point.h"
#include "js/js_game.h"

void __camera_rotate_left() { g_camera.rotate_left(); }
ANK_FUNCTION(__camera_rotate_left);

void __camera_rotate_right() { g_camera.rotate_right(); }
ANK_FUNCTION(__camera_rotate_right);

void __camera_rotate_north() { g_camera.rotate_north(); }
ANK_FUNCTION(__camera_rotate_north);

ANK_GLOBAL_OBJECT(g_camera, __camera,
    camera_position,
    camera_mappoint,
    camera_pixel_offset_internal,
    camera_max_tile,
    camera_max_pixel_offset,
    scroll_min_screentile,
    view_center,
    offset,
    size_pixels,
    size_tiles,
    viewport_tiles,
    mouse_viewport,
    mouse_camera_coord,
    mouse_camera_offset,
    mouse_grid_offset,
    mouse_terrain_type,
    mouse_tile_pixel,
    orientation
);

void __camera_go_to_bookmark_tile(tile2i tile) {
    if (!tile.valid()) {
        return;
    }
    vec2i screen = g_camera.tile_to_screen(tile);
    g_camera.go_to_screen_tile(screen, true);
}
ANK_FUNCTION_1(__camera_go_to_bookmark_tile)

vec2i __camera_scroll_min() {
    return g_camera.get_scrollable_pixel_limits().min;
}
ANK_FUNCTION(__camera_scroll_min);

vec2i __camera_scroll_max() {
    return g_camera.get_scrollable_pixel_limits().max;
}
ANK_FUNCTION(__camera_scroll_max);

float __zoom_percentage() {
    return g_zoom.get_percentage();
}
ANK_FUNCTION(__zoom_percentage);

void __zoom_set(float percentage) {
    g_zoom.set_scale(percentage);
}
ANK_FUNCTION_1(__zoom_set);

float __zoom_scale() {
    return g_zoom.get_scale();
}
ANK_FUNCTION(__zoom_scale);

float __zoom_target() {
    return g_zoom.ftarget();
}
ANK_FUNCTION(__zoom_target);

float __zoom_delta() {
    return g_zoom.fdelta();
}
ANK_FUNCTION(__zoom_delta);

vec2i __pixel_to_screentile(vec2i pixel) {
    return g_camera.pixel_to_screentile(pixel);
}
ANK_FUNCTION_1(__pixel_to_screentile);

tile2i __screen_to_tile(vec2i screen) {
    return g_camera.screen_to_tile(screen);
}
ANK_FUNCTION_1(__screen_to_tile);

vec2i __camera_tile_to_screen(vec2i tile) {
    return g_camera.tile_to_screen(tile2i(tile.x, tile.y));
}
ANK_FUNCTION_1(__camera_tile_to_screen);

hvector<vec2i, 256> __camera_tile_range_pixels(tile2i tile, int size, int radius) {
    hvector<vec2i, 256> pixels;
    painter ctx = make_painter();
    g_camera.foreach_tile_in_range(ctx, tile.grid_offset(), size, radius,
        [&pixels](vec2i, tile2i point, painter &) {
            pixels.push_back(g_camera.lookup_tile_to_pixel(point));
        });

    return pixels;
}
ANK_FUNCTION_3(__camera_tile_range_pixels);
