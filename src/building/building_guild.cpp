#include "building/building_guild.h"

#include "io/io_buffer.h"
#include "core/object_property.h"
#include "das/das_vm.h"

constexpr uint16_t MAX_PROGRESS_GUILD = 400;

BUILDING_RUNTIME_DATA_IMPL(building_guild)

void building_guild::bind_dynamic(io_buffer* iob) {
    iob->bind____skip(26);
    iob->bind____skip(56);

    auto &d = runtime_data();
    iob->bind(BIND_SIGNATURE_UINT8, &d.max_walkers);
    iob->bind____skip(2);
    iob->bind____skip(2);
}

void building_guild::on_create(int orientation) {
    building_impl::on_create(orientation);

    if (base.progress_max <= 0) {
        base.progress_max = MAX_PROGRESS_GUILD;
    }
}

building* building_guild::find_statue_task() {
    const int statue_id = das_vm().script_call("statue_to_serve").as_int32();
    return statue_id > 0 ? building_get(statue_id) : nullptr;
}
