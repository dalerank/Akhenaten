require tests/tombs

let ROAM = 12
let WORK = 14
let CORPSE = 149
let CORPSE_TICKS = 128
let TICKS_BEFORE_SAVE = 60
let LOAD = 100
let SAVE = "484_ghost"

struct Guild {
    building : int
    tile : int2

    function const reset() {
        city_remove_figures(int(FigureType.tomb_artisan))
        self.staff()
        stock_guild(self.building, self.one_team(), LOAD, LOAD)
    }

    function const one_team() : int {
        return (int(building_at(self.building).max_workers) + 3) / 4
    }

    function const staff() {
        test_building_set_workers(self.building, self.one_team())
    }

    function const send() : int {
        test_building_spawn_figure(self.building)
        return guild_artisan(self.building)
    }

    function const artisan(action : int) : int {
        self.reset()
        let id = create_figure(FigureType.tomb_artisan, self.tile + int2(0, 3))
        test_figure_set_home(id, self.building)
        test_figure_set_action(id, action)
        test_figure_set_wait_ticks(id, 0)
        return id
    }
}

function artisans() : int {
    return test_count_figures(FigureType.tomb_artisan)
}

function act(id, ticks : int) {
    for (_ in range(ticks)) {
        test_figure_action_perform(id)
    }
}

function check_artisan(id, action : int; visible : bool; when : string) {
    check_equal(test_figure_is_alive(id), 1, "the artisan is alive {when}")
    check_equal(test_figure_get_action(id), action, "the action of the artisan {when}")
    check_equal(test_figure_is_visible(id) != 0, visible, "the artisan is visible {when}")
}

function check_ghost(guild : Guild) {
    guild.reset()
    let ghost = guild.send()
    check_equal(artisans(), 1, "the artisans of a guild without a task")
    check_artisan(ghost, CORPSE, false, "as a ghost")
    check_equal(building_at(guild.building).stored_resource(Resource.clay), LOAD, "the clay after the ghost")
    check_equal(building_at(guild.building).stored_resource(Resource.paint), LOAD, "the paint after the ghost")
    check_equal(guild.send(), ghost, "the ghost keeps its place in the guild")
    check_equal(artisans(), 1, "the artisans of a guild with a ghost")

    act(ghost, TICKS_BEFORE_SAVE)
    check(test_save_memory(SAVE) && test_load_memory(SAVE), "the save and the load")
    test_drop_memory_save(SAVE)
    check_artisan(ghost, CORPSE, false, "after the load")
    check_equal(test_figure_get_wait_ticks(ghost), TICKS_BEFORE_SAVE, "the ticks of the ghost after the load")

    guild.staff()
    act(ghost, CORPSE_TICKS - TICKS_BEFORE_SAVE - 1)
    check_equal(test_figure_is_alive(ghost), 1, "the ghost before its last tick")
    act(ghost, 1)
    check_not_equal(test_figure_is_alive(ghost), 1, "the ghost after its last tick")
    let next = guild.send()
    check(next != 0, "the guild sends a new ghost")
    check_equal(test_figure_get_wait_ticks(next), 0, "the ticks of the new ghost")
}

function check_dying(guild : Guild) {
    let dying = guild.artisan(ROAM)
    test_figure_kill(dying)
    check_equal(test_figure_is_dying(dying), 1, "the artisan dies")
    guild.send()
    check_equal(artisans(), 0, "the artisans of a guild with a dying one")
}

function check_random(guild : Guild) {
    let walker = guild.artisan(ROAM)
    test_random_set_state(12345, 67890)
    test_random_generate_next()
    let next = test_random_iv1()
    test_random_set_state(12345, 67890)
    act(walker, 1)
    check_equal(test_random_iv1(), next, "the random number after one tick of a roaming artisan")
}

[export]
function run_test() {
    start_monument_city()
    let id = test_building_place(BuildingType.artisans_guild, map_center())
    check_building_placed(id, BuildingType.artisans_guild)
    let guild = Guild(building = id, tile = building_tile(id))
    check_ghost(guild)
    check_dying(guild)

    let roamer = guild.artisan(ROAM)
    test_figure_set_roam_length(roamer, test_figure_type_max_roam(FigureType.tomb_artisan) - 1)
    act(roamer, 1)
    check_artisan(roamer, CORPSE, true, "after the last step without a road")

    let worker = guild.artisan(WORK)
    test_figure_set_visible(worker, 0)
    act(worker, 1)
    check_artisan(worker, ROAM, true, "without a work site")
    check_random(guild)
}
