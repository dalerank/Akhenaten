#include "figure_librarian.h"

#include "js/js_register.h"

REPLICATE_STATIC_PARAMS_FROM_CONFIG(figure_librarian);

figure_librarian::building_ids_set_pool_t& figure_librarian::ids_pool() {
    static building_ids_set_pool_t _inst;
    return _inst;
}

bool figure_librarian::visit_house(building_id house) {
    auto* visited = runtime_data().serviced_houses;
    if (!visited) {
        return true;
    }
    if (visited->find(house) != visited->end()) {
        return false;
    }
    visited->insert({house, true});
    return true;
}

void figure_librarian::on_create() {
    runtime_data().serviced_houses = ids_pool().create();
}

void figure_librarian::on_destroy() {
    ids_pool().release(runtime_data().serviced_houses);
}

void figure_librarian::on_post_load() {
    runtime_data().serviced_houses = ids_pool().create();
}
