#include "image_button.h"

#include "game/localization.h"
#include "graphics/image.h"
#include "graphics/elements/ui.h"
#include "core/custom_span.hpp"

image_button& image_button::tooltip(textid t) {
    _tooltip = (pcstr)localization().get_string(t);
    return *this;
}
image_button &image_button::tooltip(const xstring &t) { _tooltip = t; return *this; }
