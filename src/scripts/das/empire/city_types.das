module city_types

[config_table]
function empire_city_images(var images : empire_city_images_t) {
    with (images) {
        ours.path = "pharaoh_general/empire_bits_00057"
        ours_expanded.path = "pharaoh_general/empire_bits_00057"
        pharaoh_trading.path = "pharaoh_general/empire_bits_00063"
        pharaoh.path = "pharaoh_general/empire_bits_00063"
        egyptian_trading.path = "pharaoh_general/empire_bits_00063"
        egyptian.path = "pharaoh_general/empire_bits_00063"
        foreign_trading.path = "pharaoh_general/empire_bits_00066"
        foreign.path = "pharaoh_general/empire_bits_00066"
    }
}

[config_table]
function empire_city_conquest(var changes : empire_city_type_change_list_4) {
    changes.add(from = EmpireCity.foreign_trading, to = EmpireCity.egyptian_trading)
    changes.add(from = EmpireCity.foreign, to = EmpireCity.egyptian)
}

[config_table]
function empire_city_fall_to_enemy(var changes : empire_city_type_change_list_4) {
    changes.add(from = EmpireCity.egyptian_trading, to = EmpireCity.foreign_trading)
    changes.add(from = EmpireCity.egyptian, to = EmpireCity.foreign)
}

[config_table]
function empire_city_new_trade_route(var changes : empire_city_type_change_list_4) {
    changes.add(from = EmpireCity.foreign, to = EmpireCity.foreign_trading)
    changes.add(from = EmpireCity.egyptian, to = EmpireCity.egyptian_trading)
    changes.add(from = EmpireCity.pharaoh, to = EmpireCity.pharaoh_trading)
}

[config_table]
function empire_markers_rules(var rules : empire_markers_rules_t) {
    with (rules) {
        anim_counter_max = 100
        anim_offset_start = 50
        anim_offset_divisor = 4
        pick_distance = 30
    }
}
