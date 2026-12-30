#include "js/js.h"
#include "js/js_defines.h"
#include "js/js_game.h"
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
