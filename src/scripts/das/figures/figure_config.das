module figure_config

require game/anim public
require game/config_values public

struct FigureRecord {
    f : Figure?
}

struct Sound {
    file : string
    text : string
    group : int
}

function operator . (var sounds : figure_sounds_t; key : string; s : Sound) {
    fill(sounds.add(key), s)
}

function add(var sounds : figure_sounds_t; key : string; s : Sound) {
    fill(sounds.add(key), s)
}

function fill(var sound : figure_sound_t; s : Sound) {
    sound.sound = s.file
    sound.text = s.text
    sound.group = s.group
}

function add_quote(var sounds : figure_sounds_t; key : string) {
    fill(sounds.add(key), Sound(file = "{key}.wav", text = "#{key}"))
}

function add_quotes(var sounds : figure_sounds_t; prefix : string; quotes : string[]) {
    for (quote in quotes) {
        sounds.add_quote("{prefix}_{quote}")
    }
}

function add_steps(var cycle : cycle_list; steps : array<int>) {
    for (step in steps) {
        cycle.push(uint8(step))
    }
}
