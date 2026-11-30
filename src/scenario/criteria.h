#pragma once

struct max_year_chunk;

class scenario_criteria_t {
public:
    int milestone_year(int percentage) const;
    void init_max_year();
    int max_year() const { return _max_game_year; }

private:
    friend struct max_year_chunk;

    int _max_game_year = 0;
};

scenario_criteria_t& scenario_criteria();
