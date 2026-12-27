module cart_images

[config_table]
function cart_images(var images : carrier_image_row_table) {
    images.add(resource = Resource.none, pack = Pack.spr_main, id = 77)
    images.add(resource = Resource.grain, pack = Pack.spr_main, id = 78)
    images.add(resource = Resource.meat, pack = Pack.spr_main, id = 79)
    images.add(resource = Resource.lettuce, pack = Pack.spr_main, id = 80)
    images.add(resource = Resource.chickpeas, pack = Pack.spr_main, id = 81)
    images.add(resource = Resource.pomegranates, pack = Pack.spr_main, id = 82)
    images.add(resource = Resource.figs, pack = Pack.spr_main, id = 83)
    images.add(resource = Resource.fish, pack = Pack.spr_main, id = 84)
    images.add(resource = Resource.gamemeat, pack = Pack.spr_main, id = 85)
    images.add(resource = Resource.straw, pack = Pack.spr_main, id = 86)
    images.add(resource = Resource.weapons, pack = Pack.spr_main, id = 87)
    images.add(resource = Resource.clay, pack = Pack.spr_main, id = 88)
    images.add(resource = Resource.pottery, pack = Pack.spr_main, id = 90)
    images.add(resource = Resource.barley, pack = Pack.spr_main, id = 91)
    images.add(resource = Resource.beer, pack = Pack.spr_main, id = 92)
    images.add(resource = Resource.flax, pack = Pack.spr_main, id = 93)
    images.add(resource = Resource.linen, pack = Pack.spr_main, id = 94)
    images.add(resource = Resource.gems, pack = Pack.spr_main, id = 95)
    images.add(resource = Resource.luxury_goods, pack = Pack.spr_main, id = 96)
    images.add(resource = Resource.timber, pack = Pack.spr_main, id = 97)
    images.add(resource = Resource.gold, pack = Pack.spr_main, id = 98)
    images.add(resource = Resource.reeds, pack = Pack.spr_main, id = 99)
    images.add(resource = Resource.papyrus, pack = Pack.spr_main, id = 100)
    images.add(resource = Resource.chariots, pack = Pack.spr_main, id = 105)
    images.add(resource = Resource.copper, pack = Pack.spr_main, id = 107)
    images.add(resource = Resource.oil, pack = Pack.expansion_spr, id = 15)
    images.add(resource = Resource.henna, pack = Pack.expansion_spr, id = 16)
    images.add(resource = Resource.paint, pack = Pack.expansion_spr, id = 17)
    images.add(resource = Resource.lamps, pack = Pack.expansion_spr, id = 18)
}

[config_table]
function sled_images(var images : carrier_image_row_table) {
    images.add(resource = Resource.none, pack = Pack.spr_main, id = 106)
    images.add(resource = Resource.bricks, pack = Pack.spr_main, id = 89)
    images.add(resource = Resource.stone, pack = Pack.spr_main, id = 101)
    images.add(resource = Resource.limestone, pack = Pack.spr_main, id = 102)
    images.add(resource = Resource.granite, pack = Pack.spr_main, id = 103)
    images.add(resource = Resource.sandstone, pack = Pack.spr_main, id = 108)
    images.add(resource = Resource.marble, pack = Pack.expansion_spr, id = 19)
}

function push_cart(var offsets : direction_offsets_t) {
    with (offsets) {
        top_right = int2(17, -7)
        right = int2(22, -1)
        bottom_right = int2(17, 7)
        bottom = int2(0, 11)
        bottom_left = int2(-17, 6)
        left = int2(-22, -1)
        top_left = int2(-17, -7)
        top = int2(0, -12)
    }
}

[config_table]
function cart_offsets(var offsets : cart_offsets_t) {
    push_cart(offsets.cartpusher_cart)
    push_cart(offsets.immigrant_cart)
    push_cart(offsets.docker_cart)
    with (offsets.cartpusher_sled) {
        top_right = int2(-17, 9)
        right = int2(22, -1)
        bottom_right = int2(-15, -5)
        bottom = int2(0, 11)
        bottom_left = int2(12, -2)
        left = int2(-22, -1)
        top_left = int2(17, 7)
        top = int2(0, -12)
    }
    with (offsets.enemy_chariot_cart) {
        top_right = int2(22, -18)
        right = int2(27, -3)
        bottom_right = int2(23, 17)
        bottom = int2(0, 11)
        bottom_left = int2(-21, 17)
        left = int2(-25, -1)
        top_left = int2(-17, -17)
        top = int2(0, -12)
    }
}
