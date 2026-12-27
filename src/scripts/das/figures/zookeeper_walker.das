module zookeeper_walker

require building_walker
require entertainer
require figure_config

struct Config {
    max_venues : int = 128
}

let settings = Config()

[figure(type=zookeeper)]
struct ZookeeperWalker : BuildingWalker {
    function config(var p : figure_static_params) {
        p {
            overlay = Overlay.zoo
            category = FigureCategory.armed
            max_damage = 50
            attack_value = 5
            defense_value = 0
            terrain_usage = TerrainUsage.roads
            max_roam_length = 512
            permission = Permission.entertainer
            can_cross_ferry = true
            boards_ferry = true
            ferry_wait_action = int(EntertainerAction.wait_for_ferry)
            ferry_ride_action = int(EntertainerAction.on_ferry)

            animations {
                Anim walk { pack = Pack.expansion_spr; id = 20; max_frames = 12 }
                Anim death { pack = Pack.expansion_spr; id = 21; max_frames = 8; loop = false }
                Anim big_image { pack = Pack.expansion; id = 1 }
            }

            sounds {
                Sound zookeeper_danger_of_plague { file = "zookeeper_e01.wav"; text = "#zookeeper_danger_of_plague" }
                Sound zookeeper_no_food_in_city { file = "zookeeper_e02.wav"; text = "#zookeeper_no_food_in_city" }
                Sound zookeeper_defenses_are_weak { file = "zookeeper_e03.wav"; text = "#zookeeper_defenses_are_weak" }
                Sound zookeeper_need_more_workers { file = "zookeeper_e04.wav"; text = "#zookeeper_need_more_workers" }
                Sound zookeeper_gods_are_angry { file = "zookeeper_e05.wav"; text = "#zookeeper_gods_are_angry" }
                Sound zookeeper_reputation_is_low { file = "zookeeper_e06.wav"; text = "#zookeeper_reputation_is_low" }
                Sound zookeeper_high_unemployment { file = "zookeeper_e07.wav"; text = "#zookeeper_high_unemployment" }
                Sound zookeeper_low_entertainment { file = "zookeeper_e08.wav"; text = "#zookeeper_low_entertainment" }
                Sound zookeeper_city_is_ok { file = "zookeeper_e09.wav"; text = "#zookeeper_city_is_ok" }
                Sound zookeeper_city_is_amazing { file = "zookeeper_e10.wav"; text = "#zookeeper_city_is_amazing" }
            }
        }
    }

    function before_action() {
    }

    function acquire_attack() {
        f.set_flag(FIGURE_FLAG_IN_ATTACK, true)
    }

    function poof_when_arrived() {
        let direction = int(f.direction)
        if (direction == DIR_NONE || direction == DIR_CAN_NOT_REACH) {
            f.poof()
        }
    }

    function closest_venue() : Building? {
        var zoos : array<int>
        var roads : array<int>
        each_building(BuildingType.zoo, $(var zoo : Building) {
            if (zoo.num_workers > 0 && zoo.is_main && length(zoos) < settings.max_venues
                && int(zoo.entertainment().juggler_visited) == 0) {
                zoos.push(int(zoo.id))
                roads.push(zoo.road_access.grid_offset)
            }
        })
        let chosen = empty(zoos) ? -1 : f.tile.first_reachable(roads)
        return building_at(chosen < 0 ? 0 : zoos[chosen])
    }

    function leave_zoo() {
        f.wait_ticks_missile = uint8(0)
        if (self.waits_inside()) {
            return
        }
        let road = f.home.road_access.closest_road(f.home.size, entertainer_settings.road_radius)
        if (road.valid) {
            self.cross_country_to(road, int(EntertainerAction.exiting_school))
        } else {
            f.poof()
        }
    }

    function exit_zoo() {
        f.use_cross_country = true
        f.set_flag(FIGURE_FLAG_INVISIBLE, true)
        if (!f.move_cross_country(1)) {
            return
        }
        let venue = self.closest_venue()
        let road = venue == null ? Tile() : venue.closest_road(entertainer_settings.road_radius)
        if (!road.valid) {
            f.poof()
            return
        }
        f.set_destination_building(int(venue.id))
        f.advance_action(EntertainerAction.going_to_venue)
        f.set_destination(road)
        f.roam_length = int16(0)
    }

    function walk_to_venue() {
        f.set_flag(FIGURE_FLAG_INVISIBLE, false)
        f.roam_length = int16(int(f.roam_length) + 1)
        if (int(f.roam_length) >= entertainer_settings.venue_walk_ticks) {
            f.poof()
        }
        f.move_ticks(int(f.speed_multiplier))
        if (int(f.direction) == DIR_REROUTE) {
            f.route_remove()
        }
        self.poof_when_arrived()
    }

    function roam_streets() {
        f.set_flag(FIGURE_FLAG_INVISIBLE, false)
        f.roam_length = int16(int(f.roam_length) + 1)
        if (int(f.roam_length) >= int(f.max_roam_length)) {
            let road = f.home.closest_road(entertainer_settings.road_radius)
            if (road.valid) {
                f.advance_action(EntertainerAction.returning)
                f.set_destination(road)
            } else {
                f.poof()
            }
        }
        f.roam_ticks(int(f.speed_multiplier))
    }

    function ride_ferry() {
        f.set_flag(FIGURE_FLAG_INVISIBLE, true)
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        if (int(f.wait_ticks) > entertainer_settings.ferry_ticks) {
            f.wait_ticks = int16(0)
            if (!f.is_queued_for_ferry) {
                f.advance_action(EntertainerAction.at_school_created)
            }
        }
    }

    function action() {
        f.terrain_usage = uint8(TerrainUsage.roads)
        if (f.in_attack) {
            f.fight()
        } elif (f.is_action(EntertainerAction.exiting_school)) {
            self.exit_zoo()
        } elif (f.is_action(EntertainerAction.going_to_venue)) {
            self.walk_to_venue()
        } elif (f.is_action(EntertainerAction.roaming)) {
            self.roam_streets()
        } elif (f.is_action(EntertainerAction.returning)) {
            f.move_ticks(int(f.speed_multiplier))
            if (int(f.direction) == DIR_REROUTE) {
                f.poof()
            }
            self.poof_when_arrived()
        } elif (f.is_action(EntertainerAction.on_ferry)) {
            self.ride_ferry()
        } elif (f.is_action(EntertainerAction.wait_for_ferry)) {
            f.set_animation_frame(0)
        } elif (f.is_action(EntertainerAction.at_school_created)) {
            self.leave_zoo()
        } else {
            f.advance_action(EntertainerAction.at_school_created)
        }
    }

    function provide_service() : int {
        return f.cover_inhabited_houses(HouseCoverage.zookeeper)
    }

    function phrase_key() : string {
        if (city().invading_enemies > 0) {
            return "zookeeper_defenses_are_weak"
        }
        if (city().health < 20) {
            return "zookeeper_danger_of_plague"
        }
        var keys : array<string>
        let sentiment = city().sentiment
        keys.add_if(sentiment < 30, "zookeeper_reputation_is_low")
        keys.add_if(city().workers_needed > 10, "zookeeper_need_more_workers")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "zookeeper_high_unemployment")
        keys.add_if(mood_is(LowMoodReason.no_food), "zookeeper_no_food_in_city")
        keys.add_if(gods_are_angry(), "zookeeper_gods_are_angry")
        keys.add_if(low_entertainment(), "zookeeper_low_entertainment")
        if (sentiment > 90) {
            keys.push("zookeeper_city_is_amazing")
        } elif (sentiment > 40) {
            keys.push("zookeeper_city_is_ok")
        }
        return keys.pick("zookeeper_city_is_ok")
    }
}
