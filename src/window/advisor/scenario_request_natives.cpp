#include "core/script_native.h"

#include "core/profiler.h"
#include "city/city.h"
#include "scenario/request.h"

#include <cstdio>

void __scenario_request_dispatch(int index) {
    scenario_requests().dispatch(index);
}
ANK_FUNCTION(__scenario_request_dispatch)

int __imperial_visible_request_count() {
    return static_cast<int>(scenario_requests().visible().size());
}
ANK_FUNCTION(__imperial_visible_request_count)
