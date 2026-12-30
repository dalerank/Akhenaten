require tests/integral_test

let SPLIT = "gameplay_enhanced_labor_category_split"

function create_workplace(kind : BuildingType; tile : int2) : int {
    allow_building(kind)
    let id = create_building(kind, tile)
    test_building_set_houses_covered(id, 100)
    return id
}

function jobs_in(id : int) : int {
    let jobs = int(building_at(id).max_workers)
    check(jobs > 0, "jobs in the building {id}")
    return jobs
}

function needed(category : LaborCategory) : int {
    return labor_pool(category).workers_needed
}

function allocated(category : LaborCategory) : int {
    return labor_pool(category).workers_allocated
}

function set_priority(category : LaborCategory; priority : int) {
    city_labor_set_priority(int(category), priority)
}

[export]
function run_test() {
    test_ensure_city_session()
    check(!game_feature_default_bool(SPLIT), "the split is off by default")
    set_feature(SPLIT, false)
    let center = map_center()
    let yard = create_workplace(BuildingType.storage_yard, center)
    let pottery = create_workplace(BuildingType.pottery_workshop, center + int2(4, 0))
    let yard_jobs = jobs_in(yard)
    let pottery_jobs = jobs_in(pottery)

    city_labor_update()
    let together = needed(LaborCategory.industry_commerce)
    check_equal(needed(LaborCategory.storage), 0, "jobs in Storage without the split")
    check(together >= yard_jobs + pottery_jobs, "{together} jobs in Industry without the split")

    set_feature(SPLIT, true)
    city_labor_update()
    let storage = needed(LaborCategory.storage)
    let industry = needed(LaborCategory.industry_commerce)
    check(storage >= yard_jobs, "{storage} jobs in Storage")
    check(industry >= pottery_jobs && industry < together, "{industry} jobs in Industry, {together} without the split")

    set_priority(LaborCategory.storage, 0)
    set_city_labor_workers_available(storage)
    set_priority(LaborCategory.storage, 1)
    check(allocated(LaborCategory.storage) >= storage, "Storage goes first and gets all its workers")
    check_equal(allocated(LaborCategory.industry_commerce), 0, "workers left for Industry")

    let dock = create_workplace(BuildingType.dock, center + int2(0, 6))
    let dock_jobs = jobs_in(dock)
    city_labor_update()
    check(needed(LaborCategory.storage) >= yard_jobs + dock_jobs, "jobs in Storage with a dock")

    set_priority(LaborCategory.storage, 0)
    set_priority(LaborCategory.food_production, 0)
    set_priority(LaborCategory.storage, 2)
    check_equal(labor_pool(LaborCategory.storage).priority, 2, "the priority of Storage")
    save_and_load("test_labor_split.svx")
    set_feature(SPLIT, true)
    check_equal(labor_pool(LaborCategory.storage).priority, 2, "the priority of Storage after loading")
}
