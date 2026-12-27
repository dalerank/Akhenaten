module temple_complexes

require service
require building_config

struct Config {
    spawn_delays : int[5] = fixed_array(3, 7, 10, 15, 20)
}

let settings = Config()

struct TempleComplex : ServiceBuilding {
    function complex_config(var p : building_static_params; art : Pack) {
        p {
            building_size = 3
            laborers = 50
            fire_risk = 0
            min_houses_coverage = 50
            labor_category = LaborCategory.religion

            flags { is_temple_complex = true; is_religion = true; keeps_visitor_paths = true }
            desirability { value = 20; step = 2; step_size = -4; radius = 6 }
            planner_update_rule { unique_building = true }

            animations {
                Anim preview { pack = Pack.general; id = 42 }
                Anim main_n { pack = art; id = 1; offset = 3 }
                Anim main_w { pack = art; id = 3 }
                Anim main_e { pack = art; id = 1 }
                Anim main_s { pack = art; id = 3; offset = 3 }
                Anim oracle_n { pack = art; id = 2 }
                Anim oracle_w { pack = art; id = 2; offset = 3 }
                Anim altar_n { pack = art; id = 3 }
                Anim altar_w { pack = art; id = 3; offset = 3 }
                Anim tiles_0 { pack = art; id = 4 }
                Anim tiles_1 { pack = art; id = 4; offset = 1 }
                Anim tiles_2 { pack = art; id = 4; offset = 2 }
                Anim tiles_3 { pack = art; id = 4; offset = 3 }
                Anim statue_1 { pack = art; id = 5 }
                Anim statue_2n { pack = art; id = 6 }
                Anim statue_2e { pack = art; id = 6; offset = 2 }
                Anim statue_2s { pack = art; id = 6; offset = 4 }
                Anim statue_2w { pack = art; id = 6; offset = 6 }
                Anim part_0 { pack = art; id = 1 }
                Anim part_1 { pack = art; id = 2 }
                Anim part_2 { pack = art; id = 3 }
                Anim part_upgraded { pack = art; id = 7 }
            }
        }
    }

    function proof_complex_config(var p : building_static_params; art : Pack; altar, oracle : BuildingType) {
        self.complex_config(p, art)
        p {
            cost = (400, 800, 1200, 1500, 2000)
            damage_risk = 2
            damage_proof = true
            fire_proof = true

            temple_complex {
                allowed_altar = [altar]
                allowed_oracle = [oracle]
            }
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
        p {
            cost = (400, 1600, 2000, 2400, 3000)
            damage_risk = (2, 8, 10, 12, 15)

            animations {
                Anim main_w { pack = Pack.temple_bast; id = 1 }
                Anim main_e { pack = Pack.temple_bast; id = 3 }
                Anim main_s { pack = Pack.temple_bast; id = 3 }
            }

            temple_complex_bast {
                allowed_altar = [BuildingType.temple_complex_altar_isis]
                allowed_oracle = [BuildingType.temple_complex_oracle_hathor]
                food_consumption_pct = 80
                service_decay_skip_odd_months = 1
                hathor_sentiment_bonus = 10
                isis_health_bonus = 10
            }
        }
    }
}
