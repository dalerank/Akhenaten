#pragma once

#include "figuretype/figure_das.h"

class figure_shipwreck : public figure_das_hooks<figure_impl> {
public:
    FIGURE_METAINFO(FIGURE_SHIPWRECK, figure_shipwreck)
    figure_shipwreck(figure* f) : figure_das_hooks(f) {}

    virtual bool window_info_image(int& image_id) override;

    static void create(tile2i tile);
};
