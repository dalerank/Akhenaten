require tests/integral_test
require daslib/strings_boost

struct Steps {
    phase : string
    names : string
}

let SCHEDULE = fixed_array(
    Steps(phase = "TICK_BEGIN", names = "housing_type_counts random undo_time floods buildings_tick"),
    Steps(phase = "TICK", names = "religion@1 tree_growth@2 kingdome@4 irrigation_value@5 formations@5 natives_land@6"),
    Steps(phase = "TICK", names = "road_network@7 stocks@8 house_service_decay@9 desirability@10 trade_export_keep@11"),
    Steps(phase = "TICK", names = "houses_covered_decay@12 storageyard_stocks@16 food_stocks@17 vegetation_growth@18"),
    Steps(phase = "TICK", names = "open_water_access@19 industry_production@20 kingdome_access@21 population_room@22"),
    Steps(phase = "TICK", names = "migration@23 population_yearly@23 population_workers@23 population_milestones@23"),
    Steps(phase = "TICK", names = "evict_overcrowded@24 labor@25 water_supply@27 religion_supply@28"),
    Steps(phase = "TICK", names = "formations_skip_morale@29 crime@30 tower_sentry_decay@31 generate_figures@31"),
    Steps(phase = "TICK", names = "empire_traders@32 trade@32 building_counters@33 coverage@33 health_coverage@33 farms@33"),
    Steps(phase = "TICK", names = "distribute_treasury@34 house_health@35 culture_aggregates@36 malaria_risk@37"),
    Steps(phase = "TICK", names = "building_desirability@38 house_evolve@39 building_state@40 burning_ruins@43"),
    Steps(phase = "TICK", names = "building_destroying@44 reset_protesters@44 criminals@45 building_malaria_risk@46"),
    Steps(phase = "TICK", names = "house_tax_coverage_decay@48 avg_coverage_49@49"),
    Steps(phase = "TICK_CITY_END", names = "plagues"),
    Steps(phase = "MONTH_CITY", names = "migration_month health_month population_at_levels taxes_month finance_month"),
    Steps(phase = "MONTH_CITY", names = "food_monthly resource_month food_supply_month allowed_foods population_record"),
    Steps(phase = "MONTH_CITY", names = "local_cults festival buildings_month fishing_points kingdome_month"),
    Steps(phase = "MONTH_CITY", names = "tomb_robbers_month"),
    Steps(phase = "MONTH", names = "distant_battle_month random_month empire_month random_events invasions scenario_events"),
    Steps(phase = "MONTH", names = "invasion_bind_resolutions invasion_process morale_at_rest messages roads_images"),
    Steps(phase = "MONTH", names = "land_citizen_routing locusts_month"),
    Steps(phase = "YEAR", names = "empire_expansion undo_disable simtime_year population_yearly_request"),
    Steps(phase = "YEAR", names = "population_house_types taxes_year finance_year migration_year monuments_year"),
    Steps(phase = "YEAR", names = "yearly_trade_amounts ratings_year temple_complexes buildings_year"),
    Steps(phase = "MONTH_END", names = "ratings_month event_advance_month"),
    Steps(phase = "WEEK", names = "food_weekly industry_nearby_houses event_advance_week"),
    Steps(phase = "DAY", names = "distant_battle invasion_auto_resolve sentiment criminals_day funeral_walkers plague_day"),
    Steps(phase = "DAY", names = "flotsam buildings_day figures_day population_day architect_coverage victory"),
    Steps(phase = "DAY", names = "event_advance_day"),
    Steps(phase = "TICK_END", names = "figures scenario fog_of_war construction_blessing")
)

[export]
function run_test() {
    var want : array<string>
    for (row in SCHEDULE) {
        for (name in split(row.names, " ")) {
            want.push("SIM_PHASE_{row.phase}:sim_step_{name}")
        }
    }
    var got <- split(test_sim_schedule(), ";")
    if (!empty(got) && empty(got[length(got) - 1])) {
        got.pop()
    }
    check_equal(length(got), length(want), "the number of steps")
    for (i in range(min(length(got), length(want)))) {
        check_equal(got[i], want[i], "the step {i}")
    }
}
