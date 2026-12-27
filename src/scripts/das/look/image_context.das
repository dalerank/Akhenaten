module image_context

let NO = 0
let YES = 1
let ANY = 2

function rotated(values : array<int>; steps : int) : array<int> {
    let count = length(values)
    var result : array<int>
    for (i in range(count)) {
        result.push(values[(i + count - steps) % count])
    }
    return <- result
}

function turned(var rows : image_context_row_list_48; turn : int; tiles, offsets : array<int>; variants : int = 1; canal : int = 0) {
    rows.add(tiles = rotated(tiles, 2 * turn), offsets = rotated(offsets, turn), canal = canal, variants = variants)
}

function turns(var rows : image_context_row_list_48; count : int; tiles, offsets : array<int>; variants : int = 1; canal : int = 0; canal_step : int = 0) {
    for (turn in range(count)) {
        rows.turned(turn, tiles, offsets, variants, canal + canal_step * turn)
    }
}

function water_rows(var rows : image_context_row_list_48) {
    rows.turns(1, [YES, ANY, YES, ANY, YES, ANY, YES, ANY], [79, 79, 79, 79])
    rows.turns(4, [YES, ANY, YES, ANY, YES, ANY, NO, ANY], [47, 46, 45, 44])
    rows.turns(2, [YES, ANY, NO, ANY, YES, ANY, NO, ANY], [40, 42, 40, 42], variants = 2)
    rows.turns(4, [YES, ANY, YES, ANY, NO, NO, NO, ANY], [32, 28, 24, 36], variants = 4)
    rows.turns(4, [YES, ANY, YES, ANY, NO, YES, NO, ANY], [77, 76, 75, 78])
    rows.turns(4, [YES, ANY, NO, NO, NO, NO, NO, ANY], [16, 12, 8, 20], variants = 4)
    rows.turns(4, [YES, ANY, NO, YES, NO, NO, NO, ANY], [69, 66, 63, 72])
    rows.turns(4, [YES, ANY, NO, NO, NO, YES, NO, ANY], [70, 67, 64, 73])
    rows.turns(4, [YES, ANY, NO, YES, NO, YES, NO, ANY], [71, 68, 65, 74])
    rows.turns(1, [NO, YES, NO, YES, NO, YES, NO, YES], [62, 62, 62, 62])
    rows.turns(4, [NO, YES, NO, YES, NO, YES, NO, NO], [60, 59, 58, 61])
    rows.turns(2, [NO, YES, NO, NO, NO, YES, NO, NO], [48, 49, 48, 49])
    rows.turns(4, [NO, YES, NO, YES, NO, NO, NO, NO], [56, 55, 54, 57])
    rows.turns(4, [NO, YES, NO, NO, NO, NO, NO, NO], [52, 51, 50, 53])
    rows.turns(1, [NO, NO, NO, NO, NO, NO, NO, NO], [0, 0, 0, 0], variants = 6)
    rows.turns(1, [NO, NO, NO, NO, NO, NO, NO, NO], [0, 0, 0, 0], variants = 0)
}

function dirt_road_rows(var rows : image_context_row_list_48) {
    rows.turns(1, [YES, ANY, YES, ANY, YES, ANY, YES, ANY], [17, 17, 17, 17])
    rows.turns(4, [YES, ANY, YES, ANY, YES, ANY, NO, ANY], [13, 16, 15, 14])
    rows.turns(4, [YES, ANY, YES, ANY, NO, ANY, NO, ANY], [4, 7, 6, 5])
    rows.turns(2, [YES, ANY, NO, ANY, YES, ANY, NO, ANY], [0, 1, 0, 1])
    rows.turns(4, [YES, ANY, NO, ANY, NO, ANY, NO, ANY], [8, 11, 10, 9])
    rows.turns(1, [NO, ANY, NO, ANY, NO, ANY, NO, ANY], [12, 12, 12, 12])
    rows.turns(1, [ANY, ANY, ANY, ANY, ANY, ANY, ANY, ANY], [12, 12, 12, 12])
}

function paved_road_rows(var rows : image_context_row_list_48) {
    rows.turns(1, [YES, NO, YES, NO, YES, NO, YES, NO], [17, 17, 17, 17])
    for (turn in range(4)) {
        rows.turned(turn, [YES, NO, YES, NO, YES, ANY, NO, ANY], [13, 16, 15, 14])
        rows.turned(turn, [YES, YES, YES, YES, YES, ANY, NO, ANY], [18, 21, 20, 19])
        rows.turned(turn, [YES, NO, YES, YES, YES, ANY, NO, ANY], [26, 33, 32, 31])
        rows.turned(turn, [YES, YES, YES, NO, YES, ANY, NO, ANY], [30, 29, 28, 27])
    }
    rows.turns(4, [YES, YES, YES, ANY, NO, NO, NO, ANY], [22, 25, 24, 23])
    rows.turns(4, [YES, NO, YES, NO, YES, YES, YES, YES], [34, 37, 36, 35])
    rows.turns(4, [YES, NO, YES, NO, YES, NO, YES, YES], [38, 41, 40, 39])
    rows.turns(4, [YES, YES, YES, YES, YES, NO, YES, YES], [42, 45, 44, 43])
    rows.turns(2, [YES, YES, YES, NO, YES, YES, YES, NO], [46, 47, 46, 47])
    rows.turns(4, [YES, ANY, YES, ANY, NO, ANY, NO, ANY], [4, 7, 6, 5])
    rows.turns(2, [YES, ANY, NO, ANY, YES, ANY, NO, ANY], [0, 1, 0, 1])
    rows.turns(4, [YES, ANY, NO, ANY, NO, ANY, NO, ANY], [8, 11, 10, 9])
    rows.turns(1, [NO, NO, NO, NO, NO, NO, NO, NO], [12, 12, 12, 12])
    rows.turns(1, [YES, YES, YES, YES, YES, YES, YES, YES], [48, 48, 48, 48])
    rows.turns(1, [ANY, ANY, ANY, ANY, ANY, ANY, ANY, ANY], [12, 12, 12, 12])
}

function wall_rows(var rows : image_context_row_list_48) {
    rows.turns(1, [YES, ANY, YES, ANY, YES, ANY, YES, ANY], [26, 26, 26, 26])
    rows.turns(4, [YES, ANY, YES, ANY, YES, ANY, NO, ANY], [15, 10, 5, 16])
    rows.turns(2, [YES, ANY, NO, ANY, YES, ANY, NO, ANY], [1, 4, 1, 4])
    rows.turns(4, [YES, ANY, YES, ANY, NO, NO, NO, ANY], [10, 7, 5, 12])
    rows.turns(4, [YES, ANY, YES, ANY, NO, YES, NO, ANY], [10, 22, 5, 12])
    rows.turns(4, [YES, ANY, NO, NO, NO, NO, NO, ANY], [3, 2, 1, 4])
    rows.turns(4, [YES, ANY, NO, YES, NO, NO, NO, ANY], [22, 24, 1, 4])
    rows.turns(4, [YES, ANY, NO, NO, NO, YES, NO, ANY], [25, 22, 1, 4])
    rows.turns(4, [YES, ANY, NO, YES, NO, YES, NO, ANY], [22, 22, 1, 4])
    rows.turns(1, [NO, YES, NO, YES, NO, YES, NO, YES], [22, 22, 22, 22])
    rows.turns(4, [NO, YES, NO, YES, NO, YES, NO, NO], [22, 22, 23, 22])
    rows.turns(2, [NO, YES, NO, NO, NO, YES, NO, NO], [17, 18, 17, 18])
    rows.turns(4, [NO, YES, NO, YES, NO, NO, NO, NO], [22, 21, 19, 22])
    rows.turns(4, [NO, YES, NO, NO, NO, NO, NO, NO], [21, 20, 19, 22])
    rows.turns(1, [NO, NO, NO, NO, NO, NO, NO, NO], [0, 0, 0, 0])
    rows.turns(1, [NO, NO, NO, NO, NO, NO, NO, NO], [0, 0, 0, 0], variants = 0)
}

function wall_gatehouse_rows(var rows : image_context_row_list_48) {
    rows.turns(4, [YES, ANY, NO, ANY, NO, ANY, NO, ANY], [16, 15, 10, 5])
    rows.turns(4, [YES, ANY, YES, ANY, NO, ANY, NO, ANY], [27, 12, 28, 22])
    rows.turns(1, [YES, ANY, NO, ANY, YES, ANY, NO, ANY], [31, 32, 31, 32])
    rows.turns(1, [NO, ANY, YES, ANY, NO, ANY, YES, ANY], [30, 29, 30, 29])
    rows.turns(4, [YES, ANY, YES, ANY, YES, ANY, NO, ANY], [29, 32, 31, 30])
    rows.turns(1, [YES, YES, YES, YES, YES, YES, YES, YES], [33, 33, 33, 33])
}

function elevation_rows(var rows : image_context_row_list_48) {
    rows.turns(1, [YES, YES, YES, YES, YES, YES, YES, YES], [44, 44, 44, 44], canal = 2)
    rows.turns(4, [YES, YES, YES, YES, YES, NO, YES, YES], [30, 18, 28, 22], variants = 2, canal = 4)
    rows.turns(4, [YES, YES, YES, ANY, ANY, ANY, YES, YES], [0, 8, 12, 4], variants = 4, canal = 4)
    rows.turns(4, [YES, YES, YES, ANY, ANY, ANY, ANY, ANY], [24, 16, 26, 20], variants = 2, canal = 4)
    rows.turns(1, [ANY, ANY, ANY, ANY, ANY, ANY, ANY, ANY], [32, 32, 32, 32], variants = 4, canal = 4)
}

function earthquake_rows(var rows : image_context_row_list_48) {
    rows.turns(1, [YES, ANY, YES, ANY, YES, ANY, YES, ANY], [29, 29, 29, 29])
    rows.turns(4, [YES, ANY, YES, ANY, YES, ANY, NO, ANY], [25, 28, 27, 26])
    rows.turns(4, [YES, ANY, YES, ANY, NO, ANY, NO, ANY], [8, 14, 12, 10], variants = 2)
    rows.turns(2, [YES, ANY, NO, ANY, YES, ANY, NO, ANY], [0, 4, 0, 4], variants = 4)
    rows.turns(4, [YES, ANY, NO, ANY, NO, ANY, NO, ANY], [16, 22, 18, 20], variants = 2)
    rows.turns(1, [NO, ANY, NO, ANY, NO, ANY, NO, ANY], [24, 24, 24, 24])
    rows.turns(1, [ANY, ANY, ANY, ANY, ANY, ANY, ANY, ANY], [24, 24, 24, 24])
}

function canal_rows(var rows : image_context_row_list_48) {
    rows.turns(4, [YES, ANY, YES, ANY, NO, ANY, NO, ANY], [4, 7, 6, 5], canal = 7, canal_step = 1)
    rows.turns(2, [YES, ANY, NO, ANY, YES, ANY, NO, ANY], [2, 3, 2, 3], canal = 5, canal_step = 1)
    rows.turns(4, [YES, ANY, NO, ANY, NO, ANY, NO, ANY], [2, 3, 2, 3], canal = 1, canal_step = 1)
    rows.turns(4, [YES, ANY, YES, ANY, YES, ANY, NO, ANY], [10, 13, 12, 11], canal = 11, canal_step = 1)
    rows.turns(1, [YES, ANY, YES, ANY, YES, ANY, YES, ANY], [14, 14, 14, 14], canal = 15)
    rows.turns(1, [ANY, ANY, ANY, ANY, ANY, ANY, ANY, ANY], [2, 2, 2, 2])
}

function deepwater_rows(var rows : image_context_row_list_48) {
    rows.turns(4, [NO, ANY, YES, YES, ANY, YES, YES, ANY], [0, 6, 4, 2])
    rows.turns(4, [NO, ANY, NO, YES, ANY, YES, ANY, YES], [1, 7, 5, 3])
    rows.turns(4, [ANY, NO, ANY, YES, ANY, YES, ANY, YES], [8, 11, 10, 9])
    rows.turns(4, [ANY, NO, ANY, ANY, YES, YES, YES, ANY], [1, 7, 5, 3])
    rows.turns(2, [ANY, NO, ANY, YES, ANY, NO, ANY, YES], [12, 13, 12, 13])
    rows.turns(1, [YES, YES, YES, YES, YES, YES, YES, YES], [14, 14, 14, 14])
}

function floodsystem_rows(var rows : image_context_row_list_48) {
    rows.turns(4, [YES, YES, YES, ANY, NO, ANY, YES, YES], [0, 12, 8, 4])
    rows.turns(4, [YES, NO, YES, ANY, NO, ANY, NO, ANY], [67, 70, 69, 68])
    rows.turns(4, [YES, ANY, YES, ANY, NO, ANY, NO, ANY], [16, 28, 24, 20])
    rows.turns(4, [YES, ANY, NO, ANY, NO, ANY, NO, ANY], [36, 39, 38, 37])
    rows.turns(2, [YES, NO, YES, YES, YES, NO, YES, YES], [40, 41, 40, 41])
    rows.turns(4, [YES, YES, YES, YES, YES, NO, YES, NO], [46, 49, 48, 47])
    rows.turns(4, [YES, NO, YES, YES, YES, NO, YES, NO], [50, 53, 52, 51])
    rows.turns(1, [YES, NO, YES, NO, YES, NO, YES, NO], [54, 54, 54, 54])
    rows.turns(4, [YES, NO, YES, ANY, NO, ANY, YES, NO], [57, 66, 63, 60])
    rows.turns(4, [YES, ANY, YES, ANY, NO, ANY, YES, NO], [55, 64, 61, 58])
    rows.turns(4, [YES, NO, YES, ANY, NO, ANY, YES, ANY], [56, 65, 62, 59])
    rows.turns(1, [NO, ANY, NO, ANY, NO, ANY, NO, ANY], [71, 71, 71, 71])
    rows.turns(2, [NO, ANY, YES, ANY, NO, ANY, YES, ANY], [32, 34, 32, 34])
    rows.turns(4, [ANY, ANY, ANY, ANY, YES, NO, YES, ANY], [42, 45, 44, 43])
}

function grass_corners_rows(var rows : image_context_row_list_48) {
    rows.turns(4, [NO, NO, NO, ANY, YES, ANY, NO, NO], [0, 6, 4, 2])
    rows.turns(4, [ANY, NO, ANY, NO, NO, YES, NO, NO], [1, 7, 5, 3])
    rows.turns(4, [ANY, ANY, ANY, ANY, YES, ANY, YES, ANY], [8, 11, 10, 9])
}

[config_table]
function image_contexts(var contexts : image_contexts_config_t) {
    with (contexts) {
        water_rows(water)
        dirt_road_rows(dirt_road)
        paved_road_rows(paved_road)
        wall_rows(wall)
        wall_gatehouse_rows(wall_gatehouse)
        elevation_rows(elevation)
        earthquake_rows(earthquake)
        canal_rows(canal)
        deepwater_rows(deepwater)
        floodsystem_rows(floodsystem)
        grass_corners_rows(grass_corners)
    }
}
