#include "figure/enemy_army_chunks.h"

#include "figure/enemy_army.h"
#include "io/io_buffer.h"

void iob_enemy_armies_stats_chunk::bind_data(io_buffer* iob) {
    iob->bind_i32(g_enemy_army_in_city.enemy_formations);
    iob->bind_i32(g_enemy_army_in_city.enemy_strength);
    iob->bind_i32(g_enemy_army_in_city.batlion_formations);
    iob->bind_i32(g_enemy_army_in_city.batalion_strength);
    iob->bind_i32(g_enemy_army_in_city.days_since_pharaoh_influence_calculation);
    iob->bind____skip(256);

    auto& armies = enemy_armies().data;
    for (int i = 0; i < enemy_armies_t::MAX_ENEMY_ARMIES; i++) {
        iob->bind_u8(armies[i].formation_id);
        iob->bind_tile(armies[i].home);
        iob->bind_u8(armies[i].layout);
        iob->bind_tile(armies[i].destination);
        iob->bind_u16(armies[i].destination_building_id);
        iob->bind_u8(armies[i].num_batalions);
        iob->bind_bool(armies[i].ignore_pharaoh_soldiers);
        iob->bind_u8(armies[i].buildings_to_destroy);
        iob->bind_u8(armies[i].buildings_destroyed);
        iob->bind_u16(armies[i].want_money);
        iob->bind_u16(armies[i].grab_money);
        iob->bind____skip(64);
    }
}

void iob_enemy_armies_stats_chunk::load_defaults() {
    // saves older than v170 carry no army stats at all
    g_enemy_army_in_city = {};
    enemy_armies().clear();
}
