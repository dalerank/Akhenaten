log_info("akhenaten: ui_infrastructure_window.js loaded")

[es=building_info_window]
infrastructure_common_info_window {
    related_buildings [BUILDING_FIREHOUSE]
    ui : baseui(building_info_window, {
        background   : outer_panel({size: [29, 20]})
        inner_panel  : inner_panel({pos[16, 136], size[27, 4]
                            ui {
                                workers_img  : image({pack:PACK_GENERAL, id:134, offset:14, pos[20, 10] })
                                workers_text : text({pos[50, 16], text:"${building.num_workers} ${loc.building_employee} ( ${model.laborers}  ${loc.building_employee_needed} )", font: FONT_NORMAL_BLACK_ON_DARK})
                            }
                        })
        description  : text({ pos[20, 210], wrap:px(27), font : FONT_NORMAL_BLACK_ON_LIGHT, multiline:true })
    })
}

[es=(infrastructure_common_info_window, init)]
function infrastructure_common_info_window_init(window) {
    var b = city.get_building(window.bid)
    window.warning_text.text = building_info_window_walker_state(b)
    window.description.text = __loc(b.meta_text_id, 1)
}
