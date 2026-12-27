#pragma once

#include "core/flat_map.h"
#include "figure/figure.h"
#include "figuretype/figure_das.h"
#include "game/game_pool.h"

class figure_librarian : public figure_das_hooks<figure_impl> {
    using building_ids_set_t = flat_map<building_id, bool, 64>;
    using building_ids_set_pool_t = mission_permanent_memory_pool<building_ids_set_t, 32>;

public:
    FIGURE_METAINFO(FIGURE_LIBRARIAN, figure_librarian)
    figure_librarian(figure* f) : figure_das_hooks(f) {}

    struct runtime_data_t {
        building_ids_set_t* serviced_houses;
    } FIGURE_RUNTIME_DATA_T;

    virtual figure_librarian* dcast_librarian() override { return this; }
    virtual void on_create() override;
    virtual void on_destroy() override;
    virtual void on_post_load() override;

    bool visit_house(building_id house);

private:
    static building_ids_set_pool_t& ids_pool();
};
