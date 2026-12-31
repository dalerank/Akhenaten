module animal

require game/map

enum AnimalAction {
    hunted = 12
    herd_moved = 14
    move_to = 16
    herd_rest = 196
}

function advance_action(var f : Figure; action : AnimalAction) {
    f.advance_action(int(action))
}

function herd_spot(center : Tile; first : int; impassable : int) : Tile {
    for (i in range(HERD_LAYOUT_SPOTS)) {
        let t = center + herd_layout_offset((first + i) % HERD_LAYOUT_SPOTS)
        if (is_passable(t, impassable)) {
            return t
        }
    }
    return Tile()
}

struct Animal {
    f : Figure?

    function herd_center() : Tile {
        let destination = f.herd_destination
        let home = f.herd_home
        return destination.valid ? destination : (home.valid ? home : f.tile)
    }

    function keep_tile_direction() {
        f.direction = f.previous_tile_direction
    }

    function go_to(tile : Tile) {
        f.set_destination(tile)
        f.route_remove()
    }

    function wait_is_over() : bool {
        f.wait_ticks = int16(int(f.wait_ticks) - 1)
        return int(f.wait_ticks) <= 0
    }

    function create() {
    }

    function post_load() {
        f.default_post_load()
    }

    function action() {
    }

    function animation() {
        f.set_default_animation()
    }

    function image() {
        f.set_default_image()
    }

    function acquire_attack() {
    }

    function damaged(damage : int) {
    }

    function herd_moved() {
        f.advance_action(AnimalAction.herd_moved)
    }

    function herd_rest() {
        f.advance_action(AnimalAction.herd_rest)
    }

    function herd_scare() {
    }

    function move_to() {
        f.advance_action(AnimalAction.move_to)
    }
}
