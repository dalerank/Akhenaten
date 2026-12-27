module workshop

require industry public

struct Workshop : Industry {
    function workshop_config(var p : building_static_params) {
        p {
            building_size = 2

            flags { is_workshop = true; is_industry = true; work_anim = true }
        }
    }

    function can_work() : bool {
        return b.progress_pct != 0 || b.has_inputs()
    }

    function update_animation() {
        b.base_update_animation()
        if (b.play_animation && !self.can_work()) {
            b.play_animation = false
        }
    }
}
