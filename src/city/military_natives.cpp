#include "military.h"
#include "city/military.h"

#include "core/script_native.h"
#include "city/city.h"
#include "core/profiler.h"

void __city_military_clear_kingdome_service() {
    city_military().clear_kingdome_service_batalions();
}
ANK_FUNCTION(__city_military_clear_kingdome_service)