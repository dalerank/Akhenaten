#include "formation_layout.h"

#include "das/das_vm.h"
#include "js/js_register.h"

formation_layouts_t DAS_CONFIG_TABLE(formation_layouts);

static vec2i layout_spot(const svector<vec2i, FORMATION_LAYOUT_SPOTS>& spots, int index) {
    return index < (int)spots.size() ? spots[index] : vec2i{0, 0};
}

tile2i formation_layout_position(int layout, int index) {
    if (layout < 0 || layout >= (int)formation_layouts.rows.size()) {
        layout = 0;
    }
    if (index < 0 || index >= FORMATION_LAYOUT_SPOTS || formation_layouts.rows.empty()) {
        return tile2i(0, 0);
    }
    const vec2i p = layout_spot(formation_layouts.rows[layout].spots, index);
    return tile2i(p.x, p.y);
}

tile2i formation_layout_position_for_figure(e_figure_type type, int layout, int index) {
    if (type == FIGURE_FCHARIOTEER && layout >= 0 && layout < (int)formation_layouts.rows.size()
        && !formation_layouts.rows[layout].chariot_spots.empty() && index >= 0 && index < FORMATION_LAYOUT_SPOTS) {
        const vec2i p = layout_spot(formation_layouts.rows[layout].chariot_spots, index);
        return tile2i(p.x, p.y);
    }
    return formation_layout_position(layout, index);
}
