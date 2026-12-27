#include "figure_shipwreck.h"

#include "core/animkeys.h"
#include "js/js_register.h"

REPLICATE_STATIC_PARAMS_FROM_CONFIG(figure_shipwreck);

bool figure_shipwreck::window_info_image(int& image_id) {
    image_id = anim(animkeys().big_image).first_img();
    return true;
}

void figure_shipwreck::create(tile2i tile) {
    das_vm().script_call("spawn_shipwreck", {bvariant(tile)});
}
