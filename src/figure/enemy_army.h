#pragma once

#include "core/buffer.h"
#include "grid/point.h"
#include <array>

struct enemy_army {
    uint8_t army_id;
    uint8_t formation_id;
    uint8_t layout;
    tile2i home;
    tile2i destination;
    uint16_t destination_building_id;
    uint8_t num_batalions;
    bool ignore_pharaoh_soldiers;
    uint8_t buildings_to_destroy;  // 0 - unlimited
    uint8_t buildings_destroyed;
    uint16_t want_money;  // 0 - unlimited
    uint16_t grab_money;
    char reserved_[72];
};

struct enemy_army_in_city_t {
    int enemy_formations;
    int enemy_strength;
    int batlion_formations;
    int batalion_strength;

    int days_since_pharaoh_influence_calculation;

    void clear(void) {
        enemy_formations = 0;
        enemy_strength = 0;
        batlion_formations = 0;
        batalion_strength = 0;
        days_since_pharaoh_influence_calculation = 0;
    }

    void calculate_kingdome_influence();
};

struct enemy_armies_t {   
    enum {
        MAX_ENEMY_ARMIES = 120,
    };

    void clear();

    std::array<enemy_army, MAX_ENEMY_ARMIES> data;
    enemy_army_in_city_t in_city;
    const enemy_army& get(uint8_t invasion_id);
    enemy_army* get_editable(uint8_t invasion_id);
    void clear_formations(void);
    void clear_ignore_pharaoh_soldiers();

    void totals_clear();
    void totals_add_batalion_formation(int strength);
    void totals_add_enemy_formation(int strength);
    int total_enemy_formations() const;
    bool is_stronger_than_batalions() const;
};

enemy_armies_t& enemy_armies();
