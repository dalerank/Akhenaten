#include "mission.h"

#include "core/log.h"
#include "das/das_vm.h"
#include "game/player_profile.h"
#include "core/config_registry.h"

#include <algorithm>

const e_campaign_tokens_t ANK_CONFIG_ENUM(e_campaign_tokens);

missions_t& missions() {
    static missions_t instance;
    return instance;
}

static das_table_reset reset_campaigns([] { missions().clear(); });

void missions_t::clear() {
    for (auto& campaign : campaigns) {
        campaign.num_steps = 0;
    }
    num_campaigns = 0;
    custom_maps.clear();
}

void missions_t::add_campaign(e_campaign id, const std::vector<int>& scenarios, const xstring& hint) {
    if (id < CAMPAIGN_PHARAOH_PREDYNASTIC || id >= CAMPAIGN_PERIOD_COUNT) {
        logs::warn("[campaigns] \"%s\" has no valid campaign (%d)", hint.c_str(), (int)id);
        return;
    }

    auto& campaign = campaigns[id];
    if (campaign.num_steps > 0) {
        logs::warn("[campaigns] %s is listed twice, \"%s\" ignored", e_campaign_tokens.name(id), hint.c_str());
        return;
    }
    if (scenarios.size() > MAX_MISSION_STEPS) {
        logs::warn("[campaigns] \"%s\" has more than %d missions", hint.c_str(), (int)MAX_MISSION_STEPS);
        return;
    }

    for (const int scenario_id : scenarios) {
        campaign.steps[campaign.num_steps++] = {scenario_id, id};
    }
    num_campaigns = std::max<int>(num_campaigns, id + 1);
}

void missions_t::add_custom_map(int scenario_id, const xstring& filename) {
    custom_maps[filename] = scenario_id;
}

int missions_t::find_custom_map(const xstring& filename) const {
    const auto it = custom_maps.find(filename);
    return it != custom_maps.end() ? it->second : -1;
}

int missions_t::custom_map_scenario(const xstring& filename) const {
    const int scenario_id = find_custom_map(filename);
    verify_no_crash(scenario_id >= 0 && "no custom scenario config");
    return scenario_id;
}

int missions_t::campaign_count() const {
    return num_campaigns;
}

missions_t::campaign_mission_id missions_t::find_in_campaigns(int scenario_id) const {
    for (int c = 0; c < num_campaigns; ++c) {
        auto campaign = &campaigns[c];
        for (int i = 0; i < campaign->num_steps; ++i) {
            auto step = &campaign->steps[i];
            if (step->scenario_id == scenario_id) {
                return { c, i };
            }
        }
    }
    return { -1, -1 };
}

const mission_step_t* missions_t::campaign_step(int campaign_id, int step_index) const {
    if (campaign_id < 0 || campaign_id >= num_campaigns)
        return nullptr;
    auto campaign = &campaigns[campaign_id];
    if (step_index < 0 || step_index >= campaign->num_steps)
        return nullptr;
    return &campaign->steps[step_index];
}

const mission_step_t* missions_t::scenario_step(int scenario_id) const {
    campaign_mission_id m = find_in_campaigns(scenario_id);
    return campaign_step(m.campaign_id, m.step_index);
}

int missions_t::scenario_campaign_id(int scenario_id) const {
    if (scenario_id < SCENARIO_NULL || scenario_id >= SCENARIO_MAX) {
        return CAMPAIGN_NULL;
    }

    auto step = scenario_step(scenario_id);
    if (step != nullptr) {
        return step->campaign_id;
    }

    return CAMPAIGN_NULL;
}

bool game_scenario_beaten(int scenario_id) {
    if (scenario_id < 0 || scenario_id >= SCENARIO_MAX)
        return false;
    return player_profile().beaten(scenario_id);
}
