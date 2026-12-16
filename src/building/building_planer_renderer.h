#pragma once

#include "building_type.h"
#include "core/point.h"
#include "building_fwd.h"
#include "building/construction/ghost_painter.h"
#include "building/construction/placement_rules.h"
#include "js/js_register.h"

class build_planner;
struct painter;

struct building_planer_renderer : placement_rules, ghost_painter {
    static const building_planer_renderer dummy;
    virtual bool ghost_allow_tile(build_planner &p, tile2i tile) const;
    virtual uint32_t ghost_ignore_terrain(build_planner &p, tile2i tile) const { return 0; }
    virtual bool can_construction_start(build_planner &p, tile2i start) const;
    virtual int setup_orientation(int orientation) const { return orientation; }
    virtual void setup_build(build_planner &planer) const {}
    virtual void setup_preview_graphics(build_planner &planer) const;
    virtual int setup_building_variant(e_building_type type, tile2i tile, int variant) const;
    virtual int next_building_variant(e_building_type type, tile2i tile, int variant) const;
    virtual int update_relative_orientation(build_planner &p, tile2i tile, int global_orientation) const;
    virtual int update_building_variant(build_planner &p) const;
    virtual int construction_update(build_planner &p, tile2i start, tile2i end) const;
    virtual int construction_place(build_planner &p, tile2i tile, tile2i end, int orientation, int variant) const;
    virtual void ghost_preview(build_planner &p, painter &ctx, tile2i tile, tile2i end, vec2i pixel) const;
    virtual void ghost_blocked(build_planner &p, painter &ctx, tile2i tile, tile2i end, vec2i pixel, bool fully_blocked) const;
    virtual int can_place(build_planner &p, tile2i tile, tile2i end, int state) const;
    virtual int finalize_check(build_planner &p, tile2i tile, tile2i end, int state) const;
    virtual bool monument_slot_free(build_planner& p) const override;
    virtual bool is_need_flag(build_planner &p, e_building_need_rules flag) const;
    virtual void collect_site(build_planner& p, tile2i end) const {}
    virtual int finalize_cost(build_planner& p, int cost) const { return cost; }

    static void register_model(e_building_type e, const building_planer_renderer &p);
    static void unregister_model(e_building_type e);
    static const building_planer_renderer &get(e_building_type e);

protected:
    template<typename T>
    void es_t(const T &ev, pcstr building_name, pcstr func) const {
        js_event(ev, building_name, func);
    }
};
inline const placement_rules& placement_rules_of(e_building_type e) {
    return building_planer_renderer::get(e);
}

inline const ghost_painter& ghost_painter_of(e_building_type e) {
    return building_planer_renderer::get(e);
}
