#pragma once

#include "figuretype/figure_das.h"

class building;

class figure_plagued_citizen : public figure_das_hooks<figure_impl> {
public:
    FIGURE_METAINFO(FIGURE_PLAGUED_CITIZEN, figure_plagued_citizen)
    figure_plagued_citizen(figure* f) : figure_das_hooks(f) {}

    virtual void figure_dying_action() override;
    virtual bool ignores_roadblocks() const override { return true; }

    static int create_at_house(building& house);
    static bool cure_on_meeting(figure& f, figure& opponent);
    static int cure_nearby(tile2i tile, int radius = 1);
};
