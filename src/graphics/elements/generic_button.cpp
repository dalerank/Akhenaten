#include "generic_button.h"

#include "input/mouse.h"
#include "game/localization.h"

generic_button &generic_button::tooltip(textid t) {
    return tooltip((pcstr)localization().get_string(t));
}

generic_button &generic_button::tooltip(const xstring &t) { 
    _tooltip = t;
    return *this;
}

generic_button &generic_button::tooltip(const std::initializer_list<int> &t) {
    pcstr new_value = (pcstr)localization().get_string(*t.begin(), *(t.begin() + 1));
    return tooltip(new_value);
}
