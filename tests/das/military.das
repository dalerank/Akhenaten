module military shared public

require tests/integral_test public

let TOWER_WORKERS = 10

let ROYAL_ARMY = fixed_array(
    FigureType.enemy_kingdome_javelin, FigureType.enemy_kingdome_infantry, FigureType.enemy_kingdome_mounted
)

enum SentryAction {
    at_rest = 170
    going_to_tower = 174
}

function is_alive(id : int) : bool {
    return test_figure_is_alive(id) == 1
}

function figures_of(kind : FigureType) : array<int> {
    var ids : array<int>
    for (id in range(1, MAX_FIGURES)) {
        if (figure_get_type(id) == int(kind) && is_alive(id)) {
            ids.push(id)
        }
    }
    return <- ids
}

function check_enemy_class(kind : FigureType) {
    check(test_enemy_figure_registered(kind), "{kind} has an enemy class")
}

function create_enemy(kind : FigureType; tile : int2) : int {
    let id = create_figure(kind, tile)
    check(figure_is_valid(id) && test_figure_is_enemy(id) != 0, "{kind} is an enemy")
    check_equal(figure_get_type(id), int(kind), "the type of {kind}")
    test_figure_action_perform(id)
    check(figure_is_valid(id), "{kind} is there after its first action")
    check_equal(figure_get_type(id), int(kind), "the type of {kind} after its first action")
    return id
}

function create_on_flooded_ground(kind : FigureType) : int {
    let id = create_figure(kind, map_center() + int2(4))
    let tile = figure_get_tile(id)
    test_make_floodplain_water(tile.x, tile.y)
    test_figure_action_perform(id)
    return id
}

function place_military(kind : BuildingType) : int {
    allow_building(kind)
    let id = test_building_place(kind)
    check(id != 0, "{kind} is placed")
    return id
}

function place_fort(kind : BuildingType) : int {
    allow_building(BuildingType.fort_ground)
    return place_military(kind)
}

function formation_of(fort : int) : int {
    return int(building_at(fort).formation_id)
}

function create_tower(tile : int2) : int {
    let tower = create_building(BuildingType.mud_tower, tile)
    test_building_force_road_access(tower)
    test_building_set_workers(tower, TOWER_WORKERS)
    test_make_wall(tile.x, tile.y)
    return tower
}

function post_to_tower(kind : FigureType; tower : int; slot : BuildingSlot; tile : int2) : int {
    let id = create_figure(kind, tile)
    test_figure_set_home(id, tower)
    test_building_set_figure_slot(tower, int(slot), id)
    return id
}

struct ShootingRange {
    missile : FigureType
    shooter : int
    target : FigureType
    targets : int

    function place(kind : FigureType) : int {
        city_remove_figures(int(self.missile))
        city_remove_figures(int(self.target))
        self.target = kind
        self.targets++
        return create_figure(kind, map_center() + int2(self.targets, 0))
    }

    function missile_at(id : int) : int {
        let tile = figure_get_tile(id)
        let shot = test_missile_create(self.shooter, self.missile, tile.x, tile.y)
        check(shot != 0, "{self.missile} is shot")
        return shot
    }

    function shoot(id : int) : int {
        let damage = test_figure_get_damage(id)
        test_figure_action_perform(self.missile_at(id))
        return test_figure_get_damage(id) - damage
    }

    function check_shot(kind : FigureType; damage : int) {
        let id = self.place(kind)
        check_equal(self.shoot(id), damage, "the damage of {self.missile} to {kind}")
        check(is_alive(id), "{kind} is alive after the shot")
    }

    function check_kill(kind : FigureType; damage_before : int) {
        let id = self.place(kind)
        test_figure_set_damage(id, damage_before)
        self.shoot(id)
        check(!is_alive(id), "{kind} with the damage {damage_before} dies of {self.missile}")
    }
}

function start_shooting(missile, shooter : FigureType) : ShootingRange {
    test_reload_city_session()
    return ShootingRange(missile = missile, target = missile, shooter = create_figure(shooter, map_center()))
}
