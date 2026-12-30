#include "city_animals.h"

#include "core/script_native.h"
#include "core/profiler.h"

void __city_remove_animals() {
    city_animals().remove_all();
}
ANK_FUNCTION(__city_remove_animals);
