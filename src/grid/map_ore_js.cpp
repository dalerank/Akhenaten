#include "grid/granite.h"
#include "grid/limestone.h"
#include "grid/sandstone.h"
#include "grid/stone.h"
#include "js/js_game.h"

int __map_get_sandstone(tile2i tile) {
    return map_get_sandstone(tile);
}
ANK_FUNCTION_1(__map_get_sandstone)

int __map_get_stone(tile2i tile) {
    return map_get_stone(tile);
}
ANK_FUNCTION_1(__map_get_stone)

int __map_get_limestone(tile2i tile) {
    return map_get_limestone(tile);
}
ANK_FUNCTION_1(__map_get_limestone)

int __map_get_granite(tile2i tile) {
    return map_get_granite(tile);
}
ANK_FUNCTION_1(__map_get_granite)
