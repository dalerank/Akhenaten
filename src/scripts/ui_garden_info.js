log_info("akhenaten: ui garden info started")

[es=terrain_info_window]
terrain_info_garden {
    related_terrain [terrain_info_garden]
    help_id           : "message_building_garden_plaze_statue"
    open_sounds       : [ "Wavs/park1.wav" ]
    ui : baseui(terrain_info_window, {
        title   : text({pos: [0, 16], size: [px(29), 13], font : FONT_LARGE_BLACK_ON_LIGHT, align:"center"})
        describe: text({pos: [32, 66], wrap: px(26), font : FONT_NORMAL_BLACK_ON_LIGHT, multiline: true})
    })
}

[es=(terrain_info_garden, init)]
function terrain_info_garden_on_init(window) {
    var text_id = city.get_building_params_by_type(BUILDING_GARDENS).meta_text_id
    window.title.text = __loc(text_id, 0)
    window.describe.text = __loc(text_id, 1)
}
