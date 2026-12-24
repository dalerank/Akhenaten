module shrines

require shrine

[building(type=shrine_osiris)]
struct ShrineOsiris : Shrine {
    function config(var p : building_static_params) {
        self.shrine_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 75)
            animations.base = Anim(pack = Pack.general, id = 75)
            overlay = Overlay.religion_osiris
            info_sound = "Wavs/shr_osiris.wav"
        }
    }
}

[building(type=shrine_ra)]
struct ShrineRa : Shrine {
    function config(var p : building_static_params) {
        self.shrine_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 74)
            animations.base = Anim(pack = Pack.general, id = 74)
            overlay = Overlay.religion_ra
            info_sound = "Wavs/SHR_RA.wav"
        }
    }
}

[building(type=shrine_ptah)]
struct ShrinePtah : Shrine {
    function config(var p : building_static_params) {
        self.shrine_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 73)
            animations.base = Anim(pack = Pack.general, id = 73)
            overlay = Overlay.religion_ptah
            info_sound = "Wavs/SHR_PTAH.wav"
        }
    }
}

[building(type=shrine_seth)]
struct ShrineSeth : Shrine {
    function config(var p : building_static_params) {
        self.shrine_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 72)
            animations.base = Anim(pack = Pack.general, id = 72)
            overlay = Overlay.religion_seth
            info_sound = "Wavs/SHR_SETH.wav"
        }
    }
}

[building(type=shrine_bast)]
struct ShrineBast : Shrine {
    function config(var p : building_static_params) {
        self.shrine_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 71)
            animations.base = Anim(pack = Pack.general, id = 71)
            overlay = Overlay.religion_bast
            info_sound = "Wavs/SHR_BAST.wav"
        }
    }
}
