#include "empire_object.h"

#include "core/calc.h"
#include "core/log.h"
#include "core/random.h"
#include "core/string.h"
#include "core/svector.h"
#include "empire/empire.h"
#include "empire/trade_route.h"
#include "empire/type.h"
#include "empire/empire_city.h"
#include "graphics/image.h"
#include "game/localization.h"
#include "io/gamefiles/lang.h"
#include "io/gamestate/boilerplate.h"
#include "io/chunk_serializer.h"
#include "scenario/empire.h"
#include "scenario/mission_config.h"
#include "game/animation_timers.h"
#include "core/config_registry.h"

#include <vector>
#include <algorithm>
#include <iterator>
#include <cstdlib>
#include <cmath>

enum e_empire_object_limits {
    MAX_OBJECTS = empire_t::MAX_MAP_OBJECTS,
    MAX_ROUTES = 20,
    EMPIRE_REGION_NAME_SCAN = 128,
    // OG empire.c empire_route_travel_months / io/empire_file.c ROUTE_STEP_RESET.
    ROUTE_TRAVEL_DIVISOR = 400,
    ROUTE_STEP_RESET = 5,
};

const e_empire_object_tokens_t ANK_CONFIG_ENUM(e_empire_object_tokens);

full_empire_object g_empire_objects[MAX_OBJECTS];
std::array<map_route_object, empire_t::MAX_ROUTE_OBJECTS> g_empire_route_objects;

vec2i empire_object::label_pos(vec2i draw_pos, vec2i image_size, int text_width) const {
    switch (text_align) {
    case EMPIRE_LABEL_LEFT:
        return {draw_pos.x - text_width, draw_pos.y + image_size.y / 2};
    case EMPIRE_LABEL_ABOVE:
        return {draw_pos.x + (image_size.x - text_width) / 2, draw_pos.y - EMPIRE_LABEL_GAP_ABOVE};
    case EMPIRE_LABEL_RIGHT:
        return {draw_pos.x + image_size.x, draw_pos.y + image_size.y / 2};
    default:
        return {draw_pos.x + (image_size.x - text_width) / 2, draw_pos.y + image_size.y + EMPIRE_LABEL_GAP_BELOW};
    }
}

vec2i empire_object::region_label_pos(vec2i draw_pos, float scale, int text_width) const {
    const int box_width = (int)std::lround(EMPIRE_REGION_LABEL_WIDTH * scale);
    return {draw_pos.x + (box_width - text_width) / 2, draw_pos.y};
}

void empire_t::foreach_object(std::function<void(int object_index, const empire_object&)> callback) {
    auto& objects = g_empire_objects;
    for (int i = 0; i < MAX_OBJECTS; i++) {
        if (objects[i].in_use)
            callback(i, objects[i].obj);
    }
}

void empire_t::hide_non_city_objects() {
    // Clear all non-city map objects so the mission script can fully redefine them
    // (texts, ornaments, battle icons, land/sea route markers, armies).
    for (int i = 0; i < MAX_OBJECTS; i++) {
        if (g_empire_objects[i].obj.type == EMPIRE_OBJECT_CITY) {
            continue;
        }
        g_empire_objects[i].in_use = 0;
    }
}

void empire_t::hide_unused_city_objects() {
    // Drop city map icons that are not in the scripted cities[] list.
    for (int i = 0; i < MAX_OBJECTS; i++) {
        full_empire_object &full = g_empire_objects[i];
        if (!full.in_use || full.obj.type != EMPIRE_OBJECT_CITY) {
            continue;
        }

        empire_city* city = empire().city(full.city_name_id);
        if (!city || !city->in_use) {
            full.in_use = 0;
        }
    }
}

int empire_t::alloc_empire_object() {
    for (int i = 0; i < MAX_OBJECTS; i++) {
        if (g_empire_objects[i].in_use) {
            continue;
        }
        g_empire_objects[i] = {};
        g_empire_objects[i].obj.id = i;
        g_empire_objects[i].in_use = 1;
        return i;
    }
    logs::error("empire: no free map object slots");
    return -1;
}

full_empire_object *empire_t::ref_full_object(int object_id) {
    if (object_id < 0 || object_id >= MAX_OBJECTS) {
        return nullptr;
    }
    return &g_empire_objects[object_id];
}

int empire_t::find_region_name_id(pcstr name) const {
    if (!name || !name[0]) {
        return -1;
    }
    for (int id = 0; id < EMPIRE_REGION_NAME_SCAN; id++) {
        pcstr s = localization().get_string(196, id);
        if (!s || !s[0]) {
            continue;
        }
        if (string_compare_case_insensitive(s, name) == 0) {
            return id;
        }
    }
    return -1;
}

int empire_t::find_city_name_id(pcstr name) const {
    if (!name || !name[0]) {
        return -1;
    }

    for (const auto& entry : empire_city_names) {
        if (entry.id < 0 || entry.id >= empire_t::MAX_CITIES) {
            continue;
        }
        if (!entry.name.empty() && string_compare_case_insensitive(entry.name.c_str(), name) == 0) {
            return entry.id;
        }
        if (!entry.new_name.empty() && string_compare_case_insensitive(entry.new_name.c_str(), name) == 0) {
            return entry.id;
        }
    }
    return -1;
}

int empire_t::find_city_object_index(int city_name_id) {
    for (int i = 0; i < MAX_OBJECTS; i++) {
        const full_empire_object &full = g_empire_objects[i];
        if (full.obj.type != EMPIRE_OBJECT_CITY) {
            continue;
        }
        if (full.city_name_id == city_name_id) {
            return i;
        }
    }
    return -1;
}

void empire_t::sync_city_object_size(full_empire_object* full, e_empire_city city_type) {
    const int image_id = empire_city_images.image_id(city_type, false);
    if (image_id <= 0) {
        return;
    }
    full->obj.image_id = image_id;
    if (full->obj.expanded_image_id <= 0) {
        const int expanded_id = empire_city_images.image_id(city_type, true);
        full->obj.expanded_image_id = expanded_id > 0 ? expanded_id : image_id;
    }
    const image_t *img = image_get(image_id);
    if (img) {
        full->obj.width = img->width;
        full->obj.height = img->height;
    }
}

void empire_t::apply_mission_trade_limits(empire_city& city, const mission_city_t& config) {
    trade_route& route = city.get_route();
    for (const auto* goods : {&config.sells, &config.buys, &config.other_limits}) {
        for (const mission_goods_t& item : *goods) {
            if (item.amount < 0) {
                continue;
            }
            route.set_limit(item.resource, item.amount);
            route.set_traded(item.resource, 0);
        }
    }
}

void empire_t::load_mission_city(const mission_city_t& config, const std::array<bool, MAX_CITIES>& had_city) {
    const int name_id = find_city_name_id(config.name.c_str());
    if (name_id < 0 || name_id >= MAX_CITIES) {
        logs::info("empire: unknown city name '%s'", config.name.empty() ? "" : config.name.c_str());
        return;
    }

    empire_city& city = cities[name_id];
    const int object_id = config.idx >= 0 ? config.idx : alloc_empire_object();
    full_empire_object* full = ref_full_object(object_id);
    if (!full) {
        logs::info("empire: failed to allocate city object for '%s'", config.name.c_str());
        return;
    }

    city.in_use = 1;
    city.name_id = name_id;
    city.name_str = empire_city::get_display_name(name_id);
    city.empire_object_id = object_id;
    city.load_mission_config(config);
    city.cost_to_open = config.cost_to_open >= 0 ? config.cost_to_open : full->trade_route_cost;

    full->in_use = 1;
    full->obj.id = object_id;
    full->obj.type = EMPIRE_OBJECT_CITY;
    full->obj.pos = config.pos;
    if (!full->obj.expanded_pos.x && !full->obj.expanded_pos.y) {
        full->obj.expanded_pos = config.pos;
    }
    full->obj.trade_route_id = (uint8_t)city.route_id;
    full->city_name_id = name_id;
    full->city_type = city.type;
    full->trade_route_open = city.is_open ? 1 : 0;
    full->trade_route_cost = city.cost_to_open;
    sync_city_object_size(full, city.type);

    if (city.can_trade()) {
        set_trade_route_type(city.route_id, city.is_sea_trade);
    }
    if (!had_city[name_id] && city.type != EMPIRE_CITY_OURS) {
        apply_mission_trade_limits(city, config);
    }
}

void empire_t::clear_route_objects() {
    for (auto &route : g_empire_route_objects) {
        route = {};
    }
}

void empire_t::load_mission_route(const mission_route_t& config) {
    if (config.route < 0 || config.route >= (int)g_empire_route_objects.size()) {
        logs::info("empire: invalid route id=%d", config.route);
        return;
    }

    map_route_object& route = g_empire_route_objects[config.route];
    route = {};
    route.in_use = !config.points.empty();
    route.route_type = config.by_sea ? 2 : 1;
    route.num_points = (unsigned char)std::min(config.points.size(), std::size(route.points));
    for (int i = 0; i < route.num_points; i++) {
        route.points[i].p = {config.points[i].x, config.points[i].y};
        route.points[i].is_in_use = true;
    }
    route.deviation = config.deviation;
    route.unk_header[0] = ROUTE_STEP_RESET;
    route.path_length = route.calc_length();
    route.length = route.path_length;
}

full_empire_object* empire_t::place_map_object(e_empire_object type, vec2i pos, int image_id, int expanded_image_id) {
    full_empire_object* full = ref_full_object(alloc_empire_object());
    if (!full) {
        return nullptr;
    }
    full->obj.type = type;
    full->obj.pos = pos;
    full->obj.expanded_pos = pos;
    full->obj.image_id = image_id;
    full->obj.expanded_image_id = expanded_image_id > 0 ? expanded_image_id : image_id;
    return full;
}

void empire_t::load_mission_label(const mission_label_t& config) {
    const xstring resolved = localization().xtext_from_key(config.text);
    if (!resolved || resolved == config.text) {
        logs::info("empire: unknown region text key '%s'", config.text.empty() ? "" : config.text.c_str());
        return;
    }
    if (full_empire_object* full = place_map_object(EMPIRE_OBJECT_TEXT, config.pos, 0, 0)) {
        full->text_key = config.text;
    }
}

void empire_t::load_mission_ornament(const mission_ornament_t& config) {
    const int image_id = config.image.empty() ? config.image_id : image_desc::resolve(config.image.c_str()).tid();
    place_map_object(EMPIRE_OBJECT_ORNAMENT, config.pos, image_id, config.expanded_image_id);
}

bool empire_t::is_trade_city(int index) {
    auto& objects = g_empire_objects;
    if (objects[index].obj.type != EMPIRE_OBJECT_CITY)
        return 0;

    return (objects[index].city_type == EMPIRE_CITY_OURS || objects[index].city_type == EMPIRE_CITY_PHARAOH_TRADING
            || objects[index].city_type == EMPIRE_CITY_EGYPTIAN_TRADING
            || objects[index].city_type == EMPIRE_CITY_FOREIGN_TRADING);
}

int empire_t::get_trade_amount_code(int index, int resource) {
    auto& objects = g_empire_objects;
    if (!is_trade_city(index))
        return 0;

    if (g_chunk_io.get_file_version() < 160) {
        int result = 0;
        if (resource < 32) { // only holds data up to 31 (sandstone)
            int resource_flag = 1 << resource;
            if (objects[index].trade40 & resource_flag)
                result = 3;
            else if (objects[index].trade25 & resource_flag)
                result = 2;
            else if (objects[index].trade15 & resource_flag)
                result = 1;
        }
        objects[index].trade_demand[resource] = result; // also record into post-160 format automatically
        return result;
    } else
        return objects[index].trade_demand[resource];
}

bool empire_t::is_sea_trade_route(int route_id) const {
    const auto& route = get_route_object(route_id);
    return route.route_type == 2;
}

void empire_t::set_trade_route_type(int route_id, bool is_sea_route) {
    auto &route = ref_route_object(route_id);
    route.route_type = is_sea_route ? 2 : 1;
}

void empire_t::init_cities() {
    auto& objects = g_empire_objects;

    clear_cities_data();
    //    int route_index = 1;
    for (int i = 0; i < MAX_OBJECTS; i++) {
        if (!objects[i].in_use || objects[i].obj.type != EMPIRE_OBJECT_CITY)
            continue;

        full_empire_object* obj = &objects[i];
        obj->obj.trade_route_id = std::clamp<uint8_t>(obj->obj.trade_route_id, 0, MAX_ROUTES - 1);
        empire_city* city = empire().city(obj->city_name_id);
        if (!city) {
            logs::warn("empire: skip city object %d with invalid city_name_id=%d", i, obj->city_name_id);
            continue;
        }
        city->in_use = 1;
        city->type = obj->city_type;
        city->name_id = obj->city_name_id;
        city->name_str = empire_city::get_display_name(obj->city_name_id);

        city->route_id = obj->obj.trade_route_id;
        city->is_open = obj->trade_route_open;
        city->cost_to_open = obj->trade_route_cost;
        city->is_sea_trade = is_sea_trade_route(obj->obj.trade_route_id);

        for (e_resource resource = RESOURCES_MIN; resource < RESOURCES_MAX; ++resource) {
            city->sells_resource[resource] = false;
            city->buys_resource[resource] = false;
            if (!is_trade_city(i)) {
                continue;
            }

            city->sells_resource[resource] = empire().city_sells_resource(i, resource, true);
            city->buys_resource[resource] = empire().city_buys_resource(i, resource, true);

            int amount;
            switch (get_trade_amount_code(i, resource)) {
            case 1:
                amount = 1500;
                break;
            case 2:
                amount = 2500;
                break;
            case 3:
                amount = 4000;
                break;
            default:
                amount = 0;
                break;
            }

            city->get_route().init(resource, amount);
        }

        city->trader_entry_delay = 4;
        city->trader_figure_ids[0] = 0;
        city->trader_figure_ids[1] = 0;
        city->trader_figure_ids[2] = 0;
        city->empire_object_id = i;
        city->trader_blocked = 0;
    }
}

int empire_t::init_distant_battle_travel_months(int object_type) {
    auto& objects = g_empire_objects;
    int month = 0;
    for (int i = 0; i < MAX_OBJECTS; i++) {
        if (objects[i].in_use && objects[i].obj.type == object_type) {
            month++;
            objects[i].obj.distant_battle_travel_months = month;
        }
    }
    return month;
}

const full_empire_object* empire_t::get_full_object(int object_id) const {
    auto& objects = g_empire_objects;
    return &objects[object_id];
}

const empire_object* empire_t::get_object(int object_id) const {
    auto& objects = g_empire_objects;
    return &objects[object_id].obj;
}

const empire_object* empire_t::ourcity_object() const {
    auto const& cities = empire().get_cities();
    auto it = std::find_if(cities.begin(), cities.end(), [] (auto &city) { return (city.in_use && (city.type == EMPIRE_CITY_OURS)); });

    verify_no_crash(it != cities.end());
    return it->get_empire_object();
}

const empire_object* empire_t::get_battle_icon(int path_id, int year) {
    auto& objects = g_empire_objects;
    for (int i = 0; i < MAX_OBJECTS; i++) {
        if (objects[i].in_use) {
            empire_object* obj = &objects[i].obj;
            if (obj->type == EMPIRE_OBJECT_BATTLE_ICON && obj->invasion_path_id == path_id
                && obj->invasion_years == year) {
                return obj;
            }
        }
    }
    return 0;
}

int empire_t::get_max_invasion_path() {
    auto& objects = g_empire_objects;
    int max_path = 0;
    for (int i = 0; i < MAX_OBJECTS; i++) {
        if (objects[i].in_use && objects[i].obj.type == EMPIRE_OBJECT_BATTLE_ICON) {
            if (objects[i].obj.invasion_path_id > max_path)
                max_path = objects[i].obj.invasion_path_id;
        }
    }
    return max_path;
}

int empire_t::get_closest_object(vec2i pos, int* distance) const {
    auto& objects = g_empire_objects;
    int min_dist = 10000;
    int min_obj_id = 0;
    for (int i = 0; i < MAX_OBJECTS; i++) {
        if (!objects[i].in_use) {
            continue;
        }
        const empire_object* obj = &objects[i].obj;
        vec2i obj_pos;
        if (scenario_empire_is_expanded()) {
            obj_pos = obj->expanded_pos;
        } else {
            obj_pos = obj->pos;
        }

        if (obj_pos.x - 8 > pos.x || obj_pos.x + obj->width + 8 <= pos.x) {
            continue;
        }

        if (obj_pos.y - 8 > pos.y || obj_pos.y + obj->height + 8 <= pos.y) {
            continue;
        }

        if (obj->type == EMPIRE_OBJECT_CITY) {
            const int city_id = get_city_for_object(i);
            const empire_city* ecity = empire().city(city_id);
            if (!ecity || !ecity->is_selectable_on_empire_map()) {
                continue;
            }
        }

        int dist = calc_maximum_distance(pos, vec2i(obj_pos.x + obj->width / 2, obj_pos.y + obj->height / 2));
        if (dist < min_dist) {
            min_dist = dist;
            min_obj_id = i + 1;
        }
    }
    if (distance) {
        *distance = min_dist;
    }
    return min_obj_id;
}

void empire_t::object_set_expanded(int object_id, e_empire_city new_city_type) {
    auto& objects = g_empire_objects;
    objects[object_id].city_type = new_city_type;
    const int image_id = empire_city_images.image_id(new_city_type, true);
    if (image_id > 0) {
        objects[object_id].obj.expanded_image_id = image_id;
    }
}

bool empire_t::city_buys_resource(int object_id, e_resource resource, bool from_raw_object) {
    auto& objects = g_empire_objects;
    if (object_id == -1)
        return false;

    if (from_raw_object) {
        const full_empire_object* object = &objects[object_id];
        for (int i = 0; i < EMPIRE_OBJ_MAX_BOUGHT_RESOURCES; i++) {
            if (object->city_buys_resource[i] == resource)
                return true;
        }
        return false;
    }

    int city_id = empire().get_city_for_object(object_id);
    const empire_city* city = empire().city(city_id);
    return city && city->buys_resource[resource];
}

bool empire_t::city_sells_resource(int object_id, e_resource resource, bool from_raw_object) {
    auto& objects = g_empire_objects;
    if (object_id == -1) {
        return false;
    }

    if (from_raw_object) {
        const full_empire_object* object = &objects[object_id];
        for (int i = 0; i < EMPIRE_OBJ_MAX_SOLD_RESOURCES; i++) {
            if (object->city_sells_resource[i] == resource)
                return true;
        }
        return false;
    }

    int city_id = empire().get_city_for_object(object_id);
    const empire_city* city = empire().city(city_id);
    return city && city->sells_resource[resource];
}

int empire_t::get_animation_offset(int image_id, int current_index) {
    if (current_index <= 0)
        current_index = 1;

    const image_t* img = image_get(image_id);
    int animation_speed = img->animation.speed_id;
    if (!animation_timers().should_advance(animation_speed))
        return current_index;

    if (img->animation.can_reverse) {
        int is_reverse = 0;
        if (current_index & 0x80)
            is_reverse = 1;

        int current_sprite = current_index & 0x7f;
        if (is_reverse) {
            current_index = current_sprite - 1;
            if (current_index < 1) {
                current_index = 1;
                is_reverse = 0;
            }
        } else {
            current_index = current_sprite + 1;
            if (current_index > img->animation.num_sprites) {
                current_index = img->animation.num_sprites;
                is_reverse = 1;
            }
        }
        if (is_reverse)
            current_index = current_index | 0x80;

    } else {
        // Absolutely normal case
        current_index++;
        if (current_index > img->animation.num_sprites)
            current_index = 1;
    }
    return current_index;
}

int empire_t::update_animation(int object_index, const empire_object &obj, int image_id) {
    auto& objects = g_empire_objects;
    objects[object_index].obj.animation_index = get_animation_offset(image_id, obj.animation_index);
    return objects[object_index].obj.animation_index & 0x7f;
}

const map_route_object& empire_t::get_route_object(int id) const {
    return g_empire_route_objects[id];
}

map_route_object &empire_t::ref_route_object(int id) {
    return g_empire_route_objects[id];
}

void empire_t::fix_trade_routes() {
    for (int id = 0; id < g_empire_route_objects.max_size(); id++) {
        map_route_object &obj = g_empire_route_objects[id];
        obj.improve_route();
    }
}

void full_empire_object::add_sell_resource(e_resource r) {
    // check resource exist in set
    auto it = std::find(std::begin(city_sells_resource), std::end(city_sells_resource), r);
    if (it != std::end(city_sells_resource)) {
        return;
    }

    // find empty place
    it = std::find(std::begin(city_sells_resource), std::end(city_sells_resource), 0);
    verify_no_crash(it != std::end(city_sells_resource));
    *it = r;
}

namespace {

    // OG empire_route_draw_segment: from points[from] towards points[from + 1], a point every `step` pixels.
    struct route_segment {
        vec2i origin;
        float step_x = 0.f;
        float step_y = 0.f;
        float distance = 0.f;
    };

    route_segment route_segment_at(const map_route_object& route, int from) {
        route_segment seg;
        seg.origin = route.points[from].p;
        const vec2i to = route.points[from + 1].p;
        const int dx = to.x - seg.origin.x;
        const int dy = to.y - seg.origin.y;
        seg.distance = (float)std::sqrt((double)dx * dx + (double)dy * dy);
        if (seg.distance != 0.f) {
            seg.step_x = (float)((double)dx / seg.distance);
            seg.step_y = (float)((double)dy / seg.distance);
        }
        return seg;
    }

    int route_segment_count(const route_segment& seg, int step) {
        if (seg.distance == 0.f || step <= 0) {
            return 0;
        }
        int count = 0;
        for (int t = 0; (double)t <= (double)seg.distance; t += step) {
            count++;
        }
        return count;
    }

} // namespace

int map_route_object::calc_length() const {
    int length = 0;
    for (int p = 1; p < num_points; p++) {
        length += route_segment_count(route_segment_at(*this, p - 1), step());
    }
    return length;
}

vec2i map_route_object::path_point(int index) const {
    index = std::max(index, 0);
    for (int p = 1; p < num_points; p++) {
        const route_segment seg = route_segment_at(*this, p - 1);
        const int count = route_segment_count(seg, step());
        if (index < count) {
            const double t = (double)(index * step());
            return {(int16_t)(int)(t * seg.step_x + (double)seg.origin.x),
              (int16_t)(int)(t * seg.step_y + (double)(float)seg.origin.y)};
        }
        index -= count;
    }
    return {0, 0};
}

int map_route_object::travel_months() const {
    return std::max(1, path_length * step() / ROUTE_TRAVEL_DIVISOR);
}

void map_route_object::improve_route() {
    if (!in_use || num_points < 2) {
        return;
    }

    // Copy active points to a temporary vector
    svector<map_route_object::point, 256> temp_points;
    std::copy_n(points, num_points, std::back_inserter(temp_points));

    if (temp_points.size() < 2) {
        return;
    }

    const float max_deviation = (float)std::max(0, deviation);

    // Step 1: Split long segments (> 50). With deviation>0, nudge midpoints off the line.
    bool has_changes = true;
    while (has_changes) {
        has_changes = false;

        for (size_t i = 0; i < temp_points.size() - 1; i++) {
            const vec2i a = temp_points[i].p;
            const vec2i b = temp_points[i + 1].p;
            const float dist = a.dist(b);

            if (dist > 50.0f) {
                vec2i mid_point;
                mid_point.x = (a.x + b.x) / 2;
                mid_point.y = (a.y + b.y) / 2;

                if (max_deviation > 0.f && dist > 0.f) {
                    // Perpendicular unit vector; scale offset by segment length so fine splits wiggle less.
                    const float dx = (float)(b.x - a.x);
                    const float dy = (float)(b.y - a.y);
                    const float px = -dy / dist;
                    const float py = dx / dist;
                    const uint32_t h
                      = random_hash((a.x << 16) ^ a.y, (b.x << 16) ^ b.y, RANDOM_SALT_EMPIRE_ROUTE_JITTER);
                    const float t = ((int)(h % 2001) - 1000) / 1000.f; // [-1, 1]
                    const float amount = t * max_deviation * std::min(1.f, dist / 200.f);
                    mid_point.x += (int)(px * amount);
                    mid_point.y += (int)(py * amount);
                }

                map_route_object::point new_point;
                new_point.p = mid_point;
                new_point.is_in_use = true;

                temp_points.insert(temp_points.begin() + i + 1, new_point);
                has_changes = true;
                break;
            }
        }

        // Safety check: prevent infinite loop
        if (temp_points.size() > 100) {
            break;
        }
    }

    // Step 2: If we have more than 50 points, remove random points (except first and last)
    while (temp_points.size() > 50) {
        if (temp_points.size() <= 2) {
            break; // Can't remove more
        }

        // Pick a random index between 1 and size-2
        const vec2i first = temp_points.front().p;
        const uint32_t h
          = random_hash((first.x << 16) ^ first.y, (uint32_t)temp_points.size(), RANDOM_SALT_EMPIRE_ROUTE_REMOVE);
        int index_to_remove = 1 + (h % (temp_points.size() - 2));
        temp_points.erase(temp_points.begin() + index_to_remove);
    }

    // Copy back the improved points
    num_points = std::min<uint8_t>(temp_points.size(), 50);
    std::copy_n(temp_points.data(), num_points, points);

    path_length = calc_length();
}
