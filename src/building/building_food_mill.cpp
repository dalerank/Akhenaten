#include "building_food_mill.h"

#include "building/construction/build_planner.h"
#include "city/city.h"
#include "city/city_resource.h"
#include "game/localization.h"
#include "game/resource.h"
#include "graphics/text.h"
#include "graphics/view/view.h"
#include "grid/building_tiles.h"
#include "grid/image.h"
#include "js/js_register.h"
#include "building/building_granary.h"

#include <algorithm>

REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_food_mill);

// runtime_data is a raw stock array — no JS-exposed scalar props yet.
bvariant building_food_mill::get_property(const xstring &domain, const xstring &name) const {
    return inherited::get_property(domain, name);
}

bool building_food_mill::set_property(const xstring &domain, const xstring &name, const bvariant &value) {
    return inherited::set_property(domain, name, value);
}

namespace {
    constexpr int k_size = 3;
    constexpr int FULL_ORDER = 3200;
    constexpr int THREEQUARTERS_ORDER = 2400;
    constexpr int HALF_ORDER = 1600;
    constexpr int QUARTER_ORDER = 800;
} // namespace

void building_food_mill::on_create(int orientation) {
    runtime_data().resource_stored[RESOURCE_NONE] = (short)current_params().max_capacity_stored;
    base.storage_id = building_storage_create(BUILDING_FOOD_MILL, base.id);
}

void building_food_mill::on_place_update_tiles(int orientation, int variant) {
    map_building_tiles_add(id(), tile(), k_size, anim(animkeys().base).first_img(), TERRAIN_BUILDING);
}

void building_food_mill::update_graphic() {
    map_building_tiles_add(id(), tile(), k_size, anim(animkeys().base).first_img(), TERRAIN_BUILDING);
    building_impl::update_graphic();
}

void building_food_mill::update_day() {
    building_impl::update_day();
    runtime_data().resource_stored[RESOURCE_NONE]
        = (short)std::max(0, (int)current_params().max_capacity_stored - total_stored());
}

void building_food_mill::bind_dynamic(io_buffer* iob) {
    auto &d = runtime_data();
    for (int i = 0; i < RESOURCES_FOODS_MAX; i++) {
        iob->bind(BIND_SIGNATURE_INT16, &d.resource_stored[i]);
    }
}

int building_food_mill::amount(e_resource resource) const {
    if (!resource_is_food(resource) || resource >= RESOURCES_FOODS_MAX) {
        return 0;
    }
    return runtime_data().resource_stored[resource];
}

int building_food_mill::freespace() const {
    return runtime_data().resource_stored[RESOURCE_NONE];
}

int building_food_mill::total_stored() const {
    int result = 0;
    for (e_resource r = RESOURCES_FOOD_MIN; r < RESOURCES_FOODS_MAX; ++r) {
        if (resource_is_food(r)) {
            result += amount(r);
        }
    }
    return result;
}

bool building_food_mill::is_getting(e_resource resource) {
    const storage_t *s = storage();
    if (!s) {
        return false;
    }
    const int stock = amount(resource);
    if ((s->resource_state[resource] == STORAGE_STATE_GET && s->resource_max_get[resource] == FULL_ORDER)
        || (s->resource_state[resource] == STORAGE_STATE_GET && s->resource_max_get[resource] >= THREEQUARTERS_ORDER
            && stock < THREEQUARTERS_ORDER)
        || (s->resource_state[resource] == STORAGE_STATE_GET && s->resource_max_get[resource] >= HALF_ORDER
            && stock < HALF_ORDER)
        || (s->resource_state[resource] == STORAGE_STATE_GET && s->resource_max_get[resource] >= QUARTER_ORDER
            && stock < QUARTER_ORDER)) {
        return true;
    }
    return false;
}

bool building_food_mill::is_accepting(e_resource resource) const {
    if (!resource_is_food(resource)) {
        return false;
    }
    const storage_t *s = storage();
    if (!s || is_empty_all()) {
        return false;
    }
    return s->resource_state[resource] == STORAGE_STATE_ACCEPT
        || s->resource_state[resource] == STORAGE_STATE_GET;
}

bool building_food_mill::is_not_accepting(e_resource resource) const {
    return !is_accepting(resource);
}

int building_food_mill::food_variety() const {
    int n = 0;
    for (e_resource r = RESOURCES_FOOD_MIN; r < RESOURCES_FOODS_MAX; ++r) {
        if (resource_is_food(r) && amount(r) > 0) {
            ++n;
        }
    }
    return std::min(n, 4);
}

int building_food_mill::add_resource(e_resource resource, int amount, bool force) {
    if (amount <= 0) {
        return -1;
    }
    if (!force && !resource_is_food(resource)) {
        return -1;
    }
    if (!resource_is_food(resource) || resource >= RESOURCES_FOODS_MAX) {
        return -1;
    }
    if (is_empty_all()) {
        return -1;
    }
    if (!force && is_not_accepting(resource)) {
        return -1;
    }

    auto &d = runtime_data();
    if (d.resource_stored[RESOURCE_NONE] <= 0) {
        return -1;
    }

    const int max_type = current_params().max_per_type > 0 ? current_params().max_per_type : 800;
    const int room_type = std::max(0, max_type - (int)d.resource_stored[resource]);
    const int room_total = std::max(0, (int)d.resource_stored[RESOURCE_NONE]);
    const int deliverable = std::min({amount, room_type, room_total});
    if (deliverable <= 0) {
        return -1;
    }

    d.resource_stored[resource] = (short)(d.resource_stored[resource] + deliverable);
    d.resource_stored[RESOURCE_NONE] = (short)(d.resource_stored[RESOURCE_NONE] - deliverable);
    return amount - deliverable;
}

int building_food_mill::remove_resource(e_resource resource, int amount) {
    if (amount <= 0 || !resource_is_food(resource) || resource >= RESOURCES_FOODS_MAX) {
        return amount;
    }

    auto &d = runtime_data();
    const int removed = std::min<int>(d.resource_stored[resource], amount);
    d.resource_stored[resource] = (short)(d.resource_stored[resource] - removed);
    d.resource_stored[RESOURCE_NONE] = (short)(d.resource_stored[RESOURCE_NONE] + removed);
    if (removed > 0) {
        city_resource().remove_from_granary(resource, removed);
    }
    return amount - removed;
}

void building_food_mill::draw_placeholder(painter &ctx, color color_mask) const {
    const color mask = color_mask ? color_mask : COLOR_MASK_GREEN;
    for (int dy = 0; dy < k_size; dy++) {
        for (int dx = 0; dx < k_size; dx++) {
            tile2i t = tile().shifted(dx, dy);
            vec2i px = ctx.view->lookup_tile_to_pixel(t);
            draw_colored_tile(ctx, px, mask);
        }
    }
}


void building_food_mill::draw_postrender_effects(painter& ctx, vec2i point, tile2i tile, color color_mask) {
    if (tile != this->tile()) {
        return;
    }
    vec2i label = ctx.view->lookup_tile_to_pixel(this->tile().shifted(1, 1));
    text_draw_centered(localization().text_from_key("#building_food_mill_label"), label.x - 10, label.y + 9, 80,
      FONT_SMALL_PLAIN, COLOR_WHITE);
}

bool building_food_mill::force_draw_flat_tile(painter &ctx, tile2i /*tile*/, vec2i pixel, color mask) {
    const color draw_mask = mask ? mask : COLOR_MASK_GREEN;
    draw_colored_tile(ctx, pixel, draw_mask);
    return true;
}

bool building_food_mill::draw_ornaments_and_animations_height(painter &ctx, vec2i /*point*/, tile2i /*tile*/,
                                                             color color_mask) {
    draw_placeholder(ctx, color_mask);
    return true;
}
