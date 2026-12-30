module gatherer

require service_walker public

struct GathererConfig {
    timber_load : int = 25
    reeds_load : int = 50
    harvest_ticks : int = 300
    ferry_wait_ticks : int = 100
}

let gatherer_settings = GathererConfig()

struct Gatherer : ServiceWalker {
    function before_action() {
        if (f.home.state != BuildingState.valid) {
            f.poof()
        }
    }

    function use_ferry(next_action : int) : bool {
        let state = int(f.action_state)
        if (state == int(CartpusherAction.on_ferry)) {
            f.set_flag(FIGURE_FLAG_INVISIBLE, true)
            return true
        }
        if (state != int(CartpusherAction.wait_for_ferry)) {
            return false
        }
        f.set_animation_frame(0)
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        if (int(f.wait_ticks) > gatherer_settings.ferry_wait_ticks) {
            f.wait_ticks = int16(0)
            if (!f.is_queued_for_ferry) {
                f.set_flag(FIGURE_FLAG_INVISIBLE, false)
                f.advance_action(next_action)
            }
        }
        return true
    }

    function harvest(next_action : int) {
        if (int(f.wait_ticks) >= gatherer_settings.harvest_ticks) {
            f.tile.deplete_vegetation()
            f.advance_action(next_action)
        }
        let progress = game_feature("gameplay_change_multiple_gatherers") ? f.tile.gatherers_count() : 1
        f.wait_ticks = int16(int(f.wait_ticks) + progress)
    }
}
