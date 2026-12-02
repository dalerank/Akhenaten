#pragma once

#include "city_religion.h"
#include "grid/point.h"

class building;

class god_ptah_t : public city_god {
public:
    virtual void perform_major_curse() override;
    virtual void perform_minor_curse() override;
    virtual void perform_minor_blessing() override;

    bool perform_industry_destruction();
    void perform_frogs();
    bool perform_scorpions();
    bool perform_warehouse_destruction();
    bool perform_industry_restock();

private:
    static tile2i scorpion_spawn_tile(building& b);
    static int scorpion_raid_count();
    static int scorpion_raid_days();
};

extern god_ptah_t god_ptah;
