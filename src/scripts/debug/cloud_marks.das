module cloud_marks

require engine_natives
require game/look/clouds

let SCREEN_MARGIN = 64
let ROW_STEP = 10
let VALUE_INDENT = 40

function show_field(var at : int2&; name : string; value : int) {
    draw_map_text(name, at, Font.small_outlined, COLOR_GREEN)
    draw_map_number(value, at + int2(VALUE_INDENT, 0), Font.small_outlined, COLOR_GREEN)
    at.y += ROW_STEP
}

function is_on_screen(cloud : Cloud; view : int2) : bool {
    let first = cloud.drawn_at
    let last = first + int2(cloud.side)
    return last.x >= -SCREEN_MARGIN && last.y >= -SCREEN_MARGIN && first.x <= view.x && first.y <= view.y
}

[debug_overlay]
function clouds() {
    let sky & = unsafe(*cloud_sky())
    let places & = unsafe(*cloud_places())
    let zoom = zoom_scale()
    let view = int2(float2(camera_view_rect().zw) / zoom) + int2(SCREEN_MARGIN)
    for (cloud, place, index in sky.clouds, places.places, range(MAX_CLOUDS)) {
        if (cloud.status != CloudStatus.moving || !cloud.is_on_screen(view)) {
            continue
        }
        let corner = int2(float2(cloud.drawn_at) * zoom)
        draw_debug_rect(corner, max(int2(float2(sky.picture_size()) * cloud.scale * zoom), int2(1)), COLOR_GREEN)
        draw_debug_crosshair(corner)

        var at = cloud.drawn_at
        at.show_field("C", index)
        draw_map_text("moving", at, Font.small_outlined, COLOR_GREEN)
        at.y += ROW_STEP
        at.show_field("px", place.x)
        at.show_field("py", place.y)
        at.show_field("rx", cloud.drawn_at.x)
        at.show_field("ry", cloud.drawn_at.y)
        at.show_field("ang", cloud.angle)
        at.show_field("side", cloud.side)
    }
}
