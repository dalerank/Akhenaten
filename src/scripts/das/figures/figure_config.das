module figure_config

require ../buildings/building_config.das public

struct Sound {
    file : string
    text : string
}

function operator . (var sounds : figure_sounds_t; key : string; s : Sound) {
    fill(sounds.add(key), s)
}

function fill(var sound : figure_sound_t; s : Sound) {
    sound.sound = s.file
    sound.text = s.text
}
