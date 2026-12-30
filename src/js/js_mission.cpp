#include "js/js_game.h"
#include "scenario/mission_script.h"

bool __mission_exists(int id) {
    return mission_script_t::exists(id);
}
ANK_FUNCTION_1(__mission_exists);
