#include "game/mission_card.h"

#include "core/archive.h"
#include "game/mission.h"
#include "js/js_register.h"

mission_cards_t& mission_cards() {
    static mission_cards_t instance;
    return instance;
}

void ANK_REGISTER_CONFIG_ITERATOR(config_load_mission_cards) {
    mission_cards().clear();
}

const mission_card_t& mission_cards_t::get(int scenario_id) {
    const auto [it, added] = cards.try_emplace(scenario_id);
    mission_card_t& card = it->second;
    if (!added) {
        return card;
    }

    g_config_arch.r_section(mission_id_t(scenario_id), [&card](archive arch) {
        card.found = true;
        card.next_mission = arch.r_int("next_mission");
        card.selection_title = arch.r_string("selection_title");
        card.choice_title = arch.r_vec2i("choice_title");
        card.choice_image_pos = arch.r_vec2i("choice_image1_pos");
        arch.r_desc("choice_background", card.choice_background);
        arch.r_desc("choice_image1", card.choice_image);
        arch.r_section("sounds", [&card](archive sounds) {
            card.briefing_speech = sounds.r_string("briefing");
            card.victory_speech = sounds.r_string("victory");
        });
        arch.r_array("choice", [&card](archive branch) {
            if (card.choice.full()) {
                return;
            }
            mission_branch_t& item = card.choice.emplace_back();
            item.id = branch.r_int("id", SCENARIO_NULL);
            item.tooltip = branch.r_vec2i("tooltip");
            item.pos = branch.r_vec2i("pos");
            branch.r_desc("image", item.image);
        });
    });
    return card;
}
