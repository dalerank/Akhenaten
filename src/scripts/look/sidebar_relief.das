module sidebar_relief

require engine_natives

let SIDEBAR_IMAGE = 121
let RELIEF_TOP = 480
let RELIEF_HEIGHT = 285

enum Relief {
    wide = 4
    narrow = 5
}

function draw_sidebar_relief(relief : Relief; from : int2) {
    let image = image_id(Pack.general, SIDEBAR_IMAGE, int(relief))
    let bottom = screen_height()
    var y = from.y
    while (y < bottom) {
        ui_draw_texture(int2(from.x, y), image)
        y += RELIEF_HEIGHT
    }
}

[script_call]
function draw_editor_sidebar_relief(x : int) {
    draw_sidebar_relief(Relief.wide, int2(x, RELIEF_TOP))
}
