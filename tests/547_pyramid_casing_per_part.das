require tests/monuments

// OG pyramid_part_update_image: a part of a true or mudbrick pyramid on the casing stage draws the casing row of its own
// blocks, eight images a row, so the casing shows part by part and not layer by layer.

let CASING_STAGE = 1
let ROW = 8
let MOST_BLOCKS = 6

function draw_with_blocks(part, blocks : int) : int {
    test_pyramid_part_set_blocks(part, CASING_STAGE, blocks)
    return test_pyramid_part_draw_image(part)
}

function check_casing(pyramid : BuildingType; tile : int2) {
    let id = place_in_block_phase(pyramid, tile)
    let parts <- monument_parts(id)
    let corner = building_params(pyramid).first_image("corner_bricks")
    if (!check(length(parts) >= 3, "parts of {pyramid}") || corner <= 0) {
        return
    }
    let part = parts[1]
    let neighbour = parts[2]
    let full = draw_with_blocks(part, MOST_BLOCKS)
    let neighbour_image = draw_with_blocks(neighbour, MOST_BLOCKS)
    let row_start = corner + (MOST_BLOCKS - 1) * ROW
    check(full >= row_start && full <= row_start + ROW, "{pyramid}: the image {full} is in the row from {row_start}")
    check_equal(draw_with_blocks(part, 3) - full, 3 * ROW, "{pyramid}: rows from 6 to 3 blocks")
    check_equal(test_pyramid_part_draw_image(neighbour), neighbour_image, "{pyramid}: the image of the neighbour")
    check_equal(draw_with_blocks(part, 0) - full, MOST_BLOCKS * ROW, "{pyramid}: rows from 6 to 0 blocks")
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(500000)
    check_casing(BuildingType.small_pyramid, map_center() - int2(14, 5))
    check_casing(BuildingType.small_mudbrick_pyramid, map_center() + int2(4, -5))
}
