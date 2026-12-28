#include "building_barracks.h"

#include "io/io_buffer.h"
#include "js/js_register.h"

BUILDING_RUNTIME_DATA_IMPL(building_recruiter)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_recruiter);

int building_recruiter::get_priority() {
    return runtime_data().priority;
}

void building_recruiter::set_priority(int v) {
    runtime_data().priority = v;
}

void building_recruiter::bind_dynamic(io_buffer* iob) {
    auto &d = runtime_data();
    iob->bind(BIND_SIGNATURE_UINT8, &d.priority);
}
