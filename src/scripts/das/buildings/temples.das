module temples

require temple

[building(type=temple_osiris)]
struct TempleOsiris : Temple {
    function config(var p : building_static_params) {
        self.temple_config(p)
        p {
            overlay = Overlay.religion_osiris
            city_sound = "temple_osiris"
            info_sound = "Wavs/tem_osiris_l.wav"

            meta { text_id = 92 }

            animations {
                Anim preview { pack = Pack.general; id = 25 }
                Anim base { pack = Pack.general; id = 25 }
                Anim work { pos = (77, -106); pack = Pack.general; id = 25; offset = 1; max_frames = 12 }
            }
        }
    }
}

[building(type=temple_ra)]
struct TempleRa : Temple {
    function config(var p : building_static_params) {
        self.temple_config(p)
        p {
            overlay = Overlay.religion_ra
            city_sound = "temple_ra"
            info_sound = "Wavs/tem_RA_L.wav"

            meta { text_id = 93 }

            animations {
                Anim preview { pack = Pack.general; id = 19 }
                Anim base { pack = Pack.general; id = 19 }
                Anim work { pos = (75, -116); pack = Pack.general; id = 19; offset = 1; max_frames = 12 }
            }
        }
    }
}

[building(type=temple_ptah)]
struct TemplePtah : Temple {
    function config(var p : building_static_params) {
        self.temple_config(p)
        p {
            overlay = Overlay.religion_ptah
            city_sound = "temple_ptah"
            info_sound = "Wavs/tem_ptah_l.wav"

            meta { text_id = 94 }

            animations {
                Anim preview { pack = Pack.general; id = 20 }
                Anim base { pack = Pack.general; id = 20 }
                Anim work { pos = (94, -85); pack = Pack.general; id = 20; offset = 1; max_frames = 12 }
            }
        }
    }
}

[building(type=temple_seth)]
struct TempleSeth : Temple {
    function config(var p : building_static_params) {
        self.temple_config(p)
        p {
            overlay = Overlay.religion_seth
            city_sound = "temple_seth"
            info_sound = "Wavs/tem_seth_l.wav"

            meta { text_id = 95 }

            animations {
                Anim preview { pack = Pack.general; id = 21 }
                Anim base { pack = Pack.general; id = 21 }
                Anim work { pos = (78, -108); pack = Pack.general; id = 21; offset = 1; max_frames = 12 }
            }
        }
    }
}

[building(type=temple_bast)]
struct TempleBast : Temple {
    function config(var p : building_static_params) {
        self.temple_config(p)
        p {
            overlay = Overlay.religion_bast
            city_sound = "temple_bast"
            info_sound = "Wavs/tem_bast_l.wav"

            meta { text_id = 96 }

            animations {
                Anim preview { pack = Pack.general; id = 76 }
                Anim base { pack = Pack.general; id = 76 }
                Anim work { pos = (85, -100); pack = Pack.general; id = 76; offset = 1; max_frames = 12 }
            }
        }
    }
}
