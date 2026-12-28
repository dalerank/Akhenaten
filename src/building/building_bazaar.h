#pragma once

#include "game/resource.h"
#include "building/building.h"

class building_bazaar : public building_impl {
public:
    BUILDING_METAINFO(BUILDING_BAZAAR, building_bazaar, building_impl)
    virtual building_bazaar *dcast_bazaar() override { return this; }

    struct static_params : public building_static_params {
        uint8_t fancy_treshold_desirability;
        uint8_t minimal_pick_food_amount;
        uint8_t food_variety_target; // Slice B: prefer foods until this many food slots stocked
        std::array<uint16_t, 4> pick_food_below;
    } BUILDING_STATIC_DATA_T;

    struct runtime_data_t {
        resource_value inventory[8];
        std::array<int16_t, INVENTORY_MAX_GOOD - INVENTORY_MIN_GOOD> good_demands;
        short fetch_inventory_id;
        sbitarray16 market_goods;
        // FM3: per-bazaar variety orders (flag ON). Seeded from food_variety_target.
        uint8_t desired_variety;
        uint8_t min_variety;
        // OG: second roaming trader while desirability > fancy threshold (not a figure slot).
        int16_t second_trader_id;
    } BUILDING_RUNTIME_DATA_T;

    virtual void on_create(int orientation) override;
    virtual void on_post_load() override;
    virtual void on_map_start(const scenario_map_building_t& row) override;
    virtual void update_month() override;
    void sync_inventory_types();
    virtual void update_graphic() override;
    virtual bool draw_ornaments_and_animations_height(painter &ctx, vec2i point, tile2i tile, color color_mask) override;
    virtual void update_sprite_anims() override;
    const animation_t& work_anim() const;
    virtual void bind_dynamic(io_buffer* iob) override;

    int16_t second_trader_id() const { return runtime_data().second_trader_id; }

    static bool is_active_market_buyer(figure *f);

    uint16_t get_idx_amount(uint8_t index) const { return runtime_data().inventory[index].value; }
    uint16_t get_resource_amount(e_resource res) const;
    int max_food_stock();
    int max_goods_stock();
    int food_types_in_inventory() const;
    uint8_t desired_variety() const;
    uint8_t min_variety() const;
    void set_desired_variety(uint8_t value);
    void set_min_variety(uint8_t value);
    bool idx_accepted(uint8_t index) const;
    bool res_accepted(e_resource res) const;
    void toggle_res_accepted(e_resource index);
    void unaccept_all_goods();
    inline int allow_food_types() const { return 4; }
};
ANK_CONFIG_PROPERTY(building_bazaar::runtime_data_t, desired_variety, min_variety)
ANK_CONFIG_STRUCT(building_bazaar::static_params, fancy_treshold_desirability, minimal_pick_food_amount,
  food_variety_target, pick_food_below)
