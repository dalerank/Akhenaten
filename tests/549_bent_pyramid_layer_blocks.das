require tests/monuments
require daslib/strings_boost

// OG pyramid_part_update_image: a part of a bent pyramid below its target layer draws the flat blocks of the layer
// (IMAGE_GROUP_PYRAMID + 95 + blocks, + 6 on odd random tiles), not a slope face.

let PYRAMID = BuildingType.small_bent_pyramid
let LAYER = 3
let TARGET_LAYER = 4
let BLOCKS = 3
let FLAT_BLOCKS = 95
let ODD_TILE = 6

function part_below_target(pyramid : int) : int {
    for (part in monument_parts(pyramid)) {
        let state <- split(string(test_monument_part_state(part)), ",")
        if (to_int(state[LAYER]) < to_int(state[TARGET_LAYER])) {
            return part
        }
    }
    return 0
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(500000)
    let pyramid = place_in_block_phase(PYRAMID, map_center() - int2(4))
    let inner = part_below_target(pyramid)
    let corner = building_params(PYRAMID).first_image("corner_bricks")
    if (!check(inner != 0, "a part below its target layer") || corner <= 0) {
        return
    }
    test_pyramid_part_set_blocks(inner, 0, BLOCKS)
    let image = test_pyramid_part_draw_image(inner) - corner - FLAT_BLOCKS
    check(image == BLOCKS || image == BLOCKS + ODD_TILE, "the flat block {image} of the part {inner}")
}
