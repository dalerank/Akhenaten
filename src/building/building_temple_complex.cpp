#include "building_temple_complex.h"

#include "io/io_buffer.h"
#include "core/config_registry.h"

BUILDING_RUNTIME_DATA_IMPL(building_temple_complex)

REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_temple_complex_osiris);
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_temple_complex_ra);
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_temple_complex_ptah);
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_temple_complex_seth);
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_temple_complex_bast);

vec2i building_temple_complex::site_offset(int orientation) {
    switch (orientation) {
    case 0:
        return {-2, -10};
    case 1:
        return {0, -2};
    case 2:
        return {-2, 0};
    case 3:
        return {-10, -2};
    }
    return {0, 0};
}

building_temple_complex::area_t building_temple_complex::decor_area(tile2i main_tile, int orientation) {
    const tile2i origin = main_tile.shifted(site_offset(orientation));
    if (orientation < 0 || orientation > 3) {
        return {origin, {0, 0}};
    }
    return {origin, orientation % 2 ? vec2i{13, 7} : vec2i{7, 13}};
}

void building_temple_complex::bind_dynamic(io_buffer* iob) {
    auto &d = runtime_data();

    iob->bind____skip(1);
    iob->bind(BIND_SIGNATURE_UINT8, &d.temple_complex_upgrades);
    iob->bind(BIND_SIGNATURE_UINT8, &d.variant);
}
