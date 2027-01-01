module visitor_paths

require engine_natives
require game/look/route_images

let RECORDED_COLORS = fixed_array(COLOR_MASK_AMBER, COLOR_MASK_GREEN, COLOR_MASK_BLUE, COLOR_MASK_RED)
let OFF_SCREEN = int2(0)

struct PathLook {
    walker : FigureType
    color : uint = COLOR_MASK_AMBER
    dots : bool
    shift : int
}

[script_call]
function draw_visitor_paths(id : int) {
    let b & = unsafe(get_building(id))
    b.each_recorded_path($(place : int; walker : FigureType; tiles : array<Tile>#) {
        draw_path(tiles, PathLook(color = RECORDED_COLORS[place]))
    })
    b.each_visitor_trail($(walker : FigureType; tiles : array<Tile>#) {
        draw_path(tiles, PathLook(color = COLOR_MASK_NONE))
    })
}

function draw_walker_paths(b : Building; looks : array<PathLook>) {
    b.each_recorded_path($(place : int; walker : FigureType; tiles : array<Tile>#) {
        draw_path(tiles, looks.look_of(walker))
    })
    b.each_visitor_trail($(walker : FigureType; tiles : array<Tile>#) {
        draw_path(tiles, looks.look_of(walker))
    })
}

function look_of(looks : array<PathLook>; walker : FigureType) : PathLook {
    for (look in looks) {
        if (look.walker == walker) {
            return look
        }
    }
    return PathLook()
}

function draw_path(tiles : array<Tile>#; look : PathLook) {
    let images = pack_image(Pack.custom, ROUTE_IMAGES, 0)
    for (index in range(length(tiles))) {
        if (!tiles[index].valid) {
            continue
        }
        let at = pixel(tiles[index])
        if (at == OFF_SCREEN) {
            continue
        }
        var image = ROUTE_NODE
        if (index > 0 && !look.dots) {
            if (!tiles[index - 1].valid) {
                continue
            }
            image = route_image(tiles[index - 1].direction_to(tiles[index]))
        }
        draw_map_ghost(images + image, at + int2(look.shift, 0), look.color)
    }
}
