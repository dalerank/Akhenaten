#include "building_bazaar.h"
#include "city/city_resource.h"

#include "figure/figure.h"
#include "building/building_type.h"
#include "city/city.h"
#include "city/constants.h"
#include "game/resource.h"
#include "scenario/scenario.h"
#include "city/map_desirability.h"
#include "grid/building_tiles.h"
#include "grid/terrain.h"
#include "widget/city/ornaments.h"
#include "js/js_register.h"
#include <algorithm>

BUILDING_RUNTIME_DATA_IMPL(building_bazaar)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_bazaar);

uint16_t building_bazaar::get_resource_amount(e_resource res) const {
    auto it = std::find_if(std::begin(runtime_data().inventory), std::end(runtime_data().inventory),
                           [res](const resource_value &rv) { return rv.type == res; });

    if (it != std::end(runtime_data().inventory)) {
        return it->value;
    }

    return 0;
}

int building_bazaar::max_food_stock() {
    const auto &d = runtime_data();
    auto it = std::max_element(d.inventory, d.inventory + INVENTORY_MAX_FOOD, [](const resource_value &a, const resource_value &b) { return a.value < b.value; });
    return it->value;
}

int building_bazaar::max_goods_stock() {
    const auto &d = runtime_data();
    auto it = std::max_element(d.inventory + INVENTORY_MIN_GOOD, d.inventory + INVENTORY_MAX_GOOD, [](const resource_value &a, const resource_value &b) { return a.value < b.value; });
    return it->value;
}

int building_bazaar::food_types_in_inventory() const {
    const auto &d = runtime_data();
    int count = 0;
    for (int foodi = INVENTORY_FOOD1; foodi <= INVENTORY_FOOD4; ++foodi) {
        if (d.inventory[foodi].type && d.inventory[foodi].value > 0) {
            count++;
        }
    }
    return count;
}

uint8_t building_bazaar::desired_variety() const {
    uint8_t v = runtime_data().desired_variety;
    if (v < 1) {
        v = current_params().food_variety_target;
    }
    if (v < 1) {
        v = 2;
    }
    return std::min<uint8_t>(v, 4);
}

uint8_t building_bazaar::min_variety() const {
    uint8_t v = runtime_data().min_variety;
    if (v < 1) {
        v = 1;
    }
    return std::min(v, desired_variety());
}

void building_bazaar::set_desired_variety(uint8_t value) {
    auto &d = runtime_data();
    d.desired_variety = (uint8_t)std::clamp<int>(value, 1, 4);
    if (d.min_variety > d.desired_variety) {
        d.min_variety = d.desired_variety;
    }
}

void building_bazaar::set_min_variety(uint8_t value) {
    auto &d = runtime_data();
    d.min_variety = (uint8_t)std::clamp<int>(value, 1, 4);
    if (d.min_variety > desired_variety()) {
        d.min_variety = desired_variety();
    }
}

bool building_bazaar::idx_accepted(uint8_t index) const {
    return runtime_data().market_goods.is_set(index);
}

bool building_bazaar::res_accepted(e_resource res) const {
    auto &d = runtime_data();
    auto it = std::find_if(std::begin(d.inventory), std::end(d.inventory), [res](const resource_value &rv) { return rv.type == res; });
    if (it == std::end(d.inventory)) {
        return false;
    }

    const uint8_t idx = std::distance(d.inventory, it);
    return d.market_goods.is_set(idx);
}

void building_bazaar::toggle_res_accepted(e_resource res) {
    auto &d = runtime_data();
    auto it = std::find_if(std::begin(d.inventory), std::end(d.inventory), [res](const resource_value &rv) { return rv.type == res; });
    if (it != std::end(d.inventory)) {
        const uint8_t idx = std::distance(d.inventory, it);
        d.market_goods.inv(idx);
    }
}

void building_bazaar::unaccept_all_goods() {
    runtime_data().market_goods.set_zero();
}

bool building_bazaar::is_active_market_buyer(figure *f) {
    return f && f->is_alive() && f->action_state >= 0;
}

void building_bazaar::update_graphic() {
    if (base.state != BUILDING_STATE_VALID) {
        return;
    }

    const bool is_fancy = desirability().get(base.tile) <= current_params().fancy_treshold_desirability;
    base.set_flag(e_building_fancy, is_fancy);

    const xstring &animkey = is_fancy ? animkeys().base : animkeys().fancy;
    map_building_tiles_add(base.id, base.tile, base.size, first_img(animkey), TERRAIN_BUILDING);

    building_impl::update_graphic();
}

void building_bazaar::on_create(int orientation) {
    auto &d = runtime_data();
    d.market_goods.set_one();
    base.set_flag(e_building_fancy, false);
    d.desired_variety = current_params().food_variety_target;
    if (d.desired_variety < 1) {
        d.desired_variety = 2;
    }
    if (d.desired_variety > 4) {
        d.desired_variety = 4;
    }
    d.min_variety = 1;

    sync_inventory_types();
}

// The food slots follow the city's allowed foods, which update_month recomputes.
void building_bazaar::sync_inventory_types() {
    auto& d = runtime_data();
    d.inventory[INVENTORY_FOOD1].type = city_resource().allowed_foods(INVENTORY_FOOD1);
    d.inventory[INVENTORY_FOOD2].type = city_resource().allowed_foods(INVENTORY_FOOD2);
    d.inventory[INVENTORY_FOOD3].type = city_resource().allowed_foods(INVENTORY_FOOD3);
    d.inventory[INVENTORY_FOOD4].type = city_resource().allowed_foods(INVENTORY_FOOD4);
    d.inventory[INVENTORY_GOOD1].type = RESOURCE_POTTERY;
    d.inventory[INVENTORY_GOOD2].type = RESOURCE_LUXURY_GOODS;
    d.inventory[INVENTORY_GOOD3].type = RESOURCE_LINEN;
    d.inventory[INVENTORY_GOOD4].type = RESOURCE_BEER;
}

void building_bazaar::update_month() {
    building_impl::update_month();
    sync_inventory_types();
}

void building_bazaar::on_map_start(const scenario_map_building_t& row) {
    sync_inventory_types();
    auto& d = runtime_data();
    for (const auto& stored : row.stored) {
        for (auto& slot : d.inventory) {
            if (slot.type == stored.type) {
                slot.value = stored.value;
            }
        }
    }
}

void building_bazaar::on_post_load() {
    building_impl::on_post_load();

    auto &d = runtime_data();
    sync_inventory_types();

    if (d.desired_variety < 1) {
        d.desired_variety = current_params().food_variety_target;
        if (d.desired_variety < 1) {
            d.desired_variety = 2;
        }
    }
    if (d.min_variety < 1) {
        d.min_variety = 1;
    }
    if (d.min_variety > d.desired_variety) {
        d.min_variety = d.desired_variety;
    }
}

const animation_t& building_bazaar::work_anim() const {
    const xstring &animkey = base.get_flag(e_building_fancy) ? animkeys().base_work : animkeys().fancy_work;
    return anim(animkey);
}

void building_bazaar::update_sprite_anims() {
    register_sprite_anim(work_anim());
}

bool building_bazaar::draw_ornaments_and_animations_height(painter& ctx, vec2i point, tile2i tile, color color_mask) {
    building_draw_normal_anim(ctx, point, &base, tile, work_anim(), color_mask);

    return true;
}

void building_bazaar::bind_dynamic(io_buffer* iob) {
    auto &d = runtime_data();

    iob->bind(BIND_SIGNATURE_INT16, d.market_goods.data_ptr());
    for (int16_t& demand : d.good_demands) {
        iob->bind(BIND_SIGNATURE_INT16, &demand);
    }

    uint16_t tmp = 0;
    for (int i = 0; i < INVENTORY_MAX; i++) {
        iob->bind(BIND_SIGNATURE_UINT8, &d.inventory[i].type);
        iob->bind(BIND_SIGNATURE_UINT8, &tmp);
        iob->bind(BIND_SIGNATURE_UINT16, &d.inventory[i].value);
    }

    iob->bind(BIND_SIGNATURE_UINT8, &d.fetch_inventory_id);

    iob->bind_u8(d.desired_variety);
    iob->bind_u8(d.min_variety);

    iob->bind(BIND_SIGNATURE_INT16, &d.second_trader_id);
}
