#pragma once

#include "city_religion.h"
#include "grid/point.h"

class building;

class god_bast_t : public city_god {
public:
    virtual void perform_major_curse() override;
    virtual void perform_minor_curse() override;
    virtual void perform_minor_blessing() override;

    bool perform_houses_destruction();
    bool perform_lions();
    void perform_malaria_plague();
    void perform_festival_for_other_gods();

private:
    static tile2i lion_spawn_tile(building& b);
    static int lion_raid_count();
    static int lion_raid_days();
};

extern god_bast_t god_bast;
