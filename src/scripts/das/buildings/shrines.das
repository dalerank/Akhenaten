module shrines

require shrine

[building(type=shrine_osiris)]
struct ShrineOsiris : Shrine {
    function config(var p : building_static_params) {
        self.shrine_config(p)
        p {
            overlay = Overlay.religion_osiris
            info_sound = "Wavs/shr_osiris.wav"

            animations {
                Anim preview { pack = Pack.general; id = 75 }
                Anim base { pack = Pack.general; id = 75 }
            }
        }
    }
}

[building(type=shrine_ra)]
struct ShrineRa : Shrine {
    function config(var p : building_static_params) {
        self.shrine_config(p)
        p {
            overlay = Overlay.religion_ra
            info_sound = "Wavs/SHR_RA.wav"

            animations {
                Anim preview { pack = Pack.general; id = 74 }
                Anim base { pack = Pack.general; id = 74 }
            }
        }
    }
}

[building(type=shrine_ptah)]
struct ShrinePtah : Shrine {
    function config(var p : building_static_params) {
        self.shrine_config(p)
        p {
            overlay = Overlay.religion_ptah
            info_sound = "Wavs/SHR_PTAH.wav"

            animations {
                Anim preview { pack = Pack.general; id = 73 }
                Anim base { pack = Pack.general; id = 73 }
            }
        }
    }
}

[building(type=shrine_seth)]
struct ShrineSeth : Shrine {
    function config(var p : building_static_params) {
        self.shrine_config(p)
        p {
            overlay = Overlay.religion_seth
            info_sound = "Wavs/SHR_SETH.wav"

            animations {
                Anim preview { pack = Pack.general; id = 72 }
                Anim base { pack = Pack.general; id = 72 }
            }
        }
    }
}

[building(type=shrine_bast)]
struct ShrineBast : Shrine {
    function config(var p : building_static_params) {
        self.shrine_config(p)
        p {
            overlay = Overlay.religion_bast
            info_sound = "Wavs/SHR_BAST.wav"

            animations {
                Anim preview { pack = Pack.general; id = 71 }
                Anim base { pack = Pack.general; id = 71 }
            }
        }
    }
}
