#include "core/profiler.h"
#include "game/mission.h"
#include "core/script_native.h"
#include "scenario/scenario.h"
#include "scenario/scenario_invasion.h"

int __game_campaign_count() {
    return missions().campaign_count();
}
ANK_FUNCTION(__game_campaign_count)

int __game_campaign_has_mission_step(int campaign_id, int step_index) {
    return missions().campaign_step(campaign_id, step_index) ? 1 : 0;
}
ANK_FUNCTION(__game_campaign_has_mission_step)

// Raw scenario_id for a campaign step. Missing step → -1. A choicescreen placeholder
// also stores scenario_id=-1 — callers must use has_mission_step and continue, not break
// (OG free_play skips invalid links and keeps walking the period).
int __game_campaign_mission_step_scenario_id(int campaign_id, int step_index) {
    const mission_step_t* d = missions().campaign_step(campaign_id, step_index);
    if (!d) {
        return -1;
    }
    return d->scenario_id;
}
ANK_FUNCTION(__game_campaign_mission_step_scenario_id)

int __game_scenario_invasion_count() {
    return invasions().count();
}
ANK_FUNCTION(__game_scenario_invasion_count)

int __game_mission_scenario_beaten(int scenario_id) {
    return game_scenario_beaten(scenario_id) ? 1 : 0;
}
ANK_FUNCTION(__game_mission_scenario_beaten)
