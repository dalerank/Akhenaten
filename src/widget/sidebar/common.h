#pragma once

#include "graphics/elements/menu.h"
#include "graphics/image_desc.h"
#include "core/vec2i.h"

constexpr int SIDEBAR_MAIN_SECTION_HEIGHT = 450;

int sidebar_common_get_height(void);
void sidebar_common_draw_relief(vec2i offset, image_desc desc);

