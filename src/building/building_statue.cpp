#include "building_statue.h"

#include "building/building.h"
#include "game/game_config.h"
#include "game/resource.h"
#include "io/io_buffer.h"
#include "js/js_register.h"

BUILDING_RUNTIME_DATA_IMPL(building_statue)

// Guild workers tending statues is a remake addition; OG statues need no service.
bool building_statue::guild_service_enabled() {
    return game_features::gameplay_change_guild_statue_service.to_bool();
}

void building_statue::bind_dynamic(io_buffer* iob) {
    auto &d = runtime_data();

    iob->bind____skip(38);
    iob->bind____skip(1);
    iob->bind____skip(10);
    iob->bind(BIND_SIGNATURE_UINT8, &d.service);
    iob->bind(BIND_SIGNATURE_UINT8, &d.statue_offset);
    iob->bind____skip(1);
    iob->bind(BIND_SIGNATURE_UINT8, &d.variant);

    for (int i = 0; i < RESOURCES_MAX; i++) {
        iob->bind(BIND_SIGNATURE_UINT8, &d.resources_pct[i]);
    }
}

void building_statue::add_workers(figure_id fid) {
    base.set_figure(0, fid);
}
