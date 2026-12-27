module reed_gatherer

require industry
require building_config
require ../figures/gatherer.das

[building(type=reed_gatherer)]
struct ReedGatherer : Industry {
    d : IndustryData?

    function config(var p : building_static_params) {
        p {
            building_size = 2
            cost = (10, 20, 40, 80, 120)
            laborers = 8
            fire_risk = 2
            damage_risk = 3
            info_sound = "Wavs/reedfarm.wav"
            city_sound = "reed_gatherer"
            labor_category = LaborCategory.industry_commerce
            min_houses_coverage = 100
            max_storage_amount = 200
            max_gatherers = 1

            meta { text_id = 116; help_link = "message_building_woodcutter_and_reed_gatherer" }
            flags { is_harvester = true; is_industry = true; work_anim = true }
            desirability { value = -2; step = 1; step_size = 1; radius = 2 }
            output { resource = Resource.reeds }

            animations {
                Anim preview { pack = Pack.general; id = 24 }
                Anim base { pack = Pack.general; id = 24 }
                Anim work { pos = (30, -17); pack = Pack.general; id = 24; offset = 1; max_frames = 19; duration = 4 }
            }

            overlay_anims {
                OverlayAnim reeds {
                    pos = (35, 4)
                    pack = Pack.general
                    id = 206
                    resource = Resource.reeds
                    max_count = 1
                    default_active = true
                }
            }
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
