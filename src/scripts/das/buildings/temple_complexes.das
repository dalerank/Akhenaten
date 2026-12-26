module temple_complexes

require service
require building_config

struct Config {
    spawn_delays : int[5] = fixed_array(3, 7, 10, 15, 20)
}

let settings = Config()

struct TempleComplex : ServiceBuilding {
    function complex_config(var p : building_static_params; art : Pack) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 42)
            animations.main_n = Anim(pack = art, id = 1, offset = 3)
            animations.main_w = Anim(pack = art, id = 3)
            animations.main_e = Anim(pack = art, id = 1)
            animations.main_s = Anim(pack = art, id = 3, offset = 3)
            animations.oracle_n = Anim(pack = art, id = 2)
            animations.oracle_w = Anim(pack = art, id = 2, offset = 3)
            animations.altar_n = Anim(pack = art, id = 3)
            animations.altar_w = Anim(pack = art, id = 3, offset = 3)
            animations.tiles_0 = Anim(pack = art, id = 4)
            animations.tiles_1 = Anim(pack = art, id = 4, offset = 1)
            animations.tiles_2 = Anim(pack = art, id = 4, offset = 2)
            animations.tiles_3 = Anim(pack = art, id = 4, offset = 3)
            animations.statue_1 = Anim(pack = art, id = 5)
            animations.statue_2n = Anim(pack = art, id = 6)
            animations.statue_2e = Anim(pack = art, id = 6, offset = 2)
            animations.statue_2s = Anim(pack = art, id = 6, offset = 4)
            animations.statue_2w = Anim(pack = art, id = 6, offset = 6)
            animations.part_0 = Anim(pack = art, id = 1)
            animations.part_1 = Anim(pack = art, id = 2)
            animations.part_2 = Anim(pack = art, id = 3)
            animations.part_upgraded = Anim(pack = art, id = 7)
            building_size = 3
            planner_update_rule.unique_building = true
            min_houses_coverage = 50
            labor_category = LaborCategory.religion
            desirability.value.set(20)
            desirability.step.set(2)
            desirability.step_size.set(-4)
            desirability.radius.set(6)
            laborers.set(50)
            fire_risk.set(0)
            flags.is_temple_complex = true
            flags.is_religion = true
            flags.keeps_visitor_paths = true
        }
    }

    function proof_complex_config(var p : building_static_params; art : Pack; altar, oracle : BuildingType) {
        self.complex_config(p, art)
        with (p) {
            damage_proof = true
            fire_proof = true
            cost.set(400, 800, 1200, 1500, 2000)
            damage_risk.set(2)
        }
        with (p.temple_complex()) {
            allowed_altar.push(altar)
            allowed_oracle.push(oracle)
        }
    }

    function spawn_figure() {
        self.spawn_service_walker(FigureType.priest, int(RoamerAction.roaming), settings.spawn_delays)
    }
}

[building(type=temple_complex_osiris)]
struct TempleComplexOsiris : TempleComplex {
    function config(var p : building_static_params) {
        self.proof_complex_config(p, Pack.temple_nile, BuildingType.temple_complex_altar_amon, BuildingType.temple_complex_oracle_thoth)
    }
}

[building(type=temple_complex_ra)]
struct TempleComplexRa : TempleComplex {
    function config(var p : building_static_params) {
        self.proof_complex_config(p, Pack.temple_ra, BuildingType.temple_complex_altar_sebek, BuildingType.temple_complex_oracle_min)
    }
}

[building(type=temple_complex_ptah)]
struct TempleComplexPtah : TempleComplex {
    function config(var p : building_static_params) {
        self.proof_complex_config(p, Pack.temple_ptah, BuildingType.temple_complex_altar_maat, BuildingType.temple_complex_oracle_horus)
    }
}

[building(type=temple_complex_seth)]
struct TempleComplexSeth : TempleComplex {
    function config(var p : building_static_params) {
        self.proof_complex_config(p, Pack.temple_seth, BuildingType.temple_complex_altar_anubis, BuildingType.temple_complex_oracle_sekhmet)
    }
}

[building(type=temple_complex_bast)]
struct TempleComplexBast : TempleComplex {
    function config(var p : building_static_params) {
        self.complex_config(p, Pack.temple_bast)
        with (p) {
            animations.main_w = Anim(pack = Pack.temple_bast, id = 1)
            animations.main_e = Anim(pack = Pack.temple_bast, id = 3)
            animations.main_s = Anim(pack = Pack.temple_bast, id = 3)
            cost.set(400, 1600, 2000, 2400, 3000)
            damage_risk.set(2, 8, 10, 12, 15)
        }
        with (p.temple_complex_bast()) {
            allowed_altar.push(BuildingType.temple_complex_altar_isis)
            allowed_oracle.push(BuildingType.temple_complex_oracle_hathor)
            food_consumption_pct = 80
            service_decay_skip_odd_months = 1
            hathor_sentiment_bonus = 10
            isis_health_bonus = 10
        }
    }
}
