log_info("akhenaten: ui advisor military started")

function get_figure_type_str(figure_type) {
    if (figure_type == FIGURE_INFANTRY)  return __loc(138, 34)
    if (figure_type == FIGURE_FCHARIOTEER) return __loc(138, 33)
    if (figure_type == FIGURE_ARCHER) return __loc(138, 35)
    return ""
}

function advisor_military_forts_on_render_item(p) {
    var i = p.user_data
    var form = city.get_battalion_by_index(i)
    if (!form) {
        return
    }
    var x = p.x
    var y = p.y

    ui.button({ text:"", pos:[x + 2, y + 1], size:[px(35) - 4, 40], font:FONT_NORMAL_BLACK_ON_DARK, border:false, body:false })

    var battalion_image = get_image(PACK_GENERAL, 127, form.batalion_id)
    ui.image(battalion_image, {x: x + 10, y: y + 6})
    ui.label(__loc(138, form.batalion_id), vec2i(x + 62, y + 7), FONT_NORMAL_WHITE_ON_DARK)

    var num_figures_str = "" + form.num_figures + " " + get_figure_type_str(form.figure_type)
    ui.label(num_figures_str, vec2i(x + 62, y + 24), FONT_NORMAL_BLACK_ON_DARK)

    var morale_str = __loc(138, 37 + ((form.morale / 5) | 0))
    ui.label_ex(morale_str, vec2i(x + 162, y + 15), FONT_NORMAL_BLACK_ON_DARK, UiFlags_AlignCentered, 150)

    var exp_image = get_image("pharaoh_general/paneling_00537")
    exp_image.tid += ((form.experience / 100) | 0)
    ui.button({ text:"", pos:[x + 322, y + 7], size:[30, 30], font:FONT_NORMAL_BLACK_ON_DARK})
    ui.image(exp_image, { x: x + 325, y: y + 10})

    var goto_legion_image = get_image("pharaoh_general/paneling_00531")
    var goto_clicked = ui.button({text:"", pos:[x + 402, y + 7], size:[30, 30]})
    if (goto_clicked == ui.button_clicked) {
        city.camera_go_to(form.home)
        ui.window_city_show()
    }
    ui.image(goto_legion_image, { x: x + 405, y: y + 10 })

    var fort_image = get_image("pharaoh_general/paneling_00532")
    fort_image.tid += (form.is_at_fort ? 1 : 0)
    var back_to_fort_clicked = ui.button({text:"", pos:[x + 462, y + 7], size:[30, 30], font:FONT_NORMAL_BLACK_ON_DARK})
    if (back_to_fort_clicked == ui.button_clicked) {
        emit event_player_batalion_return_home{ index: form.index }
    }
    ui.image(fort_image, { x: x + 465, y: y + 10 })

    var kingdom_service = get_image("pharaoh_general/paneling_00534")
    kingdom_service.tid += (form.empire_service ? 1 : 0)
    var kingdom_service_clicked = ui.button({text:"", pos:[x + 522, y + 7], size:[30, 30], font:FONT_NORMAL_BLACK_ON_DARK})
    if (kingdom_service_clicked == ui.button_clicked) {
        emit event_player_batalion_set_empire_service{ index: form.index, value: !form.empire_service }
    }
    ui.image(kingdom_service, vec2i(x + 525, y + 10))
}

[es=advisor_window]
advisor_military_window {
    stack_group: "advisors"
    advisor: ADVISOR_MILITARY
    allow_rmb_goback : true
    help_id: "message_overseer_military"
    ui : baseui(advisor_window_base, {
        advisor_area            : dummy({ pos [(sw(0) - px(40)) / 2, (sh(0) - px(30)) / 2], size:[px(40), px(27)]
            ui : {
                background   : outer_panel({size[40, 27]})

                title        : text({pos[60, 12], text{group:51, id:0}, font : FONT_LARGE_BLACK_ON_LIGHT })
                advisor_icon : image({pack:PACK_GENERAL, id:128, offset:1, pos[10, 10] })

                h1_1         : text({text{group:51, id:1}, pos[425, 43], font:FONT_NORMAL_BLACK_ON_LIGHT})
                h1_2         : text({text{group:51, id:2}, pos[425, 58], font:FONT_NORMAL_BLACK_ON_LIGHT})
                h2_1         : text({text{group:51, id:3}, pos[490, 43], font:FONT_NORMAL_BLACK_ON_LIGHT})
                h2_2         : text({text{group:51, id:4}, pos[490, 58], font:FONT_NORMAL_BLACK_ON_LIGHT})
                h3_1         : text({text{group:51, id:5}, pos[550, 43], font:FONT_NORMAL_BLACK_ON_LIGHT})
                h3_2         : text({text{group:51, id:6}, pos[550, 58], font:FONT_NORMAL_BLACK_ON_LIGHT})
                h4_morale    : text({text{group:138, id:36}, pos[250, 58], font:FONT_NORMAL_BLACK_ON_LIGHT})
                h5_1         : text({text{group:51, id:17}, pos[350, 43], font:FONT_NORMAL_BLACK_ON_LIGHT})
                h5_2         : text({text{group:51, id:18}, pos[330, 58], font:FONT_NORMAL_BLACK_ON_LIGHT})

                inner_panel  : inner_panel({pos[32, 70], size[36, 12]})

                forts_list   : scrollable_list({
                    pos[38, 76]
                    size[35, 11]
                    view_items: 4
                    buttons_size_y: 44
                    buttons_margin_x: 0
                    buttons_margin_y: 0
                    text_padding_x: 0
                    text_padding_y: 0
                    draw_scrollbar_always: false
                    draw_paneling: false
                    onrender_item: advisor_military_forts_on_render_item
                })

                nothing_text : text({text:"", pos[42, 70 + px(16) / 2], size[px(36), -1], multiline:true, font:FONT_NORMAL_BLACK_ON_LIGHT })
                forts_area   : dummy({ margin{left:30, bottom:-90}
                                        ui {
                                            imgb1       : image({path:"pharaoh_general/paneling_00047", pos[0, 10]})
                                            enemy_text  : text({pos[30, 10], font:FONT_NORMAL_BLACK_ON_LIGHT})

                                            imgb2       : image({path:"pharaoh_general/paneling_00047", pos[0, 30]})
                                            distant_text: text({pos[30, 30], font:FONT_NORMAL_BLACK_ON_LIGHT})

                                            imgb3       : image({path:"pharaoh_general/paneling_00047", pos[0, 50]})
                                            forts_text  : text({pos[30, 50], font:FONT_NORMAL_BLACK_ON_LIGHT})
                                        }
                                    })

                navy_btn      : image_button({pos[532, 347], size[80, 48], pack:PACK_GENERAL, id:4, offset:1, tooltip:[68, 144], param1: ADVISOR_FLEET, onclick_event: "show_advisor" })

                button_help   : help_button({})
            }
        })
    })
}

[es=(advisor_military_window, init)]
function advisor_military_window_init(window) {
    var enemy_text_id = 8
    if (city.figures.enemies) { enemy_text_id = 10 }
    else if (city.figures.kingdome_soldiers) { enemy_text_id = 11 }

    var distant_battle_text_id = 12
    if (empire.active_battle.egyptian_months_to_travel_back > 0) { distant_battle_text_id = 15 }
    else if (empire.active_battle.egyptian_months_to_travel_forth > 0) { distant_battle_text_id = 14 }
    else if (empire.active_battle.months_until_battle > 0) { distant_battle_text_id = 13 }

    window.enemy_text.text = __loc(51, enemy_text_id)
    window.distant_text.text = __loc(51, distant_battle_text_id)

    var total_soldiers_str = __loc(8, 46) + " " + city.military.total_soldiers
    var total_batalions_str = city.military.total_batalions + " " + __loc(8, 49)
    window.forts_text.text = total_soldiers_str + " " + __loc(51, 7) + " " + total_batalions_str

    if (city.num_forts > 0) {
        window.nothing_text.enabled = false
        window.forts_list.enabled = true
        var list = window.forts_list
        list.clear()
        for (var i = 0; i < city.num_forts; i++) {
            list.add_item("fort", i)
        }
    } else {
        window.nothing_text.enabled = true
        window.nothing_text.text = __loc(51, 16)
        window.forts_list.enabled = false
        window.forts_list.clear()
    }

    advisors_toolbar_refresh(window, ADVISOR_MILITARY)
}
