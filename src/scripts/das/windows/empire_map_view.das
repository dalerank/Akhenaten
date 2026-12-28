module empire_map_view

require window_base public
require math

let MAP_SIZE = int2(1200, 1600)
let MAP_START = int2(16, 16)
let MAP_FINISH = int2(32, 136)
let NARROW_SCALE = 0.001

let EMPIRE_MAP_IMAGE = 1
let SIEGE_IMAGE = "pharaoh_general/empire_bits_00001"
let ARMY_IMAGE = "pharaoh_general/empire_bits_00009"
let ROUTE_DOT_STEP = 5.
let CITY_LABEL_HEIGHT = 11

enum RouteLook {
    closed_selected = 211
    open = 201
    open_selected = 186
}

function near(value : float) : int {
    return floori(value + 0.5)
}

function near(value : float2) : int2 {
    return int2(near(value.x), near(value.y))
}

function city_name(city : TradeCity) : string {
    return loc(game_option("gameui_empire_city_old_names") != 0. ? 195 : 21, city.name_id)
}

function is_trading(city : TradeCity) : bool {
    return (city.kind == EmpireCity.pharaoh_trading || city.kind == EmpireCity.egyptian_trading
        || city.kind == EmpireCity.foreign_trading)
}

function selected_empire_object() : int {
    return empire_map_selected_object() - 1
}

function selected_empire_city() : int {
    let index = selected_empire_object()
    return index >= 0 && empire_object(index).kind == EmpireObject.city ? empire_object_city(index) : -1
}

struct EmpireMapView {
    clip : int2
    area : int2
    base : int2
    origin : int2
    scale : float = 1.
    deferred_city : int = -1

    function update() {
        clip = MAP_START
        area = max(int2(1), int2(sw(0), sh(0)) - MAP_FINISH)
        scale = max(float(area.x) / float(MAP_SIZE.x), float(area.y) / float(MAP_SIZE.y))
        let scaled = max(int2(1), near(float2(MAP_SIZE) * scale))
        base = clip + max(int2(0), (area - scaled) / 2)
        origin = base - near(float2(empire_map_get_scroll()) * scale)
    }

    function viewport() : int2 {
        return min(MAP_SIZE, max(int2(1), near(float2(area) / self.safe_scale())))
    }

    function safe_scale() : float {
        return max(NARROW_SCALE, scale)
    }

    function point(pos : int2) : int2 {
        return origin + near(float2(pos) * scale)
    }

    function map_pos(screen : int2) : int2 {
        return max(int2(0), near(float2(screen - base) / self.safe_scale()))
    }

    function covers(pos : int2) : bool {
        return pos.x >= clip.x && pos.x < clip.x + area.x && pos.y >= clip.y && pos.y < clip.y + area.y
    }

    function draw() {
        ui_set_clip_rectangle(clip, area)
        empire_map_set_viewport(self.viewport())
        self.find_deferred_route()
        let city = self.city_under_mouse()
        ui_set_tooltip(city >= 0 ? city_name(trade_city(city)) : "")
        if (city >= 0 && is_trading(trade_city(city))) {
            ui_cursor(CursorLook.trade)
        }
        ui_draw_image_scaled(image_id(Pack.empire, EMPIRE_MAP_IMAGE, 0), origin, scale)
        for (index in range(empire_object_count())) {
            self.draw_object(index, empire_object(index))
        }
        for (index in range(empire_trader_count())) {
            self.draw_trader(empire_trader(index))
        }
        self.draw_battle_path()
        if (deferred_city >= 0) {
            self.draw_city_route(trade_city(deferred_city), true)
        }
        self.draw_markers()
        self.draw_battle_city()
        if (army_dispatched()) {
            self.draw_centered(ARMY_IMAGE, dispatched_army_pos())
        }
        ui_reset_clip_rectangle()
    }

    function draw_object(index : int; obj : EmpireMapObject) {
        if (!obj.in_use) {
            return
        }
        let kind = obj.kind
        if (kind == EmpireObject.city) {
            self.draw_city(index, obj, trade_city(empire_object_city(index)))
        } elif (kind == EmpireObject.text) {
            self.draw_region_name(index, obj)
        } elif (kind == EmpireObject.ornament) {
            self.draw_sprite(index, obj)
        } elif (kind == EmpireObject.kingdome_army) {
            let battle & = unsafe(distant_battle())
            if ((int(battle.months_to_travel_forth) > 0 || int(battle.months_to_travel_back) > 0)
                && int(battle.months_traveled) == obj.travel_months) {
                self.draw_sprite(index, obj)
            }
        } elif (kind == EmpireObject.enemy_army) {
            let battle & = unsafe(distant_battle())
            if (int(battle.months_until_battle) > 0 && int(battle.months_traveled) == obj.travel_months) {
                self.draw_sprite(index, obj)
            }
        } elif (kind == EmpireObject.battle_icon) {
            ui_draw_image(image_id(SIEGE_IMAGE), self.point(obj.pos))
        }
    }

    function draw_sprite(index : int; obj : EmpireMapObject) {
        if (obj.image != 0) {
            let at = self.point(obj.pos)
            ui_draw_image_scaled(obj.image, at, scale)
            self.draw_animation(index, obj.image, at)
        }
    }

    function draw_animation(index, image : int; at : int2) {
        let animation = image_animation(image)
        if (animation.x != 0) {
            ui_draw_image_scaled(image + empire_update_map_animation(index, image),
                at + near(float2(float(animation.y), float(animation.z)) * scale), scale)
        }
    }

    function draw_region_name(index : int; obj : EmpireMapObject) {
        let key = obj.text_key
        let caption = empty(key) ? loc(196, obj.name_id) : loc(key)
        let width = ui_text_width(caption, int(Font.small_plain))
        let at = empire_region_label_pos(index, self.point(obj.pos), scale, width)
        ui_label_colored(caption, at, int(Font.small_plain), COLOR_FONT_SHITTY_BROWN)
    }

    function scaled_size(image : int) : int2 {
        return max(int2(1), near(float2(image_size(image)) * scale))
    }

    function draw_city(index : int; obj : EmpireMapObject; city : TradeCity) {
        if (!city.in_use || city.image <= 0) {
            return
        }
        let at = self.point(obj.pos)
        let size = self.scaled_size(city.image)
        ui_draw_image_scaled(city.image, at, scale)
        if (city.is_sieged) {
            let siege = image_id(SIEGE_IMAGE)
            let siege_size = image_size(siege)
            ui_draw_image(siege, at + int2((size.x - siege_size.x) / 2, -siege_size.y - 5))
        }
        if (empire_object_city(index) != deferred_city) {
            self.draw_city_route(city, selected_empire_city() == empire_object_city(index))
        }

        let name = city_name(city)
        let text_pos = empire_city_label_pos(index, at, size, ui_text_width(name, int(Font.small_plain)))
        ui_label_colored(name, text_pos, int(Font.small_plain), COLOR_FONT_DARK_RED)
        if (city.is_sieged) {
            ui_label_colored("under siege", text_pos + int2(0, CITY_LABEL_HEIGHT + 2), int(Font.small_plain),
                COLOR_FONT_RED)
        }
        self.draw_animation(index, city.image, at)
    }

    function find_deferred_route() {
        let id = selected_empire_city()
        deferred_city = id >= 0 && trade_city(id).in_use && is_trading(trade_city(id)) ? id : -1
    }

    function draw_city_route(city : TradeCity; selected : bool) {
        if (!city.in_use || !is_trading(city) || !(city.is_open || selected)) {
            return
        }
        let look = (selected ? (city.is_open ? RouteLook.open_selected : RouteLook.closed_selected) : RouteLook.open)
        let dot = image_id(Pack.general, 149, int(look))
        let count = empire_trade_route_num_points(city.route_id)
        for (i in range(count)) {
            let next = i < count - 1 ? empire_trade_route_point(city.route_id, i + 1) : int2(-1)
            self.draw_route_step(dot, empire_trade_route_point(city.route_id, i), next, i < count - 1)
        }
    }

    function draw_battle_path() {
        if (!empire_has_distant_battle()) {
            return
        }
        let dot = image_id(Pack.general, 149, int(RouteLook.open))
        let count = distant_battle_army_path_length()
        for (i in range(count)) {
            let next = i < count - 1 ? distant_battle_army_path_point(i + 1) : int2(-1)
            self.draw_route_step(dot, distant_battle_army_path_point(i), next, i < count - 1)
        }
    }

    function draw_route_step(dot : int; from, to : int2; has_next : bool) {
        let start = self.point(from)
        ui_draw_image(dot, start)
        if (!has_next) {
            return
        }
        let way = float2(self.point(to) - start)
        let steps = length(way) / ROUTE_DOT_STEP
        var progress = 1.
        while (progress < steps) {
            ui_draw_image(dot, start + int2(way / steps * progress))
            progress += 1.
        }
        if (empire_map_shows_route_points()) {
            ui_fill_rect(start - int2(4), int2(8), COLOR_BLACK)
        }
    }

    function draw_trader(trader : EmpireTrader) {
        if (trader.is_active) {
            ui_draw_image_flags(image_id(Pack.general, 179, trader.is_ship ? 0 : 1), self.point(trader.pos),
                !trader.is_ship && trader.faces_left ? UI_MIRRORED : 0)
        }
    }

    function draw_markers() {
        empire_markers_update()
        for (index in range(empire_markers_count())) {
            let image = image_id(Pack.general, empire_marker(index).by_sea ? 179 : 178, 0)
            ui_draw_image_scaled(image, self.point(empire_marker(index).pos), scale)
            empire_marker_set_size(index, image_size(image))
        }
    }

    function draw_battle_city() {
        if (empire_has_distant_battle() && trade_city(int(distant_battle().city)).in_use) {
            self.draw_centered(SIEGE_IMAGE, empire_city_pos(int(distant_battle().city)))
        }
    }

    function draw_centered(path : string; pos : int2) {
        let image = image_id(path)
        ui_draw_image(image, self.point(pos) - (image_size(image) + int2(1)) / 2)
    }

    function city_under_mouse() : int {
        let mouse = mouse_pos()
        if (self.covers(mouse)) {
            for (index in range(empire_object_count())) {
                if (self.shows_city_at(index, empire_object(index), mouse)) {
                    return empire_object_city(index)
                }
            }
        }
        return -1
    }

    function shows_city_at(index : int; obj : EmpireMapObject; mouse : int2) : bool {
        if (!obj.in_use || obj.kind != EmpireObject.city) {
            return false
        }
        let id = empire_object_city(index)
        if (!trade_city(id).in_use || trade_city(id).kind == EmpireCity.ours) {
            return false
        }
        let from = self.point(obj.pos)
        let to = from + self.scaled_size(trade_city(id).image)
        return mouse.x > from.x && mouse.y > from.y && mouse.x < to.x && mouse.y < to.y
    }
}
