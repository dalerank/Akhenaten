module formation_layouts

let column_spots = fixed_array(
    int2(0, 0), int2(1, 0), int2(0, 1), int2(1, 1), int2(-1, 0), int2(-1, 1), int2(0, -1), int2(1, -1),
    int2(-1, -1), int2(2, -1), int2(2, 0), int2(2, 1), int2(0, 2), int2(1, 2), int2(-1, 2), int2(2, 2)
)

let double_line_1_spots = fixed_array(
    int2(0, 0), int2(0, 1), int2(-1, 0), int2(1, 0), int2(-1, 1), int2(1, 1), int2(-2, 0), int2(-2, 1),
    int2(2, 0), int2(2, 1), int2(-3, 0), int2(-3, 1), int2(3, 0), int2(3, 1), int2(-4, 0), int2(-4, 1)
)

let double_line_1_chariot_spots = fixed_array(
    int2(0, 0), int2(0, 2), int2(-2, 0), int2(2, 0), int2(-2, 2), int2(2, 2), int2(-4, 0), int2(-4, 2),
    int2(4, 0), int2(4, 2), int2(-6, 0), int2(-6, 2), int2(6, 0), int2(6, 2), int2(-8, 0), int2(-8, 2)
)

let double_line_2_spots = fixed_array(
    int2(0, 0), int2(0, -1), int2(0, 1), int2(1, 0), int2(1, -1), int2(1, 1), int2(0, -2), int2(1, -2),
    int2(0, 2), int2(1, 2), int2(0, -3), int2(1, -3), int2(0, 3), int2(1, 3), int2(0, -4), int2(1, -4)
)

let double_line_2_chariot_spots = fixed_array(
    int2(0, 0), int2(0, -2), int2(0, 2), int2(2, 0), int2(2, -2), int2(2, 2), int2(0, -4), int2(2, -4),
    int2(0, 4), int2(2, 4), int2(0, -6), int2(2, -6), int2(0, 6), int2(2, 6), int2(0, -8), int2(2, -8)
)

let single_line_1_spots = fixed_array(
    int2(0, 0), int2(2, 0), int2(-2, 0), int2(1, 1), int2(-1, 1), int2(3, 1), int2(-3, 1), int2(4, 0),
    int2(-4, 0), int2(5, 1), int2(6, 0), int2(-5, 1), int2(-6, 0), int2(7, 1), int2(8, 0), int2(-7, 1)
)

let single_line_2_spots = fixed_array(
    int2(0, 0), int2(0, -2), int2(0, 2), int2(1, -1), int2(1, 1), int2(1, -3), int2(1, 3), int2(0, -4),
    int2(0, 4), int2(1, -5), int2(0, -6), int2(1, 5), int2(0, 6), int2(1, -7), int2(0, -8), int2(1, 7)
)

let tortoise_spots = fixed_array(
    int2(0, 0), int2(0, -1), int2(1, 0), int2(0, 1), int2(-1, 0), int2(1, -1), int2(1, 1), int2(-1, 1),
    int2(-1, -1), int2(1, -1), int2(1, 1), int2(-1, 1), int2(-1, -1), int2(1, 0), int2(-1, 0), int2(0, 0)
)

let square_spots = fixed_array(
    int2(0, 0), int2(1, 0), int2(0, 1), int2(1, 1), int2(2, 0), int2(2, 1), int2(1, 2), int2(0, 2),
    int2(2, 2), int2(3, 0), int2(3, 1), int2(3, 2), int2(1, 3), int2(2, 3), int2(0, 3), int2(3, 3)
)

let enemy_mob_spots = fixed_array(
    int2(0, 0), int2(1, -1), int2(0, 1), int2(0, 0), int2(1, 0), int2(-1, 1), int2(2, 1), int2(-1, -1),
    int2(1, -1), int2(0, 1), int2(1, 0), int2(0, 2), int2(1, 1), int2(-1, 1), int2(1, -2), int2(-1, 1)
)

let herd_spots = fixed_array(
    int2(0, 0), int2(2, 1), int2(-1, -1), int2(1, 1), int2(1, 0), int2(-1, 1), int2(3, 1), int2(-2, -1),
    int2(0, 2), int2(-4, 0), int2(-1, 3), int2(0, 3), int2(1, 4), int2(4, 0), int2(2, 3), int2(-3, 2)
)

let enemy_double_line_spots = fixed_array(
    int2(0, 0), int2(0, 0), int2(0, 0), int2(0, 0), int2(0, 0), int2(0, 0), int2(0, 0), int2(0, 0),
    int2(0, 0), int2(0, 0), int2(0, 0), int2(0, 0), int2(0, 0), int2(0, 0), int2(0, 0), int2(0, 0)
)

let enemy_wide_column_spots = fixed_array(
    int2(0, 0), int2(2, 0), int2(0, 2), int2(2, 2), int2(-2, 0), int2(-2, 2), int2(0, -2), int2(2, -2),
    int2(-2, -2), int2(4, -2), int2(4, 0), int2(4, 2), int2(0, 4), int2(2, 4), int2(-2, 4), int2(4, 4)
)

function add_layout(var layouts : formation_layouts_t; layout : FormationLayout; hint : string; spots : int2[16]) {
    var row & = unsafe(layouts.rows.add())
    row.layout = layout
    row.hint = hint
    for (spot in spots) {
        row.spots.push(spot)
    }
}

function add_battle_line(var layouts : formation_layouts_t; layout : FormationLayout; hint : string; spots, chariot_spots : int2[16]) {
    var row & = unsafe(layouts.rows.add())
    row.layout = layout
    row.hint = hint
    for (spot, chariot_spot in spots, chariot_spots) {
        row.spots.push(spot)
        row.chariot_spots.push(chariot_spot)
    }
}

[config_table]
function formation_layouts(var layouts : formation_layouts_t) {
    layouts.add_layout(FormationLayout.column, "column", column_spots)
    layouts.add_battle_line(FormationLayout.double_line_1, "double line, first rank", double_line_1_spots, double_line_1_chariot_spots)
    layouts.add_battle_line(FormationLayout.double_line_2, "double line, second rank", double_line_2_spots, double_line_2_chariot_spots)
    layouts.add_layout(FormationLayout.single_line_1, "single line, first rank", single_line_1_spots)
    layouts.add_layout(FormationLayout.single_line_2, "single line, second rank", single_line_2_spots)
    layouts.add_layout(FormationLayout.tortoise, "tortoise; also the herd spawn spots (OG layout 5)", tortoise_spots)
    layouts.add_layout(FormationLayout.mop_up, "mop up", square_spots)
    layouts.add_layout(FormationLayout.at_rest, "at rest", square_spots)
    layouts.add_layout(FormationLayout.enemy_mob, "enemy mob", enemy_mob_spots)
    layouts.add_layout(FormationLayout.herd, "herd roaming spots, every animal herd", herd_spots)
    layouts.add_layout(FormationLayout.enemy_double_line, "enemy double line", enemy_double_line_spots)
    layouts.add_layout(FormationLayout.enemy_wide_column, "enemy wide column", enemy_wide_column_spots)
    layouts.add_layout(FormationLayout.enemy12, "enemy 12", square_spots)
    layouts.add_layout(FormationLayout.unused_13, "unused", column_spots)
    layouts.add_layout(FormationLayout.unused_14, "unused", column_spots)
    layouts.add_layout(FormationLayout.charge, "after a charge, column spacing", column_spots)
}
