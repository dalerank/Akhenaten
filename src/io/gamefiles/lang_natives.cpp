#include "lang.h"

#include "core/profiler.h"
#include "core/script_native.h"
#include "graphics/elements/lang_text.h"
#include "graphics/font.h"
#include "game/game_config.h"
#include "window/plain_message_dialog.h"

int __game_languages_count() {
    return (int)localization().languages().size();
}
ANK_FUNCTION(__game_languages_count)

xstring __game_language_caption(int index) {
    const auto& langs = localization().languages();
    if (index < 0 || index >= (int)langs.size())
        return {};
    return langs[index].caption;
}
ANK_FUNCTION(__game_language_caption)

xstring __game_language_id(int index) {
    const auto& langs = localization().languages();
    if (index < 0 || index >= (int)langs.size())
        return {};

    return langs[index].lang;
}
ANK_FUNCTION(__game_language_id)

xstring __game_language_current() {
    return game_features::gameopt_language.to_string();
}
ANK_FUNCTION(__game_language_current)

xstring __game_language_loaded() {
    return localization().current_language().lang;
}
ANK_FUNCTION(__game_language_loaded)

bool __game_language_set_current(xstring lang) {
    const auto& langs = localization().languages();
    const auto it = std::find_if(langs.begin(), langs.end(), [lang](auto& l) { return l.lang == lang; });
    const int index = static_cast<int>(std::distance(langs.begin(), it));
    if (index < 0 || index >= (int)langs.size()) {
        return false;
    }

    game_features::gameopt_language = it->lang;
    if (!localization().set_language(it->lang)) {
        game_features::gameopt_language = localization().current_language().lang;
        window_plain_message_dialog_show("#TR_INVALID_LANGUAGE_TITLE", "#TR_INVALID_LANGUAGE_MESSAGE", SOURCE_LOCATION);
        return false;
    }
    return true;
}
ANK_FUNCTION(__game_language_set_current)

xstring __lang_message_title_text(int mm_text_id) {
    const xstring mm_msg = localization().message_key((uint16_t)mm_text_id);
    const lang_message& model_msg = localization().message(mm_msg);
    return model_msg.title.text;
}
ANK_FUNCTION(__lang_message_title_text)

xstring __lang_message_subtitle_text(int mm_text_id) {
    const xstring mm_msg = localization().message_key((uint16_t)mm_text_id);
    const lang_message& model_msg = localization().message(mm_msg);
    return model_msg.subtitle.text;
}
ANK_FUNCTION(__lang_message_subtitle_text)

xstring __lang_message_content_text(int mm_text_id) {
    const xstring mm_msg = localization().message_key((uint16_t)mm_text_id);
    const lang_message& model_msg = localization().message(mm_msg);
    return model_msg.content.text;
}
ANK_FUNCTION(__lang_message_content_text)

xstring __lang_get_message_id(int mm_text_id) {
    return localization().message_key(mm_text_id);
}
ANK_FUNCTION(__lang_get_message_id)

int __lang_get_message_uid(xstring message_key) {
    return (int)localization().message_uid(message_key);
}
ANK_FUNCTION(__lang_get_message_uid)