#include "figure_standart_bearer.h"

#include "core/config_registry.h"
#include "graphics/image.h"
#include "graphics/painter.h"

REPLICATE_STATIC_PARAMS_FROM_CONFIG(figure_standard_bearer);

void figure_standard_bearer::draw_main_sprite(painter &ctx, vec2i pixel, int hightlight) {
    if (formations().get(base.formation_id)->in_distant_battle) {
        return;
    }

    const formation* m = formations().get(base.formation_id);
    // base
    const animation_t &pole = anim("pole");
    const int morale = (pole.max_frames * (21.f - m->morale / 5) / 21.f);
    const image_t *img = image_get(pole.first_img() + morale);
    const vec2i pole_offset = vec2i(0, -img->height);
    ctx.img_generic(img, pixel + pole_offset);

    // flag
    const image_t *flag = image_get(base.animctx.start_frame());
    const vec2i flag_offset = vec2i(0, -flag->height);
    //if (m->is_halted) 
    {
        ctx.img_generic(base.main_image_id, pixel + pole_offset + flag_offset);
    }

    // top icon
    int icon_image_id = anim("sign").first_img() + formations().get(base.formation_id)->batalion_id - 1;
    const vec2i icon_offset = vec2i(0, -image_get(icon_image_id)->height);
    ctx.img_generic(icon_image_id, pixel + flag_offset + pole_offset + icon_offset);
}
