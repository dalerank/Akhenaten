module clouds

require engine_natives
require game/city/saved_state

let MAX_CLOUDS = 16
let NOWHERE = int2(0)
let FULL_ANGLE = 360
let FULL_TURN = 2.0lf * double(PI)
let FRAME_MS = 16.67lf
let FULL_SPEED = 100
let LEAST_SPREAD = 0.15
let SPREAD_RANGE = 0.2
let SCALE_DIVISOR = 1.5lf
let SIDES_ABOVE = 2
let SIDES_BEHIND = 3
let ALPHA_SHIFT = 24u
let OPAQUE = 255
let FADE_SHIFT = 4
let STRENGTH_SHIFT = 8
let RANDOM_FACTOR = 48271ul
let RANDOM_MODULUS = 2147483647ul

struct CloudsConfig {
    num_cloud_ellipses : int = 180
    cloud_alpha_increase : int = 16
    cloud_columns : int = 4
    cloud_rows : int = 4
    cloud_width : int = 64
    cloud_height : int = 64
    cloud_size_ratio : float = 0.05
    cloud_scale : int = 12
    cloud_min_creation_timeout : int = 200
    cloud_max_creation_timeout : int = 2400
    pause_min_frames : int = 2
}

enum CloudStatus {
    inactive
    created
    moving
}

struct Cloud {
    status : CloudStatus
    side : int
    angle : int
    scale : float2
    drawn_at : int2
    rest_x : double
    rest_y : double
}

struct Sky {
    config : CloudsConfig = CloudsConfig()
    count : int
    clouds : Cloud[MAX_CLOUDS]
    random : uint
    movement_timeout : int
    pause_frames : int
    moved_at : uint
}

struct CloudPlaces {
    count : int = MAX_CLOUDS
    places : int2[MAX_CLOUDS]
}

struct CloudView {
    offset : int2
    size : int2
}

struct CloudEllipse {
    center : int2
    size : int2
}

[on_load]
function load_clouds() {
    add_saved_state("clouds", type<CloudPlaces>)
    add_kept_state("clouds", type<Sky>)
    cloud_sky().config = CloudsConfig()
    clouds_reset()
}

function cloud_sky() : Sky? {
    return kept_state("clouds", type<Sky>)
}

function cloud_places() : CloudPlaces? {
    return saved_state("clouds", type<CloudPlaces>)
}

function clouds_reset() {
    var sky & = unsafe(*cloud_sky())
    let config & = unsafe(sky.config)
    let page = int2(config.cloud_columns, config.cloud_rows)
    create_cloud_texture(page * sky.picture_size())
    sky.count = min(page.x * page.y, MAX_CLOUDS)
    for (cloud in sky.clouds) {
        cloud = Cloud()
    }
    var places & = unsafe(*cloud_places())
    places = CloudPlaces()
}

function picture_size(sky : Sky) : int2 {
    return int2(sky.config.cloud_width, sky.config.cloud_height)
}

function next_random(var sky : Sky) : uint {
    sky.random = uint(uint64(sky.random) * RANDOM_FACTOR % RANDOM_MODULUS)
    return sky.random
}

function random_between(var sky : Sky; least, limit : int) : int {
    return limit > least ? least + int(sky.next_random() % uint(limit - least)) : least
}

function random_from(var sky : Sky; least, spread : int) : int {
    return least + sky.random_between(0, spread)
}

function random_fraction(var sky : Sky) : double {
    return double(sky.next_random() - 1u) / double(RANDOM_MODULUS - 2ul)
}

function random_offset(var sky : Sky; middle, spread : int; direction : double) : int {
    return int(double(float(middle) / 2.0) + sky.random_fraction() * double(spread) * direction)
}

function random_size(var sky : Sky; largest : float) : int {
    return sky.random_from(int(largest / 2.0), int(largest))
}

function random_ellipse(var sky : Sky; spread : int2) : CloudEllipse {
    let picture = sky.picture_size()
    let largest = float2(picture) * sky.config.cloud_size_ratio
    let angle = sky.random_fraction() * FULL_TURN
    var ellipse = CloudEllipse()
    ellipse.center.x = sky.random_offset(picture.x, spread.x, cos(angle))
    ellipse.center.y = sky.random_offset(picture.y, spread.y, sin(angle))
    ellipse.size.x = sky.random_size(largest.x)
    ellipse.size.y = sky.random_size(largest.y)
    return ellipse
}

function is_inside(ellipse : CloudEllipse; picture : int2) : bool {
    let first = ellipse.center - ellipse.size
    let last = ellipse.center + ellipse.size
    return first.x >= 0 && first.y >= 0 && last.x < picture.x && last.y < picture.y
}

function darken(var pixels : array<uint>; pixel, strength : int) {
    let alpha = int(pixels[pixel] >> ALPHA_SHIFT)
    let added = ((strength >> (alpha >> FADE_SHIFT)) * (OPAQUE - alpha)) >> STRENGTH_SHIFT
    pixels[pixel] = uint(min(alpha + added, OPAQUE)) << ALPHA_SHIFT
}

function darken_row(var pixels : array<uint>; middle, half_width, strength : int) {
    for (x in range(-half_width, half_width + 1)) {
        pixels.darken(middle + x, strength)
    }
}

function darken_ellipse(var pixels : array<uint>; ellipse : CloudEllipse; line, strength : int) {
    let middle = ellipse.center.y * line + ellipse.center.x
    let squared = ellipse.size * ellipse.size
    var half_width = ellipse.size.x
    var narrowed = 0
    pixels.darken_row(middle, half_width, strength)
    for (y in range(1, ellipse.size.y + 1)) {
        var limit = max(half_width - narrowed + 1, 0)
        while (limit > 0 && limit * limit * squared.y + y * y * squared.x > squared.x * squared.y) {
            limit--
        }
        narrowed = half_width - limit
        half_width = limit
        pixels.darken_row(middle - y * line, half_width, strength)
        pixels.darken_row(middle + y * line, half_width, strength)
    }
}

function random_scale(var sky : Sky) : float {
    return 1.0 / float((SCALE_DIVISOR - sky.random_fraction()) / double(sky.config.cloud_scale))
}

function picture_cell(sky : Sky; index : int) : int2 {
    let columns = sky.config.cloud_columns
    return int2(index % columns, index / columns) * sky.picture_size()
}

function paint_cloud(var sky : Sky; index : int) {
    let picture = sky.picture_size()
    let spread_x = sky.random_from(int(float(picture.x) * LEAST_SPREAD), int(float(picture.x) * SPREAD_RANGE))
    let spread_y = sky.random_from(int(float(picture.y) * LEAST_SPREAD), int(float(picture.y) * SPREAD_RANGE))
    var pixels : array<uint>
    pixels.resize(picture.x * picture.y)
    for (_ in range(sky.config.num_cloud_ellipses)) {
        var ellipse = sky.random_ellipse(int2(spread_x, spread_y))
        while (!ellipse.is_inside(picture)) {
            ellipse = sky.random_ellipse(int2(spread_x, spread_y))
        }
        pixels.darken_ellipse(ellipse, picture.x, sky.config.cloud_alpha_increase)
    }
    update_cloud_texture(sky.picture_cell(index), picture, pixels)
    delete pixels

    var cloud & = unsafe(sky.clouds[index])
    cloud.scale.x = sky.random_scale()
    cloud.scale.y = sky.random_scale()
    let size = int2(float2(picture) * cloud.scale)
    cloud.side = int(sqrt(double(size.x * size.x + size.y * size.y)))
    cloud.angle = sky.random_between(0, FULL_ANGLE)
    cloud.status = CloudStatus.created
}

function overlaps_moving(sky : Sky; places : CloudPlaces; at : int2; side : int) : bool {
    for (other, place in sky.clouds, places.places) {
        if (other.status == CloudStatus.moving && place.x < at.x + side && place.x + other.side > at.x
                && place.y < at.y + side && place.y + other.side > at.y) {
            return true
        }
    }
    return false
}

function place_cloud(var sky : Sky; var places : CloudPlaces; index : int; view : CloudView) {
    var cloud & = unsafe(sky.clouds[index])
    let margin = max(cloud.side, 1)
    let x = view.offset.x + view.size.x + sky.random_between(0, margin)
    let y = view.offset.y + sky.random_between(-margin / 2, view.size.y)
    places.places[index] = int2(x, y)
    if (sky.overlaps_moving(places, int2(x, y), cloud.side)) {
        return
    }
    cloud.status = CloudStatus.moving
    cloud.rest_x = 0.0lf
    cloud.rest_y = 0.0lf
    sky.movement_timeout = sky.random_between(sky.config.cloud_min_creation_timeout, sky.config.cloud_max_creation_timeout)
}

function is_gone(cloud : Cloud; view : int2) : bool {
    return (cloud.drawn_at.x < -cloud.side || cloud.drawn_at.x > view.x + cloud.side * SIDES_BEHIND
        || cloud.drawn_at.y < -cloud.side * SIDES_ABOVE || cloud.drawn_at.y >= view.y + cloud.side)
}

function whole_pixels(var rest : double&; way : double) : int {
    rest += way - double(int(way))
    let extra = int(rest)
    rest -= double(extra)
    return int(way) + extra
}

function move_cloud(var sky : Sky; var places : CloudPlaces; index : int; view : CloudView; way : double) {
    var cloud & = unsafe(sky.clouds[index])
    let place = places.places[index]
    cloud.drawn_at = place - view.offset
    if (place == NOWHERE || cloud.is_gone(view.size)) {
        cloud.status = CloudStatus.inactive
        return
    }
    draw_cloud_shadow(sky.picture_cell(index), sky.picture_size(), cloud.drawn_at, cloud.scale, float(cloud.angle))
    places.places[index] += int2(whole_pixels(cloud.rest_x, -way), whole_pixels(cloud.rest_y, way / 2.0lf))
}

function cloud_speed() : double {
    let share = float(clamp(int(game_option("gameopt_clouds_speed")), 0, FULL_SPEED)) / float(FULL_SPEED)
    return double(share * float(int(game_option("gameopt_game_speed"))) / float(FULL_SPEED))
}

function city_cloud_view() : CloudView {
    let view = float4(camera_view_rect()) / zoom_scale()
    return CloudView(offset = camera_position() - camera_scroll_min() - int2(view.xy), size = max(int2(view.zw), int2(1)))
}

function next_way(var sky : Sky) : double {
    if (game_paused() || !window_is_city_view()) {
        sky.pause_frames = sky.config.pause_min_frames
    }
    let now = frame_millis()
    let passed = double(now - sky.moved_at)
    sky.moved_at = now
    if (sky.pause_frames > 0) {
        sky.pause_frames--
        return 0.0lf
    }
    return cloud_speed() / FRAME_MS * passed
}

[script_call]
function draw_clouds() {
    if (!game_feature.gameplay_draw_cloud_shadows) {
        return
    }
    if (!has_cloud_texture()) {
        clouds_reset()
    }
    var sky & = unsafe(*cloud_sky())
    var places & = unsafe(*cloud_places())
    if (sky.random == 0u) {
        sky.random = 1u + frame_millis() % uint(RANDOM_MODULUS - 1ul)
    }
    places.count = sky.count
    let way = sky.next_way()
    let view = city_cloud_view()
    for (index in range(sky.count)) {
        let status = sky.clouds[index].status
        if (status == CloudStatus.inactive) {
            sky.paint_cloud(index)
            places.places[index] = NOWHERE
        } elif (status == CloudStatus.moving) {
            sky.move_cloud(places, index, view, way)
        } elif (sky.movement_timeout > 0) {
            sky.movement_timeout--
        } elif (sky.pause_frames <= 0) {
            sky.place_cloud(places, index, view)
        }
    }
}
