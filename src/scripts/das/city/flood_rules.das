module flood_rules

[config_table]
function flood_quality_steps(var steps : flood_quality_step_t_list_16) {
    steps.add(weight = 2, delta = 100)
    steps.add(weight = 3, delta = 80)
    steps.add(weight = 5, delta = 60)
    steps.add(weight = 10, delta = 40)
    steps.add(weight = 15, delta = 20)
    steps.add(weight = 30, delta = 0)
    steps.add(weight = 15, delta = -20)
    steps.add(weight = 10, delta = -40)
    steps.add(weight = 5, delta = -60)
    steps.add(weight = 3, delta = -80)
    steps.add(weight = 2, delta = -100)
}

[config_table]
function flood_basin_rules(var rules : flood_basin_rules_t) {
    with (rules) {
        min_area = 4
        max_area = 200
        max_dike_crest_run = 6
        farm_progress_bonus_pct = 15
        fertility_bonus_pct_perfect_flood = 12
        fertility_bonus_pct_no_flood = 22
        breach_min_tiles = 1
        breach_max_tiles = 3
        canal_hold_level = 5
    }
}

[config_table]
function floodplain_tile(var image : image_desc) {
    image.set(Pack.terrain, 31, 0)
}
