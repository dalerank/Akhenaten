module monument_engine

[config_table]
function monument_engine_config(var config : monument_engine_config_t) {
    with (config) {
        mastaba_max_parts = 36
        blocks_per_layer = 6
        block_ticks_a = 41
        block_ticks_b = 69
        casing_ticks = 50
        default_bricks_per_block = 100
        units_per_block = 2
        material_per_load = 400
    }
}

[config_table]
function construction_blessing_config(var config : construction_blessing_config_t) {
    with (config) {
        preparation_percent = 5
        major_speedup_below_percent = 50
        speedup_below_percent = 75
        preparation_steps_per_part = 2
    }
}
