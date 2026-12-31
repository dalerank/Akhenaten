#include "figure_standart_bearer.h"

#include "core/config_registry.h"
#include "graphics/image.h"

#include <algorithm>

REPLICATE_STATIC_PARAMS_FROM_CONFIG(figure_standard_bearer);

void figure_standard_bearer::draw_main_sprite(painter& ctx, vec2i pixel, int highlight) {
    const formation& company = *formations().get(base.formation_id);
    if (company.in_distant_battle) {
        return;
    }

    const animation_t& pole = anim("pole");
    const animation_t& training = anim("training");
    const int pole_id = pole.first_img() + std::max(0, pole.max_frames - 1 - company.morale / 5);
    const int training_id = training.first_img() + std::max(0, training.max_frames - 1 - (company.experience + 3) / 5);
    const int emblem_id = anim("emblem").first_img() + std::max(0, company.batalion_id - 1);

    const image_t* pole_image = image_get(pole_id);
    const image_t* flag_image = image_get(base.main_image_id);
    const image_t* emblem_image = image_get(emblem_id);
    if (!pole_image || !flag_image || !emblem_image) {
        return;
    }

    const vec2i pole_pos = pixel - pole_image->animation.sprite_offset;
    const vec2i flag_pos = pole_pos - vec2i(0, flag_image->height);
    if (company.ship_figure_id) {
        base.draw_part(ctx, emblem_id, flag_pos);
        return;
    }

    base.draw_part(ctx, pole_id, pole_pos);
    base.draw_part(ctx, training_id, pole_pos);
    base.draw_part(ctx, base.main_image_id, flag_pos);
    base.draw_part(ctx, emblem_id, flag_pos - vec2i(0, emblem_image->height));
}
