#include "building/construction/build_planner.h"
#include "city/city_temple_complexes.h"
#include "core/script_native.h"

void __ui_city_planner_reset() {
    city_planner().reset();
}
ANK_FUNCTION(__ui_city_planner_reset)

int __city_temple_complex_id(int type) {
    if (type <= 0) {
        return city_temple_complexes().any_id();
    }
    return city_temple_complexes().id((e_building_type)type);
}
ANK_FUNCTION(__city_temple_complex_id)

int __city_temple_complex_types_count() {
    return (int)city_temple_complexes_t::types().size();
}
ANK_FUNCTION(__city_temple_complex_types_count)

int __city_temple_complex_type_at(int idx) {
    const auto types = city_temple_complexes_t::types();
    return (idx >= 0 && idx < (int)types.size()) ? (int)types[idx] : 0;
}
ANK_FUNCTION(__city_temple_complex_type_at)