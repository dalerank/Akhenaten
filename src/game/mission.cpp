#include "mission.h"

#include "core/archive.h"
#include "core/log.h"
#include "core/svector.h"
#include "game/player_profile.h"
#include "js/js_register.h"

#include <algorithm>

const e_campaign_tokens_t ANK_CONFIG_ENUM(e_campaign_tokens);

struct campaign_row {
    e_campaign campaign;
    svector<int16_t, missions_t::MAX_MISSION_STEPS> missions;
    xstring hint;
};
ANK_CONFIG_STRUCT(campaign_row, campaign, missions, hint)

missions_t& missions() {
    static missions_t instance;
    return instance;
}

void ANK_REGISTER_CONFIG_ITERATOR(config_load_campaigns) {
    missions().load_config();
}

void missions_t::load_config() {
    svector<campaign_row, MAX_MISSION_CAMPAIGNS> rows;
    g_config_arch.r("campaigns", rows);

    for (auto& campaign : campaigns) {
        campaign.num_steps = 0;
    }
    num_campaigns = 0;

    for (const campaign_row& row : rows) {
        if (row.campaign < CAMPAIGN_PHARAOH_PREDYNASTIC || row.campaign >= CAMPAIGN_PERIOD_COUNT) {
            logs::warn("[campaigns] row \"%s\" has no valid campaign (%d)", row.hint.c_str(), (int)row.campaign);
            continue;
        }

        auto& campaign = campaigns[row.campaign];
        if (campaign.num_steps > 0) {
            logs::warn("[campaigns] %s is listed twice, row \"%s\" ignored", e_campaign_tokens.name(row.campaign),
              row.hint.c_str());
            continue;
        }

        for (const int16_t scenario_id : row.missions) {
            mission_step_t& step = campaign.steps[campaign.num_steps++];
            step.scenario_id = scenario_id;
            step.campaign_id = row.campaign;
        }
        num_campaigns = std::max<int>(num_campaigns, row.campaign + 1);
    }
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

int missions_t::first_mission_in_campaign(int campaign_id) const {
    if (campaign_id < CAMPAIGN_PHARAOH_PREDYNASTIC || campaign_id >= num_campaigns)
        return SCENARIO_NULL;

    auto campaign = &campaigns[campaign_id];
    return campaign->num_steps > 0 ? campaign->steps[0].scenario_id : SCENARIO_NULL;
}

bool game_scenario_beaten(int scenario_id) {
    if (scenario_id < 0 || scenario_id >= SCENARIO_MAX)
        return false;
    return player_profile().beaten(scenario_id);
}
