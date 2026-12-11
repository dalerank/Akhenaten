#pragma once

#include "building/building_type.h"
#include "core/archive.h"
#include "grid/point.h"

struct ai_governor_settings_t {
    bool clear_ruins;
    bool cover_fire;
    bool cover_collapse;
    bool build_housing;
    int target_population;
    int min_funds;
    int fire_risk;
    int collapse_risk;
    int cover_radius;
    int place_radius;
    int housing_room;
    int lots_per_day;
    int ruins_per_day;
    int sites_per_day;
};
ANK_CONFIG_STRUCT(ai_governor_settings_t, clear_ruins, cover_fire, cover_collapse, build_housing, target_population,
  min_funds, fire_risk, collapse_risk, cover_radius, place_radius, housing_room, lots_per_day, ruins_per_day,
  sites_per_day)
ANK_CONFIG_PROPERTY(ai_governor_settings_t, clear_ruins, cover_fire, cover_collapse, build_housing, target_population,
  min_funds, fire_risk, collapse_risk, cover_radius, place_radius, housing_room, lots_per_day, ruins_per_day,
  sites_per_day)

class ai_governor_t {
public:
    void reset();
    void loaded(bool active);
    void after_tick();

    ai_governor_settings_t& settings();
    bool active() const { return _active; }
    void set_active(bool active);

private:
    void load_settings();
    bool can_spend() const;
    bool enter_build_mode(e_building_type type);
    bool place_at(e_building_type type, tile2i tile);
    tile2i place_near(e_building_type type, tile2i center, int radius);
    bool covered(tile2i tile, e_building_type type) const;
    void clear_ruins();
    void cover_risks(bool fire);
    void build_housing();

    template <typename... Args>
    void report(pcstr fmt, const Args&... args) const;

    ai_governor_settings_t _settings = {};
    bool _settings_pending = true;
    bool _active = false;
    int _last_day = -1;
    int _next_house = 0;
};

ai_governor_t& ai_governor();
