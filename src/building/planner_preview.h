#pragma once

#include "core/point.h"
#include "core/vec2i.h"

class build_planner;
struct painter;

struct das_planner_preview {
    build_planner& planner;
    painter* ctx;
    tile2i tile;
    vec2i pixel;
    bool allow;
    int variant = 0;
    int state = 0;
    tile2i start = tile2i::invalid;
    int items = 0;
    int cost = 0;
};
