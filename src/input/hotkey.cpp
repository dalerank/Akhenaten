#include "hotkey.h"
#include "core/xvalue.h"

hotkeys& hotkey_state() {
    return xvalue<hotkeys>::ref();
}

void hotkeys::reset() {
    enter_pressed = 0;
    escape_pressed = 0;
}
