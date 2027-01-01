module route_images

require engine_natives

let ROUTE_IMAGES = 1
let ROUTE_ALONG_Y = 0
let ROUTE_ALONG_X = 1
let ROUTE_NODE = 3
let ROUTE_CORNER = 10

function route_image(direction : int) : int {
    if (direction % 2 != 0 || direction == DIR_FIGURE_NONE) {
        return ROUTE_CORNER
    }
    return (direction + view_orientation()) % 4 == 0 ? ROUTE_ALONG_Y : ROUTE_ALONG_X
}
