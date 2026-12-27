#include "sound/sound_music.h"
#include "sound/sound_speech.h"
#include "js/js.h"
#include "js/js_defines.h"
#include "js/js_game.h"
#include "mujs/mujs.h"
#include "sound/sound.h"
#include "sound/sound_city.h"

void __sound_city_init() {
    sound_city().init();
}
ANK_FUNCTION(__sound_city_init)

void __sound_city_stop() {
    sound_city().stop();
}
ANK_FUNCTION(__sound_city_stop)

int __sound_channel_count() {
    return static_cast<int>(sound_manager().channels().size());
}
ANK_FUNCTION(__sound_channel_count)

static void js_sound_music_stop(js_State *J) {
    sound_music().stop();
    J->pushundefined();
}

static void js_sound_music_update(js_State *J) {
    sound_music().update(!!js_tointeger(J, 1));
    J->pushundefined();
}

static void js_sound_speech_stop(js_State *J) {
    sound_speech().stop();
    J->pushundefined();
}

static void js_sound_speech_play(js_State *J) {
    const xstring path = js_toxstring(J, 1);
    js_pushboolean(J, sound_speech().play_file(path.c_str()));
}

static void js_sound_play_intro(js_State *J) {
    sound_music().play_intro();
    J->pushundefined();
}

void js_register_sound_object(js_State *J) {
    js_getglobal(J, "__game_sound");
    if (J->isobject(-1)) {
        js_pop(J, 1);
        return;
    }
    js_pop(J, 1);

    J->newobject();
    REGISTER_FUNCTION(J, js_sound_music_stop, "music_stop", 0);
    REGISTER_FUNCTION(J, js_sound_music_update, "music_update", 1);
    REGISTER_FUNCTION(J, js_sound_speech_stop, "speech_stop", 0);
    REGISTER_FUNCTION(J, js_sound_speech_play, "speech_play", 1);
    REGISTER_FUNCTION(J, js_sound_play_intro, "play_intro", 0);
    js_setglobal(J, "__game_sound");
}
