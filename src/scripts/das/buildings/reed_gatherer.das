module reed_gatherer

require industry
require building_config
require ../figures/gatherer.das

[building(type=reed_gatherer)]
struct ReedGatherer : Industry {
    d : IndustryData?

    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 24)
            animations.base = Anim(pack = Pack.general, id = 24)
            animations.work = Anim(pos = int2(30, -17), pack = Pack.general, id = 24, offset = 1, max_frames = 19, duration = 4)
            overlay_anims.reeds = OverlayAnim(pos = int2(35, 4), pack = Pack.general, id = 206, resource = Resource.reeds, max_count = 1, default_active = true)
            output.resource = Resource.reeds
            flags.is_harvester = true
            flags.is_industry = true
            flags.work_anim = true
            building_size = 2
            meta.text_id = 116
            meta.help_link = "message_building_woodcutter_and_reed_gatherer"
            info_sound = "Wavs/reedfarm.wav"
            city_sound = "reed_gatherer"
            labor_category = LaborCategory.industry_commerce
            min_houses_coverage = 100
            max_storage_amount = 200
            max_gatherers = 1
            cost.set(10, 20, 40, 80, 120)
            desirability.value.set(-2)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(2)
            laborers.set(8)
            fire_risk.set(2)
            damage_risk.set(3)
        }
    }

    function on_create(value : int) {
        b.base_on_create(value)
        d.max_gatherers = uint8(int(b.params().max_gatherers))
    }

    function can_spawn_gatherer() : bool {
        let load = gatherer_settings.reeds_load
        let gatherers = b.figures_count(FigureType.reed_gatherer)
        let stored_loads = b.stored_resource(Resource.reeds) / load
        if (gatherers >= int(d.max_gatherers) || gatherers + stored_loads >= int(b.params().max_storage_amount) / load) {
            return false
        }
        return b.citizen_found_terrain(TERRAIN_MARSHLAND)
    }

    function send_gatherer() {
        var gatherer = b.create_figure(FigureType.reed_gatherer, int(ReedGathererAction.recalculate), BuildingSlot.service)
        random_next()
        if (gatherer != null) {
            gatherer.wait_ticks = int16(random_short() % 30)
        }
    }

    function spawn_figure() {
        b.check_labor_problem()
        if (!b.has_road_access) {
            return
        }
        b.common_spawn_labor_seeker(int(b.params().min_houses_coverage))
        let spawn_delay = b.figure_spawn_timer()
        if (spawn_delay == -1) {
            return
        }
        b.figure_spawn_delay += 1
        if (b.figure_spawn_delay > spawn_delay) {
            b.figure_spawn_delay = 0
            if (self.can_spawn_gatherer()) {
                self.send_gatherer()
                return
            }
        }
        b.spawn_goods_cartpusher()
    }
}
