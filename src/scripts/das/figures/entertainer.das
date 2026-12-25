module entertainer

require service_walker public

struct EntertainerConfig {
    road_radius : int = 2
    venue_walk_ticks : int = 3200
    ferry_ticks : int = 100
    effect_ticks : int = 120
    show_days : int = 32
}

let entertainer_settings = EntertainerConfig()

function is_action(f : Figure; action : EntertainerAction) : bool {
    return int(f.action_state) == int(action)
}

function advance_action(var f : Figure; action : EntertainerAction) {
    f.advance_action(int(action))
}

struct Entertainer : ServiceWalker {
    function venues() : BuildingType[3] {
        return fixed_array(BuildingType.none, BuildingType.none, BuildingType.none)
    }

    function add_show(var show : EntertainmentData) {
    }

    function perform() {
        var venue = f.target_building.entertainment()
        if (venue != null) {
            self.add_show(*venue)
        }
    }

    function show_stage() : Building? {
        let at_home = f.is_action(EntertainerAction.roaming) || f.is_action(EntertainerAction.returning)
        return at_home ? f.home : f.target_building
    }

    function go_to_venue(venue_id : int) : bool {
        let venue = building_at(venue_id)
        if (venue == null) {
            return false
        }
        let road = venue.closest_road(entertainer_settings.road_radius)
        if (!road.valid) {
            return false
        }
        f.set_destination_building(venue_id)
        f.advance_action(EntertainerAction.going_to_venue)
        f.set_destination(road)
        f.roam_length = int16(0)
        return true
    }

    function leave_school() {
        f.set_animation_frame(0)
        f.wait_ticks_missile = uint8(0)
        f.wait_ticks = int16(int(f.wait_ticks) - 1)
        if (int(f.wait_ticks) > 0) {
            return
        }
        let road = f.home.closest_road(entertainer_settings.road_radius)
        if (!road.valid) {
            f.poof()
            return
        }
        f.action_state = int16(int(EntertainerAction.exiting_school))
        f.set_cross_country_destination(road)
        f.roam_length = int16(0)
    }

    function exit_school() {
        f.use_cross_country = true
        if (!f.move_cross_country(1)) {
            return
        }
        let types = self.venues()
        if (!self.go_to_venue(f.venue_for(types[0], types[1], types[2]))) {
            f.advance_action(EntertainerAction.going_to_random_road)
        }
    }

    function find_closest_venue() {
        let types = self.venues()
        if (!self.go_to_venue(f.closest_venue(types[0], types[1], types[2]))) {
            f.advance_action(EntertainerAction.returning_empty)
        }
    }

    function walk_to_destination() : bool {
        f.roam_length = int16(int(f.roam_length) + 1)
        if (int(f.roam_length) >= entertainer_settings.venue_walk_ticks) {
            f.poof()
        }
        return f.walk_to_destination()
    }

    function walk_to_venue() {
        if (!self.walk_to_destination()) {
            return
        }
        let venue = f.target_building
        if (venue.num_workers > venue.max_workers / 2) {
            self.perform()
        } else {
            f.advance_action(EntertainerAction.returning_empty)
        }
    }

    function ride_ferry() {
        f.set_flag(FIGURE_FLAG_INVISIBLE, true)
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        if (int(f.wait_ticks) <= entertainer_settings.ferry_ticks) {
            return
        }
        f.wait_ticks = int16(0)
        if (!f.is_queued_for_ferry) {
            f.set_flag(FIGURE_FLAG_INVISIBLE, false)
            f.advance_action(EntertainerAction.at_school_created)
        }
    }

    function animation() {
    }

    function action() {
        let effect_tick = int(f.wait_ticks_missile) + 1
        f.wait_ticks_missile = uint8(effect_tick >= entertainer_settings.effect_ticks ? 0 : effect_tick)

        if (f.is_action(EntertainerAction.at_school_created)) {
            self.leave_school()
        } elif (f.is_action(EntertainerAction.exiting_school)) {
            self.exit_school()
        } elif (f.is_action(EntertainerAction.going_to_random_road)) {
            self.find_closest_venue()
        } elif (f.is_action(EntertainerAction.going_to_venue)) {
            self.walk_to_venue()
        } elif (f.is_action(EntertainerAction.roaming)) {
            f.roam(TerrainUsage.roads, int(EntertainerAction.returning_empty))
        } elif (f.is_action(EntertainerAction.going_to_square)) {
            if (self.walk_to_destination()) {
                f.advance_action(EntertainerAction.returning_empty)
            }
        } elif (f.is_action(EntertainerAction.on_ferry)) {
            self.ride_ferry()
        } elif (f.is_action(EntertainerAction.wait_for_ferry)) {
            f.set_animation_frame(0)
        } elif (f.is_action(EntertainerAction.returning_empty)) {
            if (f.return_home(TerrainUsage.roads, -1)) {
                f.hand_path_to_home()
            }
        }
    }
}
