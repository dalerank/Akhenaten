module transport_ship

require service_walker
require figure_config

[figure(type=transport_ship)]
struct TransportShip : ServiceWalker {
    function config(var p : figure_transport_ship_static_params) {
        p {
            category = FigureCategory.citizen
            max_damage = 250
            terrain_usage = TerrainUsage.any

            meta { text_id = 184; help_link = "message_figure_transport_ship" }

            animations {
                Anim walk { pack = Pack.spr_main; id = 34; max_frames = 4; duration = 10 }
                Anim swim { pack = Pack.spr_main; id = 34; max_frames = 4; duration = 10 }
                Anim death { pack = Pack.spr_main; id = 35; max_frames = 8; loop = false }
                Anim idle { pack = Pack.spr_main; id = 36; max_frames = 1 }
                Anim wake { pack = Pack.spr_main; id = 456; max_frames = 4; duration = 3 }
                Anim swim_swept { pack = Pack.spr_main; id = 34; max_frames = 4; duration = 10 }
                Anim death_swept { pack = Pack.spr_main; id = 35; max_frames = 8; loop = false }
                Anim idle_swept { pack = Pack.spr_main; id = 36; max_frames = 1 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.transport_ship) }
            }

            sounds {
                Sound transport_must_protect_our_ship { file = "transport_e01.wav"; text = "#transport_must_protect_our_ship" }
                Sound transport_enemy_is_here { file = "transport_e02.wav"; text = "#transport_enemy_is_here" }
                Sound transport_were_prepared { file = "transport_e03.wav"; text = "#transport_were_prepared" }
                Sound transport_ready_if_need_arises { file = "transport_e04.wav"; text = "#transport_ready_if_need_arises" }
            }

            dock_wait_ticks = 50
            face_enemy_wait = 19
            face_enemy_range = 5
            legion_drowns_tick = 2
            evade_ticks = 75
            evade_range = 18
            hull_auto_repair_percent = 15
            escape_distance = 10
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
