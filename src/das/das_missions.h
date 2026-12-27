#pragma once

#include "core/variant.h"
#include "core/xstring.h"

#include <map>
#include <memory>
#include <string>
#include <vector>

struct das_mission_program;
struct mission_script_t;

struct das_missions_t {
    static constexpr int no_mission = -1;

    void load(pcstr scripts_folder);
    void shutdown();
    void reload();

    bool has(int id) const { return files.count(id) != 0; }
    std::vector<int> ids() const;
    std::shared_ptr<const mission_script_t> script(int id);

    void start(int id) { active = id; }
    void game_event(const xstring& name, const bvariant_map& payload);
    xstring goal_tooltip(int id);

private:
    std::map<int, std::string> files;
    std::map<int, std::unique_ptr<das_mission_program>> programs;
    int active = no_mission;

    das_mission_program* program(int id);
};

das_missions_t& das_missions();
