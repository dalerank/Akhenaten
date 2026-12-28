#include "imagepak_holder.h"

#include "core/image_groups.h"
#include "core/xvalue.h"
#include "das/das_vm.h"

struct image_pack_row {
    e_pack id = PACK_NONE;
    xstring name;
    int index = -1;
    bool system = false;
    bool custom = false;
    bool delayed = false;
    bool compact = false;
};
ANK_CONFIG_STRUCT(image_pack_row, id, name, index, system, custom, delayed, compact)

using image_packs_config_t = svector<image_pack_row, IMAGE_PAK_SLOTS>;
static das_config_table_of<image_packs_config_t> image_packs_table("image_packs");

void ANK_REGISTER_CONFIG_ITERATOR(config_load_imagepaks_config) {
    images().load_config();
}

void images_t::load_config() {
    if (common_inited) {
        return;
    }

    image_packs_config_t packs;
    image_packs_table.load(image_packs_table.name, packs);

    for (imagepak_slot& slot : pak_list) {
        slot.config = {};
        slot.config.name = "";
    }
    for (const image_pack_row& pack : packs) {
        bstring256 pak_name = pack.name.empty() ? "" : pack.name.c_str();
        pak_list[pack.id].config = {pak_name.tolower().c_str(), (int16_t)pack.id, pack.index, pack.system, pack.custom,
          pack.delayed, pack.compact};
    }
    layout_changed();

    common_inited = true;
}

images_t& images() {
    return xvalue<images_t>::ref();
}
