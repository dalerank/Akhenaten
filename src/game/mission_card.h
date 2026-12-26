#pragma once

#include "core/image_desc.h"
#include "core/svector.h"
#include "core/vec2i.h"
#include "core/xstring.h"

#include <unordered_map>

struct mission_branch_t {
    int id = -1;
    image_desc image;
    vec2i tooltip;
    vec2i pos;
};

struct mission_card_t {
    bool found = false;
    int next_mission = 0;
    xstring briefing_speech;
    xstring victory_speech;
    xstring selection_title;
    vec2i choice_title;
    image_desc choice_background;
    image_desc choice_image;
    vec2i choice_image_pos;
    svector<mission_branch_t, 4> choice;
};

struct mission_cards_t {
    int fork_host = -1;

    const mission_card_t& get(int scenario_id);
    void clear() { cards.clear(); }

private:
    std::unordered_map<int, mission_card_t> cards;
};

mission_cards_t& mission_cards();
