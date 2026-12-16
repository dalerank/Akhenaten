#pragma once

#include "building/building_industry.h"

#include <array>

enum {
    SHIPYARD_REPAIR_QUEUES = 10,
};

class building_shipyard : public building_impl {
public:
    BUILDING_METAINFO(BUILDING_SHIPWRIGHT, building_shipyard, building_impl)

    virtual building_shipyard *dcast_shipyard() override { return this; }

    struct static_params : public building_static_params {
        int warship_progress_cost;
        int transport_progress_cost;
        int fishingboat_progress_cost;
    } BUILDING_STATIC_DATA_T;

    struct runtime_data_t {
        e_figure_type process_type;
        bool reparing;
        figure_id repair_fid;
        uint8_t queue_slot; // 1-based index into shipyard_repair_queues(); 0 = none
    } BUILDING_RUNTIME_DATA_T;

    virtual void on_create(int orientation) override;
    virtual void on_place(int orientation, int variant) override;
    virtual void on_place_update_tiles(int orientation, int variant) override;
    virtual void on_destroy() override;
    virtual void on_post_load() override;
    virtual void update_day() override;
    virtual void update_month() override;
    virtual void update_graphic() override;
    virtual void update_count() const override;
    virtual void spawn_figure() override;
    virtual void update_map_orientation(int orientation) override;
    virtual bool draw_ornaments_and_animations_height(painter &ctx, vec2i point, tile2i tile, color mask) override;
    virtual void bind_dynamic(io_buffer* iob) override;
    virtual bool add_resource(e_resource resource, int amount, figure_id fid = 0) override;

    int repair_queue_size() const;
    bool pop_repair_order(figure_id &out_fid);
    static bool has_wharf_without_boat(e_figure_type boat_type);
    bool should_cancel_order(int timber_amount) const;
    void take_order(int timber_amount);
};

class shipyard_repair_queues_t {
public:
    using waiting_t = svector<figure_id, 64>;

    void clear();
    void add(building_id bid);
    void remove(building_id bid);
    int size(building_id bid) const;
    int find_best_dock(figure_id fid);
    bool queue_ship(figure_id fid, building_id bid);
    void leave(figure_id fid);

    waiting_t* waiting(uint8_t queue_slot);
    const waiting_t* waiting(uint8_t queue_slot) const;

private:
    struct queue_t {
        bool in_use = false;
        building_id bid = 0;
        waiting_t waiting;
    };

    void reset_queue(queue_t& q, bool in_use, building_id bid);

    std::array<queue_t, SHIPYARD_REPAIR_QUEUES> _queues;
};

shipyard_repair_queues_t& shipyard_repair_queues();

ANK_CONFIG_STRUCT(building_shipyard::static_params,
    warship_progress_cost, transport_progress_cost, fishingboat_progress_cost)

ANK_CONFIG_PROPERTY(building_shipyard::runtime_data_t, process_type, reparing, repair_fid)
