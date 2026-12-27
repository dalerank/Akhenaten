module building_walker

require service_walker public

struct BuildingWalker : HomeWalker {
    function waits_inside() : bool {
        f.set_flag(FIGURE_FLAG_INVISIBLE, true)
        f.set_animation_frame(0)
        f.wait_ticks = int16(int(f.wait_ticks) - 1)
        return int(f.wait_ticks) > 0
    }

    function cross_country_to(tile : Tile; action : int) {
        f.advance_action(action)
        f.set_cross_country_destination(tile)
        f.roam_length = int16(0)
    }

    function cross_door(roaming_action : int) {
        f.set_flag(FIGURE_FLAG_INVISIBLE, true)
        f.use_cross_country = true
        if (!f.move_cross_country(1)) {
            return
        }
        if (f.tile.building_id() == int(f.home.id)) {
            f.poof()
            return
        }
        f.advance_action(roaming_action)
        f.init_roaming(0)
        f.roam_length = int16(0)
    }

    function walk_to_door(entering_action : int) {
        f.set_flag(FIGURE_FLAG_INVISIBLE, false)
        f.move_ticks(1)
        let direction = int(f.direction)
        if (direction == DIR_NONE) {
            self.cross_country_to(f.home.tile, entering_action)
        } elif (direction == DIR_REROUTE || direction == DIR_CAN_NOT_REACH) {
            f.poof()
        }
    }
}
