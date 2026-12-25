module guilds

require building_base
require building_config

struct Guild : BuildingBase {
    function guild_config(var p : building_static_params) {
        with (p) {
            min_houses_coverage = 50
            building_size = 2
            meta.help_link = "message_construction_guilds"
            desirability.value.set(-6)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(4)
            flags.is_guild = true
            flags.is_industry = true
            flags.work_anim = true
        }
    }
}

[building(type=bricklayers_guild)]
struct BricklayersGuild : Guild {
    function config(var p : building_static_params) {
        self.guild_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 57)
            animations.base = Anim(pack = Pack.general, id = 57)
            animations.work = Anim(pos = int2(75, -14), pack = Pack.general, id = 57, offset = 1, max_frames = 12, duration = 4)
            labor_category = LaborCategory.infrastructure
            input.resource = Resource.bricks
            meta.text_id = 172
            info_advisors.set(int(Advisor.labor))
            cost.set(20, 40, 80, 120, 200)
            laborers.set(10)
            fire_risk.set(2)
            damage_risk.set(2)
            max_walkers = uint8(1)
        }
        p.bricklayer_staff_tier(100, 4)
        p.bricklayer_staff_tier(75, 3)
        p.bricklayer_staff_tier(50, 2)
        p.bricklayer_staff_tier(25, 1)
    }
}

[building(type=carpenters_guild)]
struct CarpentersGuild : Guild {
    function config(var p : building_static_params) {
        self.guild_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 91)
            animations.base = Anim(pack = Pack.general, id = 91)
            animations.work = Anim(pos = int2(73, -12), pack = Pack.general, id = 91, offset = 1, max_frames = 13, duration = 4)
            labor_category = LaborCategory.infrastructure
            input.resource = Resource.timber
            meta.text_id = 171
            info_advisors.set(int(Advisor.labor))
            cost.set(10, 15, 30, 50, 100)
            laborers.set(8)
            fire_risk.set(4)
            damage_risk.set(2)
            max_walkers = uint8(4)
            flags.takes_input = true
        }
        with (p.carpenters_guild()) {
            progress_ready = uint16(400)
            progress_cap = uint16(400)
            timber_load = uint16(100)
        }
    }
}

[building(type=artisans_guild)]
struct ArtisansGuild : Guild {
    function config(var p : building_static_params) {
        self.guild_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.expansion, id = 31)
            animations.base = Anim(pack = Pack.expansion, id = 31)
            animations.work = Anim(pos = int2(75, -14), pack = Pack.expansion, id = 31, offset = 1, max_frames = 12, duration = 4)
            overlay_anims.clay = OverlayAnim(pos = int2(1, 7), pack = Pack.general, id = 207, resource = Resource.clay, max_count = 4, default_active = true)
            overlay_anims.paint = OverlayAnim(pos = int2(46, 12), pack = Pack.expansion, id = 34, resource = Resource.paint, max_count = 4, default_active = true)
            labor_category = LaborCategory.industry_commerce
            input.resource = Resource.paint
            input.resource_second = Resource.clay
            meta.text_id = 312
            info_sound = "Wavs/artisans_r.wav"
            city_sound = "artisans_guild"
            cost.set(30, 120, 150, 180, 225)
            laborers.set(15, 20, 20, 20, 20)
            fire_risk.set(2, 8, 10, 12, 15)
            damage_risk.set(2, 8, 10, 12, 15)
            max_walkers = uint8(4)
            flags.takes_input = true
        }
        p.artisans_guild().material_load = uint16(100)
    }

    function has_material(resource : Resource) : bool {
        return count_active_industry(resource) > 0 || city_stored(resource) > 0
    }

    function hint_import(resource : Resource; no_route, not_imported : string) {
        let status = trade_status(resource)
        if (!can_import_resource(resource)) {
            show_construction_warning(no_route)
        } elif (status != TradeStatus.import && status != TradeStatus.import_as_needed) {
            show_construction_warning(not_imported)
        }
    }

    function hint_clay() {
        if (can_produce_resource(Resource.clay)) {
            show_construction_warning("#build_clay_pit")
        } else {
            self.hint_import(Resource.clay, "#import_clay_trade_route", "#import_clay_overseer")
        }
    }

    function hint_paint() {
        let no_paint_maker = count_total_industry(Resource.paint) == 0
        if (no_paint_maker && (can_produce_resource(Resource.henna) || could_import_resource(Resource.henna))) {
            if (could_import_resource(Resource.paint)) {
                self.hint_import(Resource.paint, "#build_paint_maker_or_import", "#paint_import_overseer")
            } else {
                show_construction_warning("#build_paint_maker")
            }
        } elif (!no_paint_maker && could_import_resource(Resource.henna)) {
            self.hint_import(Resource.henna, "#import_henna_trade_route", "#import_henna_overseer")
        } elif (could_import_resource(Resource.paint)) {
            self.hint_import(Resource.paint, "#setup_trade_route_to_import", "#overseer_of_commerce_to_import")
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
