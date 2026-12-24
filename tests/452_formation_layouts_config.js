// Formation layout spots: the second spot of each of the 16 layouts in order, OG herd spots 11 (0,3) and 15 (-3,2),
// chariot double-line spots twice the infantry gaps.

var SECOND_SPOTS = [
    [1, 0], [0, 1], [0, -1], [2, 0], [0, -2], [0, -1], [1, 0], [1, 0],
    [1, -1], [2, 1], [0, 0], [2, 0], [1, 0], [1, 0], [1, 0], [1, 0]
]

function t452_spot(packed) {
    return [packed >> 16, (packed << 16) >> 16]
}

function t452_check() {
    for (var i = 0; i < SECOND_SPOTS.length; i++) {
        var spot = t452_spot(__test_formation_layout_position(i, 1))
        if (spot[0] != SECOND_SPOTS[i][0] || spot[1] != SECOND_SPOTS[i][1]) {
            return 'layout ' + i + ' spot 1 = ' + spot
        }
    }
    var herd11 = t452_spot(__test_formation_layout_position(FORMATION_HERD, 11))
    var herd15 = t452_spot(__test_formation_layout_position(FORMATION_HERD, 15))
    if (herd11[0] != 0 || herd11[1] != 3 || herd15[0] != -3 || herd15[1] != 2) {
        return 'herd spots 11/15: ' + herd11 + ' / ' + herd15
    }
    var infantry = t452_spot(__test_formation_figure_position(FIGURE_INFANTRY, FORMATION_DOUBLE_LINE_1, 2))
    var chariot = t452_spot(__test_formation_figure_position(FIGURE_FCHARIOTEER, FORMATION_DOUBLE_LINE_1, 2))
    if (infantry[0] != -1 || chariot[0] != 2 * infantry[0]) {
        return 'double line 1 spot 2: infantry ' + infantry + ' chariot ' + chariot
    }
    return ''
}

function run_test() {
    __log_info_native('[test:452] formation layouts config')
    var err = t452_check()
    if (err) {
        __log_info_native('[test:452] FAIL: ' + err)
    } else {
        __log_marker('t452_ok')
    }
    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog('[test-marker] t452_ok')
}
