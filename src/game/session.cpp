#include "game/session.h"

game_session_t& game_session() {
    static game_session_t instance;
    return instance;
}
