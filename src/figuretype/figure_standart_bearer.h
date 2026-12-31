#pragma once

#include "figuretype/figure_das.h"

class figure_standard_bearer : public figure_das_hooks<figure_impl> {
public:
    FIGURE_METAINFO(FIGURE_STANDARD_BEARER, figure_standard_bearer)
    figure_standard_bearer(figure* f) : figure_das_hooks(f) {}

    virtual void draw_main_sprite(painter& ctx, vec2i pixel, int highlight) override;
};
