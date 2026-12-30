#include "building_irrigation_ditch.h"

#include "core/config_registry.h"

REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_irrigation_ditch);

building_irrigation_ditch::image_set g_canal_images;

void building_irrigation_ditch::static_params::script_loaded() {
    building_static_params::script_loaded();
    g_canal_images.begin = first_img("set_begin");
}

const building_irrigation_ditch::image_set &building_irrigation_ditch::images() {
    return g_canal_images;
}
