#include "graphics/view/view.h"
#include "graphics/view/zoom.h"
#include "graphics/image.h"
#include "graphics/painter.h"
#include "core/profiler.h"
#include "core/point.h"
#include "core/script_native.h"

void __camera_rotate_left() {
    camera().rotate_left();
}
ANK_FUNCTION(__camera_rotate_left);

void __camera_rotate_right() {
    camera().rotate_right();
}
ANK_FUNCTION(__camera_rotate_right);

void __camera_rotate_north() {
    camera().rotate_north();
}
ANK_FUNCTION(__camera_rotate_north);

ANK_GLOBAL_OBJECT(camera(), __camera, camera_position, offset, size_pixels, orientation);

void __camera_go_to_bookmark_tile(tile2i tile) {
    if (!tile.valid()) {
        return;
    }
    vec2i screen = camera().tile_to_screen(tile);
    camera().go_to_screen_tile(screen, true);
}
ANK_FUNCTION(__camera_go_to_bookmark_tile)

vec2i __camera_scroll_min() {
    return camera().get_scrollable_pixel_limits().min;
}
ANK_FUNCTION(__camera_scroll_min);

vec2i __camera_scroll_max() {
    return camera().get_scrollable_pixel_limits().max;
}
ANK_FUNCTION(__camera_scroll_max);

float __zoom_percentage() {
    return camera_zoom().get_percentage();
}
ANK_FUNCTION(__zoom_percentage);

void __zoom_set(float percentage) {
    camera_zoom().set_scale(percentage);
}
ANK_FUNCTION(__zoom_set);

float __zoom_scale() {
    return camera_zoom().get_scale();
}
ANK_FUNCTION(__zoom_scale);

float __zoom_target() {
    return camera_zoom().ftarget();
}
ANK_FUNCTION(__zoom_target);

float __zoom_delta() {
    return camera_zoom().fdelta();
}
ANK_FUNCTION(__zoom_delta);

vec2i __pixel_to_screentile(vec2i pixel) {
    return camera().pixel_to_screentile(pixel);
}
ANK_FUNCTION(__pixel_to_screentile);

tile2i __screen_to_tile(vec2i screen) {
    return camera().screen_to_tile(screen);
}
ANK_FUNCTION(__screen_to_tile);

vec2i __camera_tile_to_screen(vec2i tile) {
    return camera().tile_to_screen(tile2i(tile.x, tile.y));
}
ANK_FUNCTION(__camera_tile_to_screen);

void __city_camera_go_to(tile2i tile) {
    camera().go_to_mappoint(tile);
}
ANK_FUNCTION(__city_camera_go_to)
