module route_images

require engine_natives

let ROUTE_IMAGES = 1
let ROUTE_ALONG_Y = 0
let ROUTE_ALONG_X = 1
let ROUTE_NODE = 3
let ROUTE_CORNER = 10

function route_image(direction : int) : int {
    return (direction == 0 || direction == 4 ? ROUTE_ALONG_Y
        : direction == 2 || direction == 6 ? ROUTE_ALONG_X : ROUTE_CORNER)
}
