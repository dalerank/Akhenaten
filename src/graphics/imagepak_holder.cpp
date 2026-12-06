#include "imagepak_holder.h"

#include "js/js_register.h"

imagepak_holder_t *g_image_data = nullptr;

void ANK_REGISTER_CONFIG_ITERATOR(config_load_imagepaks_config) {
    if (g_image_data->common_inited) {
        return;
    }

    g_config_arch.r("imagepaks", g_image_data->pak_list);

    for (auto &pak : g_image_data->pak_list) {
        bstring256 pak_name = pak.name.empty() ? "" : pak.name.c_str();
        pak.name = pak_name.tolower();
    }
    image_paks_layout_changed();

    g_image_data->image_cache_size = IMAGE_CACHE_SIZE;
    g_image_data->image_cache.reset(new std::atomic<const image_t*>[g_image_data->image_cache_size]());
    g_image_data->common_inited = true;
}

image_options_t& image_options() {
    static image_options_t instance;
    return instance;
}

void image_data_init() {
    g_image_data = new imagepak_holder_t;
}
