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

[on_load]
function load_city_type_changes() {
    add_city_type_change(EventSubtype.foreign_city_conquered, EmpireCity.foreign_trading, EmpireCity.egyptian_trading)
    add_city_type_change(EventSubtype.foreign_city_conquered, EmpireCity.foreign, EmpireCity.egyptian)
    add_city_type_change(EventSubtype.city_fell_to_enemy, EmpireCity.egyptian_trading, EmpireCity.foreign_trading)
    add_city_type_change(EventSubtype.city_fell_to_enemy, EmpireCity.egyptian, EmpireCity.foreign)
    add_city_type_change(EventSubtype.new_trade_route, EmpireCity.foreign, EmpireCity.foreign_trading)
    add_city_type_change(EventSubtype.new_trade_route, EmpireCity.egyptian, EmpireCity.egyptian_trading)
    add_city_type_change(EventSubtype.new_trade_route, EmpireCity.pharaoh, EmpireCity.pharaoh_trading)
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
