module tomb_artisan_walker

require service_walker
require figure_config
require figure_data

struct ArtisanSettings {
    task_search_base : int = 30
    task_search_rand : int = 30
    guild_road_radius : int = 2
    work_ticks : int = 100
    material_load : int = 100
}

let settings = ArtisanSettings()
let MATERIALS = fixed_array(Resource.clay, Resource.paint)
let NO_PHASE = 0xff

struct TombArtisanData {
    site : uint16
    delivered : uint8
    delivered_phase : uint8
    ghost : uint8
}

function advance_action(var f : Figure; action : TombArtisanAction) {
    f.advance_action(int(action))
}

function doing(f : Figure; action : TombArtisanAction) : bool {
    return int(f.action_state) == int(action)
}

function set_visible(var f : Figure; visible : bool) {
    f.set_flag(FIGURE_FLAG_INVISIBLE, !visible)
}

[script_call]
function send_tomb_artisan(id : int) {
    var f = figure_at(id)
    var artisan = TombArtisanWalker(f = f, d = (*f).data(type<TombArtisanData>))
    artisan.leave_guild()
}

[figure(type=tomb_artisan)]
struct TombArtisanWalker : ServiceWalker {
    d : TombArtisanData?

    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.prefer_roads
            max_roam_length = 512

            animations {
                Anim walk { pack = Pack.expansion_spr; id = 35; max_frames = 12 }
                Anim death { pack = Pack.expansion_spr; id = 36; max_frames = 8; loop = false }
                Anim work { pack = Pack.expansion_spr; id = 38; max_frames = 6; duration = 2 }
                Anim big_image { pack = Pack.expansion; id = 1; offset = 1 }
            }

            sounds {
                Sound tomb_artisan_going_to_work { file = "artisan_e01.wav"; text = "#tomb_artisan_going_to_work" }
                Sound tomb_artisan_decorating { file = "artisan_e02.wav"; text = "#tomb_artisan_decorating" }
            }
        }
    }

    function phrase_key() : string {
        return f.doing(TombArtisanAction.going) ? "tomb_artisan_going_to_work" : "tomb_artisan_decorating"
    }

    function workplace() : Building? {
        var assigned = building_at(int(d.site))
        return assigned != null ? assigned : building_at(int(f.destination_building_id))
    }

    function take_site(var site : Building; material : Resource) : bool {
        f.set_destination_building(int(site.id))
        d.site = uint16(site.id)
        d.delivered = uint8(0)
        d.delivered_phase = uint8(NO_PHASE)
        f.set_resource(int(material))
        f.set_destination(site.monument_access_point)
        f.terrain_usage = uint8(TerrainUsage.prefer_roads)
        f.roam_length = int16(0)
        f.wait_ticks = int16(0)
        f.route_remove()
        if (!site.is_royal_tomb) {
            site.add_workers(*f)
        } elif (!site.assign_tomb_worker(*f)) {
            return false
        }
        f.advance_action(TombArtisanAction.going)
        return true
    }

    function find_site(material : Resource) : bool {
        var site = find_artisan_site(material)
        return site != null && self.take_site(*site, material)
    }

    function leave_guild() {
        for (material in MATERIALS) {
            if (f.home.stored_resource(material) >= settings.material_load && self.find_site(material)) {
                f.home.consume_resource(material, settings.material_load)
                return
            }
        }
        d.ghost = uint8(1)
        f.set_visible(false)
        f.advance_action(ACTION_CORPSE)
    }

    function look_for_work() {
        for (material in MATERIALS) {
            if (self.find_site(material)) {
                return
            }
        }
    }

    function roam() {
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        random_next()
        if (int(f.wait_ticks) > settings.task_search_base + random_short() % settings.task_search_rand) {
            self.look_for_work()
            f.wait_ticks = int16(0)
        }
        if (!f.doing(TombArtisanAction.roam)) {
            return
        }
        f.terrain_usage = uint8(TerrainUsage.roads)
        f.roam_length = int16(int(f.roam_length) + 1)
        if (int(f.roam_length) >= int(f.max_roam_length)) {
            self.leave_for_guild()
        }
        f.roam_ticks(1)
    }

    function leave_for_guild() {
        let road = f.home.closest_road(settings.guild_road_radius)
        if (!road.valid) {
            f.advance_action(ACTION_CORPSE)
            return
        }
        f.set_destination(road)
        f.roam_length = int16(0)
        f.route_remove()
        f.advance_action(TombArtisanAction.return_home)
    }

    function go_to_site() {
        f.set_visible(true)
        let site = self.workplace()
        let terrain = site != null ? site.params().guild_worker_terrain : TerrainUsage.prefer_roads
        if (f.do_goto(f.destination, int(terrain), -1, int(TombArtisanAction.roam))) {
            f.advance_action(site != null && site.monument_data() != null ? TombArtisanAction.work : TombArtisanAction.return_home)
        }
        if (!f.doing(TombArtisanAction.going)) {
            f.wait_ticks = int16(0)
        }
    }

    function work() {
        f.set_visible(true)
        var site = self.workplace()
        if (site == null) {
            f.advance_action(TombArtisanAction.roam)
            f.wait_ticks = int16(0)
        } elif (site.is_royal_tomb) {
            self.decorate_tomb(*site)
        } elif (site.monument_data() != null) {
            self.work_on_monument(*site)
        } else {
            f.set_destination(f.home.road_access)
            f.advance_action(TombArtisanAction.return_home)
        }
    }

    function decorate_tomb(var tomb : Building) {
        f.set_visible(false)
        if (tomb.work_on_tomb(*f)) {
            self.leave_site(tomb)
        }
    }

    function work_on_monument(var site : Building) {
        let phase = int(uint8(int(site.monument_data().phase)))
        if (int(d.delivered) != 0 && int(d.delivered_phase) != phase) {
            self.leave_site(site)
            return
        }
        if (int(d.delivered) == 0) {
            if (f.resource != Resource.none) {
                site.deliver_resource(f.resource, settings.material_load)
            }
            d.delivered = uint8(1)
            d.delivered_phase = uint8(phase)
        }
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        if (int(f.wait_ticks) > settings.work_ticks) {
            f.advance_action(TombArtisanAction.return_home)
        }
    }

    function leave_site(var site : Building) {
        site.remove_worker(*f)
        f.advance_action(TombArtisanAction.return_home)
    }

    function return_home() {
        f.set_visible(true)
        let arrived = f.do_goto(f.destination, int(TerrainUsage.any), int(TombArtisanAction.return_home), int(TombArtisanAction.return_home))
        if (arrived || int(f.direction) == DIR_CAN_NOT_REACH || int(f.direction) == DIR_REROUTE) {
            f.poof()
        }
    }

    function action() {
        if (!f.home.valid || f.home.building_type != BuildingType.artisans_guild) {
            f.poof()
        } elif (f.doing(TombArtisanAction.roam)) {
            self.roam()
        } elif (f.doing(TombArtisanAction.going)) {
            self.go_to_site()
        } elif (f.doing(TombArtisanAction.work)) {
            self.work()
        } elif (f.doing(TombArtisanAction.return_home)) {
            self.return_home()
        }
    }

    function animation() {
        f.set_default_animation()
        if (f.doing(TombArtisanAction.work)) {
            f.set_animation("work")
        } elif (f.doing(TombArtisanAction.going) || f.doing(TombArtisanAction.roam) || f.doing(TombArtisanAction.return_home)) {
            f.set_animation("walk")
        }
    }

    function post_load() {
        f.default_post_load()
        if (int(d.ghost) != 0) {
            f.set_visible(false)
        }
    }

    function destroy() {
        var site = self.workplace()
        if (site != null) {
            site.remove_worker(*f)
            site.forget_figure(*f)
        }
    }
}
