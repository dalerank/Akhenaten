#include "imagepak_holder.h"

#include "core/xvalue.h"
#include "js/js_register.h"

void ANK_REGISTER_CONFIG_ITERATOR(config_load_imagepaks_config) {
    images().load_config();
}

void images_t::load_config() {
    if (common_inited) {
        return;
    }

    g_config_arch.r("imagepaks", pak_list);

    for (auto& pak : pak_list) {
        bstring256 pak_name = pak.name.empty() ? "" : pak.name.c_str();
        pak.name = pak_name.tolower();
    }
    layout_changed();

    image_cache_size = IMAGE_CACHE_SIZE;
    image_cache.reset(new std::atomic<const image_t*>[image_cache_size]());
    common_inited = true;
}

images_t& images() {
    return xvalue<images_t>::ref();
}
