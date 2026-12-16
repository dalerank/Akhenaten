log_info("akhenaten: ui gatehouse info window")

[es=building_info_window]
info_window_gatehouse {
    first_advisor : ADVISOR_MILITARY
    related_buildings [BUILDING_MUD_GATEHOUSE, BUILDING_BRICK_GATEHOUSE, BUILDING_GATEHOUSE, BUILDING_DECORATIVE_GATEHOUSE]
    ui : baseui(building_info_window, {
        description : text({ pos[32, 114], wrap:px(25), font: FONT_NORMAL_BLACK_ON_LIGHT, multiline:true })
    })
}

[es=(info_window_gatehouse, init)]
function info_window_gatehouse_on_init(window) {
    var b = city.get_building(window.bid)
    if (!b) {
        return
    }
    var label = b.max_workers > 0 ? window.workers_desc : window.description
    label.text = __loc(b.meta_text_id, 1)
    building_info_window_setup_advisors(window)
}
