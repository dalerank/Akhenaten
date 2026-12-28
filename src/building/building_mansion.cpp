#include "building_mansion.h"

#include "io/io_buffer.h"

BUILDING_RUNTIME_DATA_IMPL(building_mansion)

void building_mansion::bind_dynamic(io_buffer* iob) {
    auto &d = runtime_data();
    iob->bind(BIND_SIGNATURE_INT32, &d.personal_savings_storage);
}
