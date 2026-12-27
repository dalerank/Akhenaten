#pragma once

#include "figure/figure.h"

class figure_animal : public figure_impl {
public:
    figure_animal(figure *f) : figure_impl(f) {}
    virtual figure_animal *dcast_animal() override { return this; }

    virtual void herd_moved();
    virtual void herd_rest();
    virtual void herd_scare();
    virtual void moveto(tile2i tile);
    virtual void start_raid(int days) {}

    static bool is_downed(const figure& f);
};

bool figure_herd_roost(figure *f, int step, int bias, int max_dist, int terrain_mask);