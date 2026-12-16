log_info("akhenaten: ui_architect_post_window.js loaded")

[es=building_info_window]
info_window_architect_post {
    related_buildings [BUILDING_ARCHITECT_POST]
    ui : baseui(building_info_window, {
        inner_panel  : inner_panel({pos[16, 136], size[27, 4]
                            ui {
                                workers_img  : image({pack:PACK_GENERAL, id:134, offset:14, pos[20, 10] })
                                workers_text : text({pos[50, 16], text:"${building.num_workers} ${loc.building_employee} ( ${model.laborers}  ${loc.building_employee_needed} )", font: FONT_NORMAL_BLACK_ON_DARK})
                            }
                        })
    })
}

[es=(info_window_architect_post, init)]
function info_window_architect_post_init(window) {
    window.warning_text.text = building_info_window_walker_state(city.get_building(window.bid))
}
