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

[es=ui_window]
info_window_pyramid = {
    ui : {
        background    : outer_panel({size: [29, 18]}),
        title         : text({pos: [0, 16], text:"${building.name}", size: [px(29), 20], font : FONT_LARGE_BLACK_ON_LIGHT, align:"center"}),
        subtitle      : text({pos: [32, 46], text:"${text.12}", size: [px(27), -1], wrap:px(27), font : FONT_NORMAL_BLACK_ON_LIGHT, multiline:true }),
        progress_text : text({pos: [32, 66], size:[px(27), 20], font : FONT_NORMAL_BLACK_ON_LIGHT }),
        warning_text  : text({pos: [32, 96], size:[px(27), -1], wrap:px(27), multiline:true, font : FONT_NORMAL_BLACK_ON_LIGHT }),
        stone_icon    : resource_icon({pos: [32, 200], resource: RESOURCE_STONE }),
        stone_text    : text({pos: [70, 204], size:[px(12), 20], font : FONT_NORMAL_BLACK_ON_LIGHT }),
        limestone_icon: resource_icon({pos: [180, 200], resource: RESOURCE_LIMESTONE }),
        limestone_text: text({pos: [218, 204], size:[px(12), 20], font : FONT_NORMAL_BLACK_ON_LIGHT }),
        timber_icon   : resource_icon({pos: [32, 230], resource: RESOURCE_TIMBER }),
        timber_text   : text({pos: [70, 234], size:[px(12), 20], font : FONT_NORMAL_BLACK_ON_LIGHT }),
        workers_img   : image({pack:PACK_GENERAL, id:134, offset:14, pos:[260, 215] }),
        workers_text  : text({pos: [290, 219], size:[px(10), 20], font : FONT_NORMAL_BLACK_ON_LIGHT }),
        button_help   : help_button({}),
        button_close  : close_button({}),
    }
}

[es=ui_window]
info_window_sphinx = {
    ui : {
        background     : outer_panel({size: [29, 16]}),
        title          : text({pos: [0, 16], text:"${building.name}", size: [px(29), 20], font : FONT_LARGE_BLACK_ON_LIGHT, align:"center"}),
        warning_text   : text({pos: [32, 56], size:[px(27), -1], wrap:px(27), multiline:true, font : FONT_NORMAL_BLACK_ON_LIGHT }),
        carpentry_text : text({pos: [32, 136], size:[px(27), 20], font : FONT_NORMAL_BLACK_ON_LIGHT }),
        masonry_text   : text({pos: [32, 156], size:[px(27), 20], font : FONT_NORMAL_BLACK_ON_LIGHT }),
        paint_icon     : resource_icon({pos: [32, 136], resource: RESOURCE_PAINT }),
        paint_text     : text({pos: [70, 140], size:[px(15), 20], font : FONT_NORMAL_BLACK_ON_LIGHT }),
        clay_icon      : resource_icon({pos: [180, 136], resource: RESOURCE_CLAY }),
        clay_text      : text({pos: [218, 140], size:[px(15), 20], font : FONT_NORMAL_BLACK_ON_LIGHT }),
        button_help    : help_button({}),
        button_close   : close_button({}),
    }
}

[es=ui_window]
info_window_sun_temple = {
    ui : {
        background    : outer_panel({size: [29, 16]}),
        title         : text({pos: [0, 16], text:"${building.name}", size: [px(29), 20], font : FONT_LARGE_BLACK_ON_LIGHT, align:"center"}),
        subtitle      : text({pos: [32, 46], text:"${text.12}", size: [px(27), -1], wrap:px(27), font : FONT_NORMAL_BLACK_ON_LIGHT, multiline:true }),
        progress_text : text({pos: [32, 66], size:[px(27), 20], font : FONT_NORMAL_BLACK_ON_LIGHT }),
        warning_text  : text({pos: [32, 96], size:[px(27), -1], wrap:px(27), multiline:true, font : FONT_NORMAL_BLACK_ON_LIGHT }),
        timber_icon   : resource_icon({pos: [32, 200], resource: RESOURCE_TIMBER }),
        timber_text   : text({pos: [70, 204], size:[px(15), 20], font : FONT_NORMAL_BLACK_ON_LIGHT }),
        sandstone_icon: resource_icon({pos: [180, 200], resource: RESOURCE_SANDSTONE }),
        sandstone_text: text({pos: [218, 204], size:[px(15), 20], font : FONT_NORMAL_BLACK_ON_LIGHT }),
        button_help   : help_button({}),
        button_close  : close_button({}),
    }
}

[es=ui_window]
info_window_mausoleum = {
    ui : {
        background    : outer_panel({size: [29, 16]}),
        title         : text({pos: [0, 16], text:"${building.name}", size: [px(29), 20], font : FONT_LARGE_BLACK_ON_LIGHT, align:"center"}),
        subtitle      : text({pos: [32, 46], text:"${text.12}", size: [px(27), -1], wrap:px(27), font : FONT_NORMAL_BLACK_ON_LIGHT, multiline:true }),
        progress_text : text({pos: [32, 66], size:[px(20), 20], font : FONT_NORMAL_BLACK_ON_LIGHT }),
        progress_pct  : text({pos: [200, 66], size:[px(8), 20], font : FONT_NORMAL_BLACK_ON_LIGHT }),
        warning_text  : text({pos: [32, 96], size:[px(27), -1], wrap:px(27), multiline:true, font : FONT_NORMAL_BLACK_ON_LIGHT }),
        timber_icon   : resource_icon({pos: [32, 200], resource: RESOURCE_TIMBER }),
        timber_text   : text({pos: [70, 204], size:[px(15), 20], font : FONT_NORMAL_BLACK_ON_LIGHT }),
        sandstone_icon: resource_icon({pos: [180, 200], resource: RESOURCE_SANDSTONE }),
        sandstone_text: text({pos: [218, 204], size:[px(15), 20], font : FONT_NORMAL_BLACK_ON_LIGHT }),
        button_help   : help_button({}),
        button_close  : close_button({}),
    }
}

[es=ui_window]
info_window_caesareum = {
    ui : {
        background    : outer_panel({size: [29, 18]}),
        title         : text({pos: [0, 16], text:"${building.name}", size: [px(29), 20], font : FONT_LARGE_BLACK_ON_LIGHT, align:"center"}),
        warning_text  : text({pos: [32, 56], size:[px(27), -1], wrap:px(27), multiline:true, font : FONT_NORMAL_BLACK_ON_LIGHT }),
        percent_text  : text({pos: [32, 136], size:[px(27), -1], wrap:px(27), multiline:true, font : FONT_NORMAL_BLACK_ON_LIGHT }),
        marble_text   : text({pos: [32, 160], size:[px(27), -1], wrap:px(27), multiline:true, font : FONT_NORMAL_BLACK_ON_LIGHT }),
        granite_text  : text({pos: [32, 204], size:[px(27), -1], wrap:px(27), multiline:true, font : FONT_NORMAL_BLACK_ON_LIGHT }),
        button_help   : help_button({}),
        button_close  : close_button({}),
    }
}

[es=ui_window]
info_window_alexandria_library = {
    ui : {
        background    : outer_panel({size: [29, 18]}),
        title         : text({pos: [0, 16], text:"${building.name}", size: [px(29), 20], font : FONT_LARGE_BLACK_ON_LIGHT, align:"center"}),
        subtitle      : text({pos: [32, 46], text:"${text.12}", size: [px(27), -1], wrap:px(27), font : FONT_NORMAL_BLACK_ON_LIGHT, multiline:true }),
        progress_text : text({pos: [32, 66], size:[px(20), 20], font : FONT_NORMAL_BLACK_ON_LIGHT }),
        progress_pct  : text({pos: [200, 66], size:[px(8), 20], font : FONT_NORMAL_BLACK_ON_LIGHT }),
        warning_text  : text({pos: [32, 96], size:[px(27), -1], wrap:px(27), multiline:true, font : FONT_NORMAL_BLACK_ON_LIGHT }),
        marble_icon   : resource_icon({pos: [32, 200], resource: RESOURCE_MARBLE }),
        marble_text   : text({pos: [70, 204], size:[px(10), 20], font : FONT_NORMAL_BLACK_ON_LIGHT }),
        timber_icon   : resource_icon({pos: [150, 200], resource: RESOURCE_TIMBER }),
        timber_text   : text({pos: [188, 204], size:[px(10), 20], font : FONT_NORMAL_BLACK_ON_LIGHT }),
        copper_icon   : resource_icon({pos: [268, 200], resource: RESOURCE_COPPER }),
        copper_text   : text({pos: [306, 204], size:[px(10), 20], font : FONT_NORMAL_BLACK_ON_LIGHT }),
        button_help   : help_button({}),
        button_close  : close_button({}),
    }
}

[es=ui_window]
info_window_pharos_lighthouse = {
    ui : {
        background    : outer_panel({size: [29, 16]}),
        title         : text({pos: [0, 16], text:"${building.name}", size: [px(29), 20], font : FONT_LARGE_BLACK_ON_LIGHT, align:"center"}),
        subtitle      : text({pos: [32, 46], text:"${text.12}", size: [px(27), -1], wrap:px(27), font : FONT_NORMAL_BLACK_ON_LIGHT, multiline:true }),
        progress_text : text({pos: [32, 66], size:[px(20), 20], font : FONT_NORMAL_BLACK_ON_LIGHT }),
        progress_pct  : text({pos: [200, 66], size:[px(8), 20], font : FONT_NORMAL_BLACK_ON_LIGHT }),
        warning_text  : text({pos: [32, 96], size:[px(27), -1], wrap:px(27), multiline:true, font : FONT_NORMAL_BLACK_ON_LIGHT }),
        marble_icon   : resource_icon({pos: [32, 200], resource: RESOURCE_MARBLE }),
        marble_text   : text({pos: [70, 204], size:[px(15), 20], font : FONT_NORMAL_BLACK_ON_LIGHT }),
        timber_icon   : resource_icon({pos: [180, 200], resource: RESOURCE_TIMBER }),
        timber_text   : text({pos: [218, 204], size:[px(15), 20], font : FONT_NORMAL_BLACK_ON_LIGHT }),
        button_help   : help_button({}),
        button_close  : close_button({}),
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
