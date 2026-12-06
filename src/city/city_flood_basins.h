#pragma once

#include <cstdint>
#include <vector>

struct flood_basins_t {
    struct basin_t {
        uint16_t id = 0;
        int area = 0;
    };

    std::vector<basin_t> basins;

    void reset();
    void rebuild();
    int count() const { return (int)basins.size(); }
    int area(uint16_t basin_id) const;
    int farm_count(uint16_t basin_id) const;
    int breach_perimeter(int max_tiles, int* first_breach_offset = nullptr);
    void breach_by_destructive_flood();

private:
    struct crest_step_t {
        int offset;
        uint8_t dike_run;
    };

    std::vector<int> component;
    std::vector<int> fill_queue;
    std::vector<crest_step_t> crest_queue;
    std::vector<uint8_t> best_crest_run;
    std::vector<uint8_t> in_component;
    std::vector<int> touched;

    int fill_component(int seed_offset);
    bool dikes_seal_component();
};

flood_basins_t& flood_basins();
