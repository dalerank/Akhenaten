module transport_ship

require service_walker
require figure_config

[figure(type=transport_ship)]
struct TransportShip : ServiceWalker {
    function config(var p : figure_transport_ship_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.spr_main, id = 34, max_frames = 4, duration = 10)
            animations.swim = Anim(pack = Pack.spr_main, id = 34, max_frames = 4, duration = 10)
            animations.death = Anim(pack = Pack.spr_main, id = 35, max_frames = 8, loop = false)
            animations.idle = Anim(pack = Pack.spr_main, id = 36, max_frames = 1)
            animations.wake = Anim(pack = Pack.spr_main, id = 456, max_frames = 4, duration = 3)
            animations.swim_swept = Anim(pack = Pack.spr_main, id = 34, max_frames = 4, duration = 10)
            animations.death_swept = Anim(pack = Pack.spr_main, id = 35, max_frames = 8, loop = false)
            animations.idle_swept = Anim(pack = Pack.spr_main, id = 36, max_frames = 1)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.transport_ship))
            sounds.transport_must_protect_our_ship = Sound(file = "transport_e01.wav", text = "#transport_must_protect_our_ship")
            sounds.transport_enemy_is_here = Sound(file = "transport_e02.wav", text = "#transport_enemy_is_here")
            sounds.transport_were_prepared = Sound(file = "transport_e03.wav", text = "#transport_were_prepared")
            sounds.transport_ready_if_need_arises = Sound(file = "transport_e04.wav", text = "#transport_ready_if_need_arises")
            category = FigureCategory.citizen
            max_damage = 250
            terrain_usage = TerrainUsage.any
            meta.text_id = 184
            meta.help_link = "message_figure_transport_ship"
            dock_wait_ticks = int16(50)
            face_enemy_wait = int16(19)
            face_enemy_range = int16(5)
            legion_drowns_tick = int16(2)
            evade_ticks = int16(75)
            evade_range = int16(18)
            hull_auto_repair_percent = int16(15)
            escape_distance = int16(10)
        }
    }

    function on_the_way() : bool {
        let action = int(f.action_state)
        if (action < int(TransportShipAction.waiting) || action > int(TransportShipAction.returning_from_request)) {
            return false
        }
        return (action != int(TransportShipAction.docked) && action != int(TransportShipAction.evading)
            && action != int(TransportShipAction.queued_at_shipwright) && action != int(TransportShipAction.away_on_request))
    }

    function phrase_key() : string {
        var keys : array<string>
        let action = int(f.action_state)
        let docked = action == int(TransportShipAction.docked) || action == int(TransportShipAction.queued_at_shipwright)
        keys.add_if(city().invading_enemies > 0, "transport_enemy_is_here")
        keys.add_if(docked, "transport_were_prepared")
        keys.add_if(action == int(TransportShipAction.evading), "transport_enemy_is_here")
        keys.add_if(self.on_the_way(), "transport_must_protect_our_ship")
        keys.push("transport_ready_if_need_arises")
        return keys.pick("")
    }
}
