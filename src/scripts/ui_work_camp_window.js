log_info("akhenaten: work camp window started")


[es=building_info_window]
info_window_work_camp {
    related_buildings [BUILDING_WORK_CAMP]
    ui : baseui(building_info_window, {
        inner_panel   : inner_panel({pos[16, 100], size[27, 3]
                            ui {
                                workers_img  : image({pack:PACK_GENERAL, id:134, offset:14, pos[20, 10] })
                                workers_text : text({pos[50, 16], text:"${building.num_workers} ${loc.building_employee} ( ${model.laborers}  ${loc.building_employee_needed} )", font: FONT_NORMAL_BLACK_ON_DARK})
                            }
                        })
        description   : text({ pos[20, 156], wrap:px(27), font : FONT_NORMAL_BLACK_ON_LIGHT, multiline:true })
    })
}

[es=(info_window_work_camp, init)]
function info_window_work_camp_warning_text(window) {
    __log_marker("window_show:info_window_work_camp")
    var b = city.get_building(window.bid)
    var reason = { group:b.meta_text_id, id:0 }
    if (b.has_road_access == false) {
        reason = { key: "#building_no_road_access" }
    } else if (b.num_workers == 0) {
        reason.id = 2
    } else if (b.has_figure(0)) {
        var f = b.get_figure(0)
        var dest = f.destination

        if (dest.is_farm) { reason.id = 5 }// working on floodplains
        else if (dest.is_monument) { reason.id = 6 } // working on monuments
        else { reason.id = 4 }
    } else {
        reason.id = 3
    }

    window.warning_text.text = __loc(reason)
    window.description.text = __loc(b.meta_text_id, 1)
}
