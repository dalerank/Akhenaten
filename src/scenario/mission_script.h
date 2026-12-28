#pragma once

#include "core/settings_vars.h"
#include "core/svector.h"
#include "game/mission.h"
#include "scenario/mission_config.h"
#include "scenario/mission_timeline.h"

#include <memory>

struct mission_script_t {
    using ptr = std::shared_ptr<const mission_script_t>;

    mission_config_t config;
    mission_timeline_t timeline;
    settings_vars_t vars;
    bool enable_scenario_events = false;
    svector<event_ph_t, MAX_EVENTS> events;

    static bool exists(int id);
    static bool js_exists(int id);
    static ptr find(int id);
    static ptr find(const mission_id_t& id) { return find(id._id); }

    int trade_route(const xstring& city) const;
    void build_events();
    bool read_js(int id);

private:
    void read_js_card(archive arch);
    void read_js_level(archive arch);
    void read_js_points(archive arch);
    void read_js_empire(archive arch);
};
