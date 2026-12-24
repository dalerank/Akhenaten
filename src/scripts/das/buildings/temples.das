module temples

require temple

[building(type=temple_osiris)]
struct TempleOsiris : Temple {
    function config(var p : building_static_params) {
        self.temple_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 25)
            animations.base = Anim(pack = Pack.general, id = 25)
            animations.work = Anim(pos = int2(77, -106), pack = Pack.general, id = 25, offset = 1, max_frames = 12)
            overlay = Overlay.religion_osiris
            city_sound = "temple_osiris"
            meta.text_id = 92
            info_sound = "Wavs/tem_osiris_l.wav"
        }
    }
}

[building(type=temple_ra)]
struct TempleRa : Temple {
    function config(var p : building_static_params) {
        self.temple_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 19)
            animations.base = Anim(pack = Pack.general, id = 19)
            animations.work = Anim(pos = int2(75, -116), pack = Pack.general, id = 19, offset = 1, max_frames = 12)
            overlay = Overlay.religion_ra
            city_sound = "temple_ra"
            meta.text_id = 93
            info_sound = "Wavs/tem_RA_L.wav"
        }
    }
}

[building(type=temple_ptah)]
struct TemplePtah : Temple {
    function config(var p : building_static_params) {
        self.temple_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 20)
            animations.base = Anim(pack = Pack.general, id = 20)
            animations.work = Anim(pos = int2(94, -85), pack = Pack.general, id = 20, offset = 1, max_frames = 12)
            overlay = Overlay.religion_ptah
            city_sound = "temple_ptah"
            meta.text_id = 94
            info_sound = "Wavs/tem_ptah_l.wav"
        }
    }
}

[building(type=temple_seth)]
struct TempleSeth : Temple {
    function config(var p : building_static_params) {
        self.temple_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 21)
            animations.base = Anim(pack = Pack.general, id = 21)
            animations.work = Anim(pos = int2(78, -108), pack = Pack.general, id = 21, offset = 1, max_frames = 12)
            overlay = Overlay.religion_seth
            city_sound = "temple_seth"
            meta.text_id = 95
            info_sound = "Wavs/tem_seth_l.wav"
        }
    }
}

[building(type=temple_bast)]
struct TempleBast : Temple {
    function config(var p : building_static_params) {
        self.temple_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 76)
            animations.base = Anim(pack = Pack.general, id = 76)
            animations.work = Anim(pos = int2(85, -100), pack = Pack.general, id = 76, offset = 1, max_frames = 12)
            overlay = Overlay.religion_bast
            city_sound = "temple_bast"
            meta.text_id = 96
            info_sound = "Wavs/tem_bast_l.wav"
        }
    }
}
