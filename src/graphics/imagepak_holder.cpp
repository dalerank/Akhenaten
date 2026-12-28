#include "imagepak_holder.h"

#include "core/image_groups.h"
#include "core/log.h"
#include "core/xvalue.h"
#include "das/das_vm.h"

static das_table_reset reset_image_packs([] { images().clear_packs(); });

void ANK_REGISTER_CONFIG_ITERATOR(config_load_imagepaks_config) {
    images().packs_added();
}

void images_t::clear_packs() {
    if (common_inited) {
        return;
    }
    for (imagepak_slot& slot : pak_list) {
        slot.config = {};
        slot.config.name = "";
    }
}

void images_t::add_pack(const imagepak_config& config) {
    if (common_inited) {
        return;
    }
    if (config.id < 0 || config.id >= IMAGE_PAK_SLOTS) {
        logs::warn("[images] pack %d %s is ignored, there are %d slots", config.id, config.name.c_str(),
          IMAGE_PAK_SLOTS);
        return;
    }
    imagepak_config& pack = pak_list[config.id].config;
    pack = config;
    pack.name = bstring256(config.name.c_str()).tolower().c_str();
}

void images_t::packs_added() {
    if (common_inited) {
        return;
    }
    layout_changed();
    common_inited = true;
}

images_t& images() {
    return xvalue<images_t>::ref();
}
