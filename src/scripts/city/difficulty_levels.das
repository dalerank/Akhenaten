module difficulty_levels

[config_table]
function difficulty_levels(var levels : difficulty_level_t_table) {
    levels.add(difficulty = Difficulty.very_easy, enemies_pct = 40, money_pct = 300, starting_kingdom = 70, sentiment = 80,
        risk_multiplier = 0.2, food_reduction_pct = 40, wolf_attack = 2, wolf_keeps_attack = false,
        robber_steal_pct = 3, tomb_robbery_kingdom_penalty = 2, mansion_enemy_theft_pct = 0,
        hint = "a house catches fire after 51 months on the OG install (about 50)")
    levels.add(difficulty = Difficulty.easy, enemies_pct = 60, money_pct = 200, starting_kingdom = 60, sentiment = 70,
        risk_multiplier = 0.8, food_reduction_pct = 35, wolf_attack = 4, wolf_keeps_attack = false,
        robber_steal_pct = 6, tomb_robbery_kingdom_penalty = 4, mansion_enemy_theft_pct = 15,
        hint = "a house catches fire after 12 months on the OG install")
    levels.add(difficulty = Difficulty.normal, enemies_pct = 80, money_pct = 150, starting_kingdom = 50, sentiment = 60,
        risk_multiplier = 1.0, food_reduction_pct = 30, wolf_attack = 6, wolf_keeps_attack = false,
        robber_steal_pct = 9, tomb_robbery_kingdom_penalty = 6, mansion_enemy_theft_pct = 30,
        hint = "a house catches fire after 10 months on the OG install")
    levels.add(difficulty = Difficulty.hard, enemies_pct = 100, money_pct = 100, starting_kingdom = 50, sentiment = 50,
        risk_multiplier = 1.2, food_reduction_pct = 25, wolf_keeps_attack = true,
        robber_steal_pct = 12, tomb_robbery_kingdom_penalty = 8, mansion_enemy_theft_pct = 60,
        hint = "a house catches fire after 7 months on the OG install")
    levels.add(difficulty = Difficulty.very_hard, enemies_pct = 120, money_pct = 75, starting_kingdom = 40, sentiment = 40,
        risk_multiplier = 1.2, food_reduction_pct = 15, wolf_keeps_attack = true,
        robber_steal_pct = 15, tomb_robbery_kingdom_penalty = 10, mansion_enemy_theft_pct = 100,
        hint = "a house catches fire after 7 months on the OG install")
}
