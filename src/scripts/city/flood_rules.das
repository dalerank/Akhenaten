module flood_rules

[on_load]
function load_flood_quality_steps() {
    add_flood_quality_step(2, 100)
    add_flood_quality_step(3, 80)
    add_flood_quality_step(5, 60)
    add_flood_quality_step(10, 40)
    add_flood_quality_step(15, 20)
    add_flood_quality_step(30, 0)
    add_flood_quality_step(15, -20)
    add_flood_quality_step(10, -40)
    add_flood_quality_step(5, -60)
    add_flood_quality_step(3, -80)
    add_flood_quality_step(2, -100)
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
