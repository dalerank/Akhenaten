log_info("akhenaten: ui widgets started")

uioptions {
    resource_icons  : {pack:PACK_EXPANSION, id:3}
    advisor_icons   : {pack:PACK_GENERAL, id:128, offset:0}
    arrow_button_tiny_down : {pack:PACK_GENERAL, id:212, offset:0}
    arrow_button_tiny_up : {pack:PACK_GENERAL, id:212, offset:3}
    arrow_button_down : {pack:PACK_UNLOADED, id:0, offset:18}
    arrow_button_up : {pack:PACK_UNLOADED, id:0, offset:16}
}

empty_info_window = {
    ui : {
        //background : { type : "outer_panel",  pos: [48, 48], size: [34, 20]},
    }
}

minimap_window {
    draw_size [73, 111]

    terrain_water {pack:PACK_GENERAL, id:142},
    terrain_shrub {pack:PACK_GENERAL, id:143},
    terrain_tree  {pack:PACK_GENERAL, id:143},
    terrain_marshland {pack:PACK_GENERAL, id:144},
    terrain_rock  {pack:PACK_GENERAL, id:145},
    terrain_elevation {pack:PACK_GENERAL, id:145},
    terrain_meadow {pack:PACK_GENERAL, id:146},
    terrain_flooplain {pack:PACK_GENERAL, id:146},
    terrain_road  {pack:PACK_GENERAL, id:147},
    terrain_bridge {pack:PACK_GENERAL, id:149, offset:170},
    terrain_wall  {pack:PACK_GENERAL, id:150},
    terrain_canal {pack:PACK_GENERAL, id:151},
    terrain_dune  {pack:PACK_GENERAL, id:211},
    terrain_teal  {pack:PACK_GENERAL, id:149, offset:200},
    terrain_bright_teal  {pack:PACK_GENERAL, id:149, offset:170},
    terrain_bright_blue  {pack:PACK_GENERAL, id:149, offset:170},
    terrain_dark_read  {pack:PACK_GENERAL, id:149, offset:165},
    terrain_purple {pack:PACK_GENERAL, id:149, offset:175},
    terrain_light_yellow {pack:PACK_GENERAL, id:149, offset:180},
    terrain_lilac  {pack:PACK_GENERAL, id:149, offset:195},
    terrain_orange {pack:PACK_GENERAL, id:149, offset:205},
}

window_warnings = {
    max_items : 5,
    timeout_ms : 15000,
    top_offset : 30,
    message_interval : 25,
    ui : {
        dummy : dummy({})
    }
}
