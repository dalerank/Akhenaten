module building_config

struct Anim {
    pos : int2
    pack : Pack
    id : int
    offset : int
    path : string
    max_frames : int
    duration : int
    start_frame : int
    can_reverse : bool
    reverse : bool
    internal_offset : bool
    loop : bool = true
}

struct OverlayAnim {
    pos : int2
    pack : Pack
    id : int
    offset : int
    max_frames : int
    duration : int
    resource : Resource
    stack : bool
    step : int2
    max_count : int
    default_active : bool
}

function operator . (var anims : animations_t; key : string; a : Anim) {
    fill(anims.add(key), a)
}

function fill(var anim : animation_t; a : Anim) {
    with (anim) {
        pos = a.pos
        pack = int16(int(a.pack))
        id = int16(a.id)
        offset = int16(a.offset)
        path = a.path
        max_frames = int8(a.max_frames)
        duration = int8(max(a.duration, 1))
        start_frame = int8(a.start_frame)
        can_reverse = a.can_reverse
        reverse = a.reverse
        loop = a.loop
    }
    anim.set_internal_offset(a.internal_offset)
}

function operator . (var anims : overlay_anims_t; key : string; a : OverlayAnim) {
    fill(anims.add(key), a)
}

function fill(var anim : building_overlay_anim; a : OverlayAnim) {
    with (anim) {
        pos = a.pos
        pack = int16(int(a.pack))
        id = int16(a.id)
        offset = int16(a.offset)
        max_frames = int8(a.max_frames)
        duration = int8(a.duration)
        resource = a.resource
        stack = a.stack
        step = a.step
        max_count = int8(a.max_count)
        default_active = a.default_active
    }
}
