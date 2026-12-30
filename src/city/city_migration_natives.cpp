#include "city_migration.h"
#include "city/city_migration.h"

#include "city/city.h"
#include "core/script_native.h"
#include "core/profiler.h"

void __migration_set_population_cap(xstring reason, int cap) {
    city_migration().set_migration_cap(reason, cap);
}
ANK_FUNCTION(__migration_set_population_cap)

void __migration_set_unemployments_cap(xstring reason, int min, int max) {
    city_migration().set_unemployments_cap(reason, min, max);
}
ANK_FUNCTION(__migration_set_unemployments_cap)
