#include "message_dialog_troop_request.h"

#include "city/city_message.h"
#include "city/military.h"
#include "graphics/image.h"
#include "game/localization.h"
#include "core/string.h"
#include "scenario/distant_battle.h"
#include "empire/empire.h"

void ui::message_dialog_troop_request::init_data(xstring text_id, int message_id, void (*background_callback)(void)) {
    message_dialog_base::init_data(text_id, message_id, background_callback);

    int image_id = message_picture_id(localization().message(text_id));
    if (message_id != -1) {
        const int background_img = message_manager().get(message_id).background_img;
        if (background_img && background_img != messages::IMAGE_FROM_SCHEME) {
            image_id = background_img;
        }
    }

    const image_t* img = image_id ? image_get(image_id) : nullptr;
    ui["image"].image(img ? img->desc() : image_desc{});
}

void ui::message_dialog_troop_request::draw_background_content() {
    const lang_message& msg = localization().message(text_id);
    draw_content(msg);
}

void ui::message_dialog_troop_request::draw_city_message_text(const lang_message& msg) {
    xstring text = resolve_message_body(msg);
    if (!text) {
        return;
    }

    bstring1024 header;
    format_city_message_header(header);

    int months_until_battle = distant_battles().battle.months_until_battle;
    int enemy_strength = distant_battles().enemy_strength();
    int distant_city_id = distant_battles().battle.city;

    bstring1024 full_text;

    if (months_until_battle > 0 && distant_city_id >= 0) {
        const empire_city* distant_city = empire().city(distant_city_id);
        xstring city_name = distant_city ? ui::str(21, distant_city->name_id) : xstring("Unknown City");

        int strength_text_id = 75;
        if (enemy_strength < 46) {
            strength_text_id = 73;
        } else if (enemy_strength < 89) {
            strength_text_id = 74;
        }

        full_text.printf("%s @P%s @P%s %s %s %s %d %s",
                         header.c_str(),
                         text.c_str(),
                         ui::str(52, 72),
                         city_name.c_str(),
                         ui::str(52, strength_text_id),
                         ui::str(8, 4),
                         months_until_battle,
                         ui::str(12, 1));
    } else {
        full_text.printf("%s @P%s @P%s", header.c_str(), text.c_str(), ui::str(12, 1));
    }

    ui["content_text"] = full_text;
}
