#pragma once

#include "core/config_reflect.h"
#include "core/svector.h"
#include "core/xstring.h"
#include "figure/figure_type.h"

struct figure_speech_sound_t {
    e_figure_type speaker;
    int32_t speech;
};
ANK_CONFIG_STRUCT(figure_speech_sound_t, speaker, speech)

struct figure_speech_phrases_t {
    int32_t speech;
    svector<xstring, 20> files;
};
ANK_CONFIG_STRUCT(figure_speech_phrases_t, speech, files)

struct figure_speech_t {
    svector<figure_speech_sound_t, 64> sounds;
    svector<figure_speech_phrases_t, 64> phrases;
};
ANK_CONFIG_STRUCT(figure_speech_t, sounds, phrases)
