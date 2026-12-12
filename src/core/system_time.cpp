#include "core/system_time.h"

#include "core/xvalue.h"

struct system_time_t {
    time_millis current = 0;
};

time_millis time_get_millis(void) {
    return xvalue<system_time_t>::ref().current;
}

void time_set_millis(time_millis millis) {
    xvalue<system_time_t>::ref().current = millis;
}
