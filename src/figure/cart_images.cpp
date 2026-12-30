#include "cart_images.h"

#include "core/config_reflect.h"
#include "core/image_groups.h"
#include "core/stable_array.h"
#include "das/das_vm.h"

ANK_CONFIG_STRUCT(direction_offsets_t, top_right, right, bottom_right, bottom, bottom_left, left, top_left, top)
ANK_CONFIG_STRUCT(cart_offsets_t, cartpusher_cart, cartpusher_sled, immigrant_cart, docker_cart, enemy_chariot_cart)

struct carrier_image_row {
    e_resource resource = RESOURCE_NONE;
    e_pack pack = PACK_NONE;
    int16_t id = 0;
    int16_t offset = 0;
};
ANK_CONFIG_STRUCT(carrier_image_row, resource, pack, id, offset)

template <>
struct stable_array_max_elements<carrier_image_row> {
    enum { max_elements = RESOURCES_MAX };
};

template <>
struct std::hash<carrier_image_row> {
    [[nodiscard]] size_t operator()(const carrier_image_row& row) const noexcept { return row.resource; }
};

using carrier_images_t = stable_array<carrier_image_row>;

carrier_images_t DAS_CONFIG_TABLE(cart_images);
carrier_images_t DAS_CONFIG_TABLE(sled_images);
cart_offsets_t DAS_CONFIG_TABLE(cart_offsets);

const vec2i& direction_offsets_t::at(int direction) const {
    static constexpr vec2i direction_offsets_t::* sides[]
      = {&direction_offsets_t::top_right, &direction_offsets_t::right, &direction_offsets_t::bottom_right,
        &direction_offsets_t::bottom, &direction_offsets_t::bottom_left, &direction_offsets_t::left,
        &direction_offsets_t::top_left, &direction_offsets_t::top};
    return this->*sides[direction];
}

static image_desc resource2carrier(e_resource resource_id, const carrier_images_t& images) {
    const carrier_image_row& image = images[resource_id];
    const carrier_image_row& found = image.pack && image.id ? image : cart_images[RESOURCE_NONE];
    return {(int16_t)found.pack, found.id, found.offset};
}

image_desc resource2cart(e_resource resource_id) {
    return resource2carrier(resource_id, cart_images);
}

image_desc resource2sled(e_resource resource_id) {
    return resource2carrier(resource_id, sled_images);
}