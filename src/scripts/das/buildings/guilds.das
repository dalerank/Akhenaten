module guilds

require building_base
require building_config
require trade_hints

struct Guild : BuildingBase {
    function guild_config(var p : building_static_params) {
        p {
            building_size = 2
            min_houses_coverage = 50

            meta { help_link = "message_construction_guilds" }
            flags { is_guild = true; is_industry = true; work_anim = true }
            desirability { value = -6; step = 1; step_size = 1; radius = 4 }
        }
    }
}

[building(type=bricklayers_guild)]
struct BricklayersGuild : Guild {
    function config(var p : building_static_params) {
        self.guild_config(p)
        p {
            cost = (20, 40, 80, 120, 200)
            laborers = 10
            fire_risk = 2
            damage_risk = 2
            labor_category = LaborCategory.infrastructure
            info_advisors = [Advisor.labor]
            max_walkers = 1

            meta { text_id = 172 }
            input { resource = Resource.bricks }

            animations {
                Anim preview { pack = Pack.general; id = 57 }
                Anim base { pack = Pack.general; id = 57 }
                Anim work { pos = (75, -14); pack = Pack.general; id = 57; offset = 1; max_frames = 12; duration = 4 }
            }

            bricklayers_guild {
                staff_tiers.add(percent = 100, figures = 4)
                staff_tiers.add(percent = 75, figures = 3)
                staff_tiers.add(percent = 50, figures = 2)
                staff_tiers.add(percent = 25, figures = 1)
            }
        }
    }
}

[building(type=carpenters_guild)]
struct CarpentersGuild : Guild {
    function config(var p : building_static_params) {
        self.guild_config(p)
        p {
            cost = (10, 15, 30, 50, 100)
            laborers = 8
            fire_risk = 4
            damage_risk = 2
            labor_category = LaborCategory.infrastructure
            info_advisors = [Advisor.labor]
            max_walkers = 4

            meta { text_id = 171 }
            flags { takes_input = true }
            input { resource = Resource.timber }

            animations {
                Anim preview { pack = Pack.general; id = 91 }
                Anim base { pack = Pack.general; id = 91 }
                Anim work { pos = (73, -12); pack = Pack.general; id = 91; offset = 1; max_frames = 13; duration = 4 }
            }

            carpenters_guild {
                progress_ready = 400
                progress_cap = 400
                timber_load = 100
            }
        }
    }
}

[building(type=artisans_guild)]
struct ArtisansGuild : Guild {
    function config(var p : building_static_params) {
        self.guild_config(p)
        p {
            cost = (30, 120, 150, 180, 225)
            laborers = (15, 20, 20, 20, 20)
            fire_risk = (2, 8, 10, 12, 15)
            damage_risk = (2, 8, 10, 12, 15)
            labor_category = LaborCategory.industry_commerce
            info_sound = "Wavs/artisans_r.wav"
            city_sound = "artisans_guild"
            max_walkers = 4

            meta { text_id = 312 }
            flags { takes_input = true }
            input { resource = Resource.paint; resource_second = Resource.clay }

            animations {
                Anim preview { pack = Pack.expansion; id = 31 }
                Anim base { pack = Pack.expansion; id = 31 }
                Anim work { pos = (75, -14); pack = Pack.expansion; id = 31; offset = 1; max_frames = 12; duration = 4 }
            }

            overlay_anims {
                OverlayAnim clay {
                    pos = (1, 7)
                    pack = Pack.general
                    id = 207
                    resource = Resource.clay
                    max_count = 4
                    default_active = true
                }
                OverlayAnim paint {
                    pos = (46, 12)
                    pack = Pack.expansion
                    id = 34
                    resource = Resource.paint
                    max_count = 4
                    default_active = true
                }
            }

            artisans_guild {
                material_load = 100
            }
        }
    }

    function has_material(resource : Resource) : bool {
        return count_active_industry(resource) > 0 || city_stored(resource) > 0
    }

    function hint_clay() {
        if (can_produce_resource(Resource.clay)) {
            show_construction_warning("#build_clay_pit")
        } else {
            hint_import(Resource.clay, "#import_clay_trade_route", "#import_clay_overseer")
        }
    }

    function hint_paint() {
        let no_paint_maker = count_total_industry(Resource.paint) == 0
        if (no_paint_maker && (can_produce_resource(Resource.henna) || could_import_resource(Resource.henna))) {
            if (could_import_resource(Resource.paint)) {
                hint_import(Resource.paint, "#build_paint_maker_or_import", "#paint_import_overseer")
            } else {
                show_construction_warning("#build_paint_maker")
            }
        } elif (!no_paint_maker && could_import_resource(Resource.henna)) {
            hint_import(Resource.henna, "#import_henna_trade_route", "#import_henna_overseer")
        } elif (could_import_resource(Resource.paint)) {
            hint_import(Resource.paint, "#setup_trade_route_to_import", "#overseer_of_commerce_to_import")
        }
    }

    function on_place_checks() {
        if (editor_is_active()) {
            return
        }
        let has_clay = self.has_material(Resource.clay)
        let has_paint = self.has_material(Resource.paint)
        if (has_clay && has_paint) {
            return
        }
        show_construction_warning("#building_needs_clay_and_paint")
        if (!has_clay) {
            self.hint_clay()
        }
        if (!has_paint) {
            self.hint_paint()
        }
    }
}
