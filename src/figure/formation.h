#pragma once

#include "core/buffer.h"
#include "figure/figure_type.h"
#include "game/game_environment.h"
#include "building/building_type.h"
#include "core/point.h"
#include "core/tokenum.h"
#include "core/svector.h"
#include "core/archive.h"
#include "core/flat_map.h"

class figure;
class building;

struct event_player_batalion_return_home {
    int index;
};
struct event_player_batalion_set_empire_service {
    int index;
    bool value;
};
struct event_player_dispatch_distant_battle {
    int reserved;
};
struct event_player_formation_return_home {
    int formation_id;
};
struct event_player_formation_change_layout {
    int formation_id;
    int layout;
};
struct event_player_formation_move_to {
    int formation_id;
    tile2i tile;
};
constexpr uint8_t MAX_BATALIONS = 6;

enum e_batalion_recruit_type {
    BATALION_RECRUIT_NONE = 0,
    BATALION_RECRUIT_ARCHER = 1,      // fort figure type 11
    BATALION_RECRUIT_INFANTRY = 2,    // fort figure type 12 (OG LEG_AUX)
    BATALION_RECRUIT_CHARIOTEER = 3,  // fort figure type 13 (OG LEG_HEAVY)
};

enum e_batalion_recruit_constants {
    BATALION_ACADEMY_EXPERIENCE = 25,   // OG LEGION_ACADEMY_EXPERIENCE
    BATALION_MAX_EXPERIENCE = 100,      // OG LEGION_MAX_EXPERIENCE
    BATALION_SETH_TRAINING_BONUS = 10,  // OG city_military_training_bonus Seth complex
};

enum e_formation_attack_type {
    FORMATION_ATTACK_FOOD_CHAIN = 0,
    FORMATION_ATTACK_GOLD_STORES = 1,
    FORMATION_ATTACK_BEST_BUILDINGS = 2,
    FORMATION_ATTACK_TROOPS = 3,
    FORMATION_ATTACK_SIMPLE = 4,
    FORMATION_ATTACK_RANDOM = 5,

    FORMATION_ATTACK_MAX
};

enum e_formation_layout {
    FORMATION_COLUMN = 0,
    FORMATION_DOUBLE_LINE_1 = 1,
    FORMATION_DOUBLE_LINE_2 = 2,
    FORMATION_SINGLE_LINE_1 = 3,
    FORMATION_SINGLE_LINE_2 = 4,
    FORMATION_TORTOISE = 5,
    FORMATION_MOP_UP = 6,
    FORMATION_AT_REST = 7,
    FORMATION_ENEMY_MOB = 8,
    FORMATION_HERD = 9,
    FORMATION_ENEMY_DOUBLE_LINE = 10,
    FORMATION_ENEMY_WIDE_COLUMN = 11,
    FORMATION_ENEMY12 = 12,
    FORMATION_UNUSED_13 = 13,
    FORMATION_UNUSED_14 = 14,
    FORMATION_CHARGE = 15, // OG layout 0x0F after a charge

    FORMATION_LAYOUT_COUNT
};
using e_formation_layout_tokens_t = token_holder<e_formation_layout, FORMATION_COLUMN, FORMATION_LAYOUT_COUNT>;
extern const e_formation_layout_tokens_t e_formation_layout_tokens;

struct formation_state {
    int duration_halt;
    int duration_advance;
    int duration_regroup;
};

using formation_id = uint8_t;

struct formation_destination {
    bool valid;
    tile2i tile;
};

struct formation {
    enum {
        max_figures_count = 16
    };
    formation_id id;         /**< ID of the formation */
    uint8_t faction_id; /**< 1 = player, 0 = everyone else */

    /* General variables */
    bool in_use;    /**< Flag whether this entry is in use */
    bool is_herd;   /**< Flag to indicate herd */
    bool own_batalion; /**< Flag to indicate (own) legion */
    uint8_t batalion_id; /**< Batalion ID (0-8 for own troops) */
    e_formation_layout layout;
    uint8_t direction;
    uint8_t orientation;

    int16_t morale;
    uint8_t months_from_home;
    uint8_t months_low_morale;
    uint8_t ticks_without_target; // OG: > 48 enemy updates without a target building -> rout
    uint8_t months_very_low_morale;

    /* Figures */
    e_figure_type figure_type;              /**< Type of figure in this formation */
    uint8_t num_figures;                    /**< Current number of figures in the formation */
    uint8_t max_figures;                    /**< Maximum number of figures */
    std::array<uint16_t, max_figures_count> figures;    /**< Figure IDs */
    int16_t total_damage;                   /**< Total damage of all figures added */
    int16_t max_total_damage;               /**< Maximum total damage of all figures added */

    /* Position */
    tile2i tile;
    tile2i home;
    uint16_t building_id;
    tile2i standard_tile;
    uint16_t standard_figure_id;
    tile2i destination;
    uint16_t destination_building_id;

    /* Movement */
    int16_t wait_ticks;
    bool is_halted;
    int8_t recent_fight;
    uint8_t unknown_fired;
    int16_t missile_fired;
    int16_t missile_attack_timeout;
    int16_t missile_attack_formation_id;

    /* Legion-related */
    bool empire_service;        /**< Flag to indicate this batalion is selected for empire service */
    uint8_t in_distant_battle;     /**< Flag to indicate this batalion is away in a distant battle */
    // OG formation.request_event_id (−1 = none). Links legion to a kingdom troop request.
    int16_t request_event_id;
    int16_t cursed_by_seth;        /**< Flag to indicate this batalion is cursed */
    uint8_t has_military_training; /**< Flag to indicate this batalion has had military training */
    uint8_t batalion_recruit_type;   /**< Recruit type: none if this batalion is fully occupied */
    uint8_t reseach_radius;
    uint8_t herd_point;
    bool is_at_fort;            /**< Flag to indicate this batalion is resting at the fort */
    int16_t ship_figure_id; /**< OG ship_figure_id: transport ship carrying this legion (0 = none) */

    /* Enemy-related */
    e_enemy_type enemy_type;
    int enemy_batalion_index;
    e_formation_attack_type attack_type;
    int invasion_id;
    int invasion_sequence;
    formation_state enemy_state;

    /* Herd-related */
    uint8_t herd_direction;
    uint8_t failed_creation_count;
    uint8_t herd_spawn_delay;
    uint16_t experience;

    struct {
        e_formation_layout layout;
        tile2i home;
    } prev;

    void set_destination(tile2i tile) { destination = tile; }
    void set_destination_building(tile2i tile, int building_id);
    bool has_low_morale();
    void change_morale(int amount);
    void update_morale_after_death();
    void record_missile_fired() { missile_fired = 6; }
    void record_missile_attack(int from_formation_id);
    void record_fight() { recent_fight = 6; }
    void decrease_monthly_counters();
    void clear_monthly_counters();
    void change_layout(e_formation_layout new_layout);
    void restore_layout();
    void move_to(tile2i target);
    void return_home();
    formation_destination free_spot_near(tile2i target) const;
    const bool valid() const { return id != 0; }

    svector<figure *, max_figures_count> valid_figures();
};
ANK_CONFIG_PROPERTY(formation,
    in_use, batalion_id, figure_type,
    num_figures, morale, experience,
    total_damage, max_total_damage, cursed_by_seth,
    is_at_fort, home, in_distant_battle, request_event_id,
    empire_service, ship_figure_id);

using attacked_buildings = flat_map<building_id, bool, 32>;

struct formations_t {
    void clear_all();
    void clear(int formation_id);

    uint8_t num_batalions;

    std::array<formation, MAX_FORMATIONS> formations;

    formation* get(int formation_id);
    formation *get_from_herd(int index);
    formation_id get_battalion_id_from_index(int sequence_index);

    void calculate_figures();
    void calculate_batalion_totals();
    void dispatch_batalions_to_distant_battle();
    int dispatch_batalion_to_distant_battle(formation *m);
    void batalions_update();

    void update_enemy_formation(formation* m, int* target_found);

    void enemy_update();

    formation* create_herd(e_figure_type figure_type, tile2i tile, int num_animals);
    int create_enemy(e_figure_type figure_type, tile2i tile, e_formation_layout layout, int orientation,
      e_enemy_type enemy_type, e_formation_attack_type attack_type, int invasion_id, int invasion_sequence);
    formation* get_free(int start_index);

    template <typename F>
    void foreach (F func) {
        for (int i = 1; i < MAX_FORMATIONS; i++) {
            if (formations[i].in_use) {
                func(&formations[i]);
            }
        }
    }

    template <typename T, typename F>
    void get_if(T& arr, F func) {
        foreach ([&](formation* m) {
            if (func(m)) {
                arr.push_back(m);
            }
        })
            ;
    }

    int grid_offset_for_invasion(int invasion_sequence) const;
    void kingdome_pause();
    void kingdome_retreat();
    int num_forts() const;
    int max_forts() const;

    void update_monthly_morale_at_rest();
    int add_figure(int formation_id, int figure_id, int deployed, int damage, int max_damage);
    void move_herds_away(tile2i tile);
    void update_all(bool skip_morale);

    bool batalion_recruits_needed() const;
    void update_batalion_recruit_status(building* fort);
    bool curse_batalion();
    formation_id batalion_at(tile2i tile) const;
    int batalion_at_building(int grid_offset) const;
    int rioter_target_building(int* x_tile, int* y_tile) const;

private:
    int free_index(int start_index) const;
    int create(e_figure_type figure_type, e_formation_layout layout, int orientation, tile2i tile);
    void change_all_morale(int legion, int enemy);
    void update_monthly_morale_deployed();
    void clear_figures();
    void update_direction(formation& f, int first_figure_direction);
    void update_directions();
    void set_legion_max_figures();
    void decrease_soldiers_damage();

    static void find_target_building(const formation* m, const svector<e_building_type, 100>& list, int& best_index,
      int& best_distance, building_id& best_id);
    static bool set_enemy_target_building(formation* m);
    static void set_native_target_building(formation* m);
    static void set_enemy_figures_to_initial(const formation* m);
    static void seth_kill_enemies();
    void update_enemy_movement(formation* m, int target_found);
};

formations_t& formations();
