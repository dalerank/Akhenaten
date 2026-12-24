module wood_cutter

require building_base
require building_config

[building(type=wood_cutters)]
struct WoodCutter : BuildingBase {
    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 65)
            animations.base = Anim(pack = Pack.general, id = 65)
            animations.work = Anim(pos = int2(30, -17), pack = Pack.general, id = 65, offset = 1, max_frames = 12, duration = 4)
            overlay_anims.wood = OverlayAnim(pos = int2(65, 3), pack = Pack.general, id = 202, resource = Resource.timber, default_active = true)
            output.resource = Resource.timber
            flags.is_harvester = true
            flags.is_industry = true
            flags.work_anim = true
            building_size = 2
            meta.text_id = 120
            meta.help_link = "message_building_woodcutter_and_reed_gatherer"
            info_sound = "Wavs/lumber.wav"
            labor_category = LaborCategory.industry_commerce
            min_houses_coverage = 100
            max_storage_amount = 200
            max_gatherers = 1
            cost.set(10, 20, 40, 80, 140)
            desirability.value.set(-4)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(3)
            laborers.set(8)
            fire_risk.set(4)
            damage_risk.set(3)
        }
    }

    function staffed_lumberjacks() : int {
        if (b.worker_percentage >= 100) {
            return 3
        }
        if (b.worker_percentage >= 50) {
            return 2
        }
        return b.worker_percentage >= 1 ? 1 : 0
    }

    function max_lumberjacks() : int {
        var count = self.staffed_lumberjacks()
        if (game_feature("gameplay_change_wood_cutter_single_gatherer")) {
            count = min(count, int(b.params().max_gatherers))
        }
        let load = lumberjack_load() < 1 ? 25 : lumberjack_load()
        return max(min(count, (500 - b.stored_resource(Resource.timber)) / load), 0)
    }

    function can_spawn_lumberjack() : bool {
        let single = game_feature("gameplay_change_wood_cutter_single_gatherer")
        let trees_found = single ? b.citizen_found_terrain(TERRAIN_TREE) : map_trees_reachable()
        return trees_found && b.figures_count(FigureType.lumberjack) < self.max_lumberjacks()
    }

    function spawn_lumberjacks() {
        while (self.can_spawn_lumberjack()) {
            var jack = b.create_figure(FigureType.lumberjack, int(LumberjackAction.recalculate), BuildingSlot.service)
            if (jack == null) {
                return
            }
            jack.wait_ticks = int16(int(jack.id) % 30)
        }
    }

    function spawn_figure() {
        b.check_labor_problem()
        if (b.enemies_nearby()) {
            return
        }
        if (b.has_road_access) {
            b.common_spawn_labor_seeker(int(b.params().min_houses_coverage))
            let spawn_delay = b.figure_spawn_timer()
            if (spawn_delay == -1) {
                return
            }
            b.figure_spawn_delay += 1
            if (b.figure_spawn_delay > spawn_delay) {
                b.figure_spawn_delay = 0
                self.spawn_lumberjacks()
            }
        }
        b.spawn_goods_cartpusher()
    }

    function update_animation() {
        b.base_update_animation()
        if (b.play_animation && b.stored_resource(Resource.timber) >= int(b.params().max_storage_amount)) {
            b.play_animation = false
        }
    }
}
