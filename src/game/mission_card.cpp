#include "game/mission_card.h"

#include "core/config_registry.h"
#include "scenario/mission_script.h"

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

    if (const mission_script_t::ptr script = mission_script_t::find(scenario_id)) {
        const mission_config_t& config = script->config;
        card.found = true;
        card.next_mission = config.next_mission;
        card.briefing_speech = config.briefing_speech;
        card.victory_speech = config.victory_speech;
        card.selection_title = config.title;
        card.choice_title = config.choice_title;
        card.choice_background = config.choice_background;
        card.choice_image = config.choice_image;
        card.choice_image_pos = config.choice_image_pos;
        for (const mission_choice_t& branch : config.choice) {
            card.choice.push_back({branch.id, branch.image, branch.tooltip, branch.pos});
        }
    }
    return card;
}
