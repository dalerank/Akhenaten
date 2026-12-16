log_info("akhenaten: ui police station info window started")

[es=building_info_window]
info_window_police_station {
    related_buildings [BUILDING_POLICE_STATION]
    ui : baseui(building_info_window, {
        inner_panel     : inner_panel({pos[16, 136], size[27, 4]
                            ui {
                                workers_img  : image({pack:PACK_GENERAL, id:134, offset:14, pos[20, 10] })
                                workers_text : text({pos[50, 16], text:"${building.num_workers} ${loc.building_employee} ( ${model.laborers}  ${loc.building_employee_needed} )", font: FONT_NORMAL_BLACK_ON_DARK})
                            }
                        })
        weapon_icon     : resource_icon({ pos[32, 205], resource:RESOURCE_WEAPONS })
        weapon_stored   : text({ pos[55, 210], size[px(27), 20], font:FONT_NORMAL_BLACK_ON_LIGHT })
    })
}

[es=(info_window_police_station, init)]
function info_window_police_station_on_init(window) {
    var b = city.get_building(window.bid)
    window.warning_text.text = building_info_window_walker_state(b)

    var weapons = game_features.get('gameplay_change_police_weapons')
    window.weapon_icon.enabled = weapons
    window.weapon_stored.enabled = weapons
    window.weapon_stored.text = String(b.stored_resource(RESOURCE_WEAPONS))
}
