module temple_complex_upgrades

require building_base
require building_config

struct ComplexUpgrade : BuildingBase {
    function upgrade_config(var p : building_static_params) {
        with (p) {
            building_size = 3
            labor_category = LaborCategory.religion
            damage_proof = true
            fire_proof = true
            cost.set(180, 250, 300, 500, 800)
        }
    }

    function altar_config(var p : building_static_params; art : Pack) {
        self.upgrade_config(p)
        with (p) {
            animations.preview = Anim(pack = art, id = 7)
            animations.base_n = Anim(pack = art, id = 2, offset = 3)
            animations.base_w = Anim(pack = art, id = 2)
            animations.base_e = Anim(pack = art, id = 2)
            animations.base_s = Anim(pack = art, id = 2, offset = 3)
            needs.altar = true
        }
    }

    function oracle_config(var p : building_static_params; art : Pack) {
        self.upgrade_config(p)
        with (p) {
            animations.preview = Anim(pack = art, id = 7, offset = 2)
            animations.base_n = Anim(pack = art, id = 3, offset = 3)
            animations.base_w = Anim(pack = art, id = 1)
            animations.base_e = Anim(pack = art, id = 3)
            animations.base_s = Anim(pack = art, id = 1, offset = 3)
            needs.oracle = true
        }
    }

    function fancy_altar_config(var p : building_static_params; art : Pack) {
        self.altar_config(p, art)
        with (p) {
            animations.fancy_n = Anim(pack = art, id = 7, offset = 1)
            animations.fancy_w = Anim(pack = art, id = 7)
            animations.fancy_e = Anim(pack = art, id = 7)
            animations.fancy_s = Anim(pack = art, id = 7, offset = 1)
        }
    }

    function fancy_oracle_config(var p : building_static_params; art : Pack) {
        self.oracle_config(p, art)
        with (p) {
            animations.fancy_n = Anim(pack = art, id = 7, offset = 3)
            animations.fancy_w = Anim(pack = art, id = 7, offset = 2)
            animations.fancy_e = Anim(pack = art, id = 7, offset = 2)
            animations.fancy_s = Anim(pack = art, id = 7, offset = 3)
        }
    }
}

[building(type=temple_complex_altar_amon)]
struct AltarAmon : ComplexUpgrade {
    function config(var p : building_static_params) {
        self.altar_config(p, Pack.temple_nile)
        with (p) {
            animations.fancy_n = Anim(pack = Pack.temple_nile, id = 7)
            animations.fancy_w = Anim(pack = Pack.temple_nile, id = 7, offset = 1)
            build_menu_text = "#building_temple_complex_altar_amon"
        }
    }
}

[building(type=temple_complex_oracle_thoth)]
struct OracleThoth : ComplexUpgrade {
    function config(var p : building_static_params) {
        self.oracle_config(p, Pack.temple_nile)
        with (p) {
            animations.fancy_n = Anim(pack = Pack.temple_nile, id = 7, offset = 2)
            animations.fancy_w = Anim(pack = Pack.temple_nile, id = 7, offset = 3)
            build_menu_text = "#building_temple_complex_oracle_thoth"
        }
    }
}

[building(type=temple_complex_altar_sebek)]
struct AltarSebek : ComplexUpgrade {
    function config(var p : building_static_params) {
        self.fancy_altar_config(p, Pack.temple_ra)
        p.build_menu_text = "#building_temple_complex_altar_sebek"
    }
}

[building(type=temple_complex_oracle_min)]
struct OracleMin : ComplexUpgrade {
    function config(var p : building_static_params) {
        self.fancy_oracle_config(p, Pack.temple_ra)
        p.build_menu_text = "#building_temple_complex_oracle_min"
    }
}

[building(type=temple_complex_altar_maat)]
struct AltarMaat : ComplexUpgrade {
    function config(var p : building_static_params) {
        self.fancy_altar_config(p, Pack.temple_ra)
        p.build_menu_text = "#building_temple_complex_altar_maat"
    }
}

[building(type=temple_complex_oracle_horus)]
struct OracleHorus : ComplexUpgrade {
    function config(var p : building_static_params) {
        self.fancy_oracle_config(p, Pack.temple_ptah)
        p.build_menu_text = "#building_temple_complex_oracle_horus"
    }
}

[building(type=temple_complex_altar_anubis)]
struct AltarAnubis : ComplexUpgrade {
    function config(var p : building_static_params) {
        self.fancy_altar_config(p, Pack.temple_seth)
        p.build_menu_text = "#building_temple_complex_altar_anubis"
    }
}

[building(type=temple_complex_oracle_sekhmet)]
struct OracleSekhmet : ComplexUpgrade {
    function config(var p : building_static_params) {
        self.fancy_oracle_config(p, Pack.temple_seth)
        p.build_menu_text = "#building_temple_complex_oracle_sekhmet"
    }
}

[building(type=temple_complex_altar_isis)]
struct AltarIsis : ComplexUpgrade {
    function config(var p : building_static_params) {
        self.fancy_altar_config(p, Pack.temple_bast)
        p.build_menu_text = "#building_temple_complex_altar_isis"
    }
}

[building(type=temple_complex_oracle_hathor)]
struct OracleHathor : ComplexUpgrade {
    function config(var p : building_static_params) {
        self.fancy_oracle_config(p, Pack.temple_bast)
        p.build_menu_text = "#building_temple_complex_oracle_hathor"
    }
}
