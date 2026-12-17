module animal

require akhenaten

enum AnimalAction {
    herd_moved = 14
    move_to = 16
    herd_rest = 196
}

function advance_action(var f : Figure; action : AnimalAction) {
    f.advance_action(int(action))
}

struct Animal {
    f : Figure?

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
