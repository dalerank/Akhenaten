require tests/integral_test

struct FlagIcon {
    number : int
    group : int
    offset : int
}

let FLAGS = 40
let FLAG_FRAMES = 8
let FISH_FLAG = 14
let UNSET_FLAGS = fixed_array(14, 50, 58, 26, 30)
let ICONS = fixed_array(
    FlagIcon(number = 1, group = 140, offset = 0),
    FlagIcon(number = 2, group = 140, offset = 2),
    FlagIcon(number = 3, group = 140, offset = 3),
    FlagIcon(number = 12, group = 140, offset = 4),
    FlagIcon(number = 13, group = 140, offset = 5),
    FlagIcon(number = 50, group = 140, offset = 1),
    FlagIcon(number = 22, group = 127, offset = 1),
    FlagIcon(number = 26, group = 127, offset = 5),
    FlagIcon(number = 30, group = 177, offset = 0),
    FlagIcon(number = 58, group = 79, offset = 0)
)

function map_flags() : table<int; int> {
    var flags : table<int; int>
    for (id in figures_of(FigureType.map_flag)) {
        flags[figure_get_resource(id)] = id
    }
    return <- flags
}

function check_numbers(flags : table<int; int>) {
    check_equal(length(flags), FLAGS, "the flags of the editor")
    for (numbers in fixed_array(range(1, 4), range(12, 33), range(50, 66))) {
        for (number in numbers) {
            check(key_exists(flags, number), "the flag {number}")
        }
    }
}

function check_frames(flag : int) {
    for (tick in range(1, FLAG_FRAMES + 2)) {
        test_figure_action_perform(flag)
        check_equal(figure_get_wait_ticks(flag), tick % FLAG_FRAMES, "the frame after {tick} ticks")
    }
}

function check_unset_points(flags : table<int; int>) {
    scenario_editor_clear_fishing_points()
    scenario_editor_clear_invasion_points()
    for (number in UNSET_FLAGS) {
        let flag = flags?[number] ?? 0
        test_figure_action_perform(flag)
        let tile = figure_get_tile(flag)
        check(tile.x < 0 || tile.y < 0, "the flag {number} of a point that is not set, at {tile}")
    }
}

function check_icon(flags : table<int; int>; number, image : int) {
    let flag = flags?[number] ?? 0
    test_figure_action_perform(flag)
    check_equal(test_figure_cart_image_id(flag), image, "the icon of the flag {number}")
}

[export]
function run_test() {
    check(game_init_editor(), "the editor opens")
    let flags <- map_flags()
    check_numbers(flags)
    check_frames(flags?[1] ?? 0)
    check_unset_points(flags)
    if (image_id(Pack.general, 140, 0) > 0) {
        for (icon in ICONS) {
            check_icon(flags, icon.number, image_id(Pack.general, icon.group, icon.offset))
        }
        check_icon(flags, FISH_FLAG, image_id_resource_icon_int(int(Resource.fish)))
    }
}
