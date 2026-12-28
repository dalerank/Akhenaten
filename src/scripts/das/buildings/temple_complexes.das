module temple_complexes

require service
require building_config
require building_data
require temple_complex_site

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
            planner_update_rule { unique_building = true; start_orientation = 1 }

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
                Anim statue_1 { pack = art; id = 5 }
                Anim statue_2n { pack = art; id = 6 }
                Anim part_0 { pack = art; id = 1 }
                Anim part_1 { pack = art; id = 2 }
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

    function on_create(orientation : int) {
        b.data(type<ComplexData>).style = uint8(site_style(orientation))
        b.track_building(false)
    }

    function draw_ground(orientation : int) {
        let origin = b.tile + temple_site_offset(orientation)
        let view = view_turn()
        each_mark(orientation, $(place : int2; mark : int) {
            if (mark != '.' && !is_temple_mark(mark)) {
                set_image(origin + place, b.params().ground_image(mark, view))
            }
        })
    }

    function own_site(orientation : int) {
        let origin = b.tile + temple_site_offset(orientation)
        let size = site_size(orientation)
        for (y in range(size.y)) {
            for (x in range(size.x)) {
                let place = origin + int2(x, y)
                b.place_part(place, 1, place.image())
            }
        }
    }

    function add_part(var previous : Building; upgrade : BuildingType; orientation, steps : int) : Building? {
        let place = b.tile + PART_STEPS[orientation] * steps
        var part = previous.add_building_part(upgrade, place, orientation, PART_SIZE)
        part.place_tiles(place.image())
        return part
    }

    function on_place(orientation, style : int) {
        b.base_on_place(orientation, style)
        self.draw_ground(orientation)
        self.own_site(orientation)
        var altar = self.add_part(*b, b.temple_upgrade_at(false, 0), orientation, 1)
        self.add_part(*altar, b.temple_upgrade_at(true, 0), orientation, 2)
        self.update_map_orientation(orientation)
    }

    function on_post_load() {
        b.base_on_post_load()
        b.track_building(b.num_workers > 0)
        self.update_map_orientation(0)
    }

    function on_destroy() {
        if (!b.is_main) {
            return
        }
        let orientation = site_orientation(*b)
        let origin = b.tile + temple_site_offset(orientation)
        let size = site_size(orientation)
        var cleared = false
        for (y in range(size.y)) {
            for (x in range(size.x)) {
                let place = origin + int2(x, y)
                let inside = place - b.tile
                let main_part = inside.x >= 0 && inside.y >= 0 && inside.x < b.size && inside.y < b.size
                if (!main_part && place.building_id() == int(b.id)) {
                    clear_building_tile(place)
                    cleared = true
                }
            }
        }
        if (cleared) {
            update_empty_land(origin + int2(-2, -2), origin + size + int2(1, 1))
        }
    }

    function update_count() {
        b.track_building(b.num_workers > 0)
    }

    function update_map_orientation(_orientation : int) {
        if (!b.is_main) {
            return
        }
        let orientation = site_orientation(*b)
        self.draw_ground(orientation)
        var altar = find_part(*b, SiteUpgrade.altar)
        if (altar != null) {
            altar.update_map_orientation(orientation)
        }
        var oracle = find_part(*b, SiteUpgrade.oracle)
        if (oracle != null) {
            oracle.update_map_orientation(orientation)
        }
        let turn = facing()
        let fancy = oracle != null && turn >= 2 && has_upgrade(*b, SiteUpgrade.oracle)
        b.place_part(b.tile, int(b.params().building_size), fancy
            ? oracle.params().first_image("fancy_{DIRECTIONS[turn]}") : b.params().first_image("main_{DIRECTIONS[turn]}"))
    }

    function spawn_figure() {
        if (b.is_main) {
            self.spawn_service_walker(FigureType.priest, int(RoamerAction.roaming), settings.spawn_delays)
        }
    }

    function update_relative_orientation(var p : PlannerPreview) {
        p.relative_orientation = p.relative_orientation + 1
    }

    function update_building_variant(var p : PlannerPreview) {
        p.building_variant = site_style(p.absolute_orientation)
    }

    function setup_preview_graphics(var p : PlannerPreview) {
        let orientation = p.relative_orientation
        let size = site_size(orientation)
        let offset = temple_site_offset(orientation)
        let params & = unsafe(building_params(p.building_type))
        p.init_tiles(size.x, size.y)
        each_mark(orientation, $(place : int2; mark : int) {
            if (mark != '.') {
                p.set_tile_image(place, is_temple_mark(mark) ? params.temple_image(mark, orientation) : params.ground_image(mark, 0))
            }
        })
        p.pivot = int2(-offset.x, -offset.y)
    }
}

[building(type=temple_complex_osiris)]
struct TempleComplexOsiris : TempleComplex {
    function config(var p : building_static_params) {
        p.overlay = Overlay.religion_osiris
        self.proof_complex_config(p, Pack.temple_nile, BuildingType.temple_complex_altar_amon, BuildingType.temple_complex_oracle_thoth)
    }
}

[building(type=temple_complex_ra)]
struct TempleComplexRa : TempleComplex {
    function config(var p : building_static_params) {
        p.overlay = Overlay.religion_ra
        self.proof_complex_config(p, Pack.temple_ra, BuildingType.temple_complex_altar_sebek, BuildingType.temple_complex_oracle_min)
    }
}

[building(type=temple_complex_ptah)]
struct TempleComplexPtah : TempleComplex {
    function config(var p : building_static_params) {
        p.overlay = Overlay.religion_ptah
        self.proof_complex_config(p, Pack.temple_ptah, BuildingType.temple_complex_altar_maat, BuildingType.temple_complex_oracle_horus)
    }
}

[building(type=temple_complex_seth)]
struct TempleComplexSeth : TempleComplex {
    function config(var p : building_static_params) {
        p.overlay = Overlay.religion_seth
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
            overlay = Overlay.religion_bast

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
