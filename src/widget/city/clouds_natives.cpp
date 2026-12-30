#include "widget/city/clouds.h"

#include "core/profiler.h"
#include "core/script_native.h"

void __clouds_reset() {
    clouds().init_cloud_images();
}
ANK_FUNCTION(__clouds_reset);

int __clouds_count() {
    return static_cast<int>(clouds().clouds.size());
}
ANK_FUNCTION(__clouds_count);
