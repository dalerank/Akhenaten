#pragma once

#include "core/archive.h"

struct figure_sound_t {
    xstring key;
    xstring sound;
    int group;
    int id;
    xstring text;
    int order = 0;
};
ANK_CONFIG_STRUCT(figure_sound_t, key, sound, group, id, text)

using figure_sounds_map = std::unordered_map<xstring, figure_sound_t>;
struct figure_sounds_t {
    figure_sounds_map data;

    figure_sound_t operator[](const xstring& key) const {
        auto it = data.find( key );
        return (it == data.end()) ? figure_sound_t{ "", "", 0, 0, key } : it->second;
    }
};

template <>
inline void archive::r<figure_sounds_t>(pcstr name, figure_sounds_t& v) {
    v.data.clear();
    r_objects(name, [&](pcstr key, archive arch) {
        const int order = (int)v.data.size();
        auto& sound = v.data[key];
        arch.r(sound);
        sound.key = key;
        sound.order = order;
    });
}