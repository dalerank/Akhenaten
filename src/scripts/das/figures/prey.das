module prey

let boats = fixed_array(
    FigureType.fishing_boat, FigureType.trade_ship, FigureType.ferry_boat, FigureType.transport_ship,
    FigureType.warship, FigureType.shipwreck, FigureType.enemy_transport, FigureType.enemy_warship,
    FigureType.enemy_egyptian_transport_ship, FigureType.enemy_egyptian_warship
)

function add_boats(var prey : figure_type_list) {
    for (boat in boats) {
        prey.push(boat)
    }
}

function is_boat(figure_type : FigureType) : bool {
    for (boat in boats) {
        if (figure_type == boat) {
            return true
        }
    }
    return false
}

function is_alive(id : int) : bool {
    let other = figure_view(id)
    return other != null && other.alive
}

function is_standing(id : int) : bool {
    let other = figure_view(id)
    return other != null && other.alive && other.action_state != ACTION_CORPSE
}

function is_food(hunter : Figure; other : FigureView) : bool {
    return (other.id != int(hunter.id) && other.action_state != ACTION_CORPSE
        && other.figure_type != hunter.figure_type && other.category != FIGURE_CATEGORY_INACTIVE
        && !is_boat(other.figure_type))
}

function prey_on_tile(hunter : Figure; tile : Tile) : int {
    var id = tile.figure_id()
    if (id == 0 || (tile.terrain() & TERRAIN_DIKE) != 0) {
        return 0
    }
    var steps = 0
    while (id > 0 && steps < MAX_FIGURES) {
        let other = figure_view(id)
        if (other == null) {
            return 0
        }
        if (other.alive && hunter.is_food(*other)) {
            return id
        }
        id = other.next_on_tile
        steps++
    }
    return 0
}

function find_prey(hunter : Figure; radius : int) : int {
    let center = hunter.tile
    let here = hunter.prey_on_tile(center)
    if (here != 0) {
        return here
    }
    for (distance in range(1, radius + 1)) {
        let last = map_ring_end(1, distance)
        var i = map_ring_next_figure(center, map_ring_start(1, distance), last, hunter.figure_type)
        while (i < last) {
            let id = hunter.prey_on_tile(center + map_ring_offset(i))
            if (id != 0) {
                return id
            }
            i = map_ring_next_figure(center, i + 1, last, hunter.figure_type)
        }
    }
    return 0
}
