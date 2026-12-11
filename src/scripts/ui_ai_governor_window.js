log_info("akhenaten: ui ai governor window started")

[es=modal_window]
ai_governor_window {
    allow_rmb_goback : true
    draw_underlying : true
    pos [(sw(0) - px(26))/2, (sh(0) - px(21))/2]

    ui {
        background         : outer_panel({size[26, 21]})
        title              : header({pos[0, 16], size[px(26), 20], text:"#ai_governor_title", align:"center"})

        active             : checkbox({pos[24, 56], checkedfn: function () { return city_ai_governor.active } })
        active_label       : text({pos[56, 61], text:"#ai_governor_active", font: FONT_NORMAL_BLACK_ON_LIGHT})

        clear_ruins        : checkbox({pos[24, 92], checkedfn: function () { return city_ai_governor.clear_ruins } })
        clear_ruins_label  : text({pos[56, 97], text:"#ai_governor_clear_ruins", font: FONT_NORMAL_BLACK_ON_LIGHT})

        cover_fire         : checkbox({pos[24, 122], checkedfn: function () { return city_ai_governor.cover_fire } })
        cover_fire_label   : text({pos[56, 127], text:"#ai_governor_cover_fire", font: FONT_NORMAL_BLACK_ON_LIGHT})

        cover_collapse     : checkbox({pos[24, 152], checkedfn: function () { return city_ai_governor.cover_collapse } })
        cover_collapse_label : text({pos[56, 157], text:"#ai_governor_cover_collapse", font: FONT_NORMAL_BLACK_ON_LIGHT})

        build_housing      : checkbox({pos[24, 182], checkedfn: function () { return city_ai_governor.build_housing } })
        build_housing_label : text({pos[56, 187], text:"#ai_governor_build_housing", font: FONT_NORMAL_BLACK_ON_LIGHT})

        target_label       : text({pos[24, 220], text:"#ai_governor_target_population", font: FONT_NORMAL_BLACK_ON_LIGHT})
        target_value       : text({pos[250, 220], font: FONT_NORMAL_BLACK_ON_LIGHT})
        target_down        : arrowdown({pos[330, 214], tiny:false, allow_repeat: true })
        target_up          : arrowup({pos[354, 214], tiny:false, allow_repeat: true })

        funds_label        : text({pos[24, 250], text:"#ai_governor_min_funds", font: FONT_NORMAL_BLACK_ON_LIGHT})
        funds_value        : text({pos[250, 250], font: FONT_NORMAL_BLACK_ON_LIGHT})
        funds_down         : arrowdown({pos[330, 244], tiny:false, allow_repeat: true })
        funds_up           : arrowup({pos[354, 244], tiny:false, allow_repeat: true })

        btnok              : ok_button({margin{centerx:-20, bottom:-40} })
    }
}

[es=(ai_governor_window, ui_draw_foreground)]
function ai_governor_window_draw(window) {
    window.target_value.text = "" + city_ai_governor.target_population
    window.funds_value.text = "" + city_ai_governor.min_funds
}

[es=(ai_governor_window, btnok)]
function ai_governor_window_ok(window) {
    window_go_back()
}

[es=(ai_governor_window, active)]
function ai_governor_window_active(window) {
    city_ai_governor.active = !city_ai_governor.active
}

[es=(ai_governor_window, clear_ruins)]
function ai_governor_window_clear_ruins(window) {
    city_ai_governor.clear_ruins = !city_ai_governor.clear_ruins
}

[es=(ai_governor_window, cover_fire)]
function ai_governor_window_cover_fire(window) {
    city_ai_governor.cover_fire = !city_ai_governor.cover_fire
}

[es=(ai_governor_window, cover_collapse)]
function ai_governor_window_cover_collapse(window) {
    city_ai_governor.cover_collapse = !city_ai_governor.cover_collapse
}

[es=(ai_governor_window, build_housing)]
function ai_governor_window_build_housing(window) {
    city_ai_governor.build_housing = !city_ai_governor.build_housing
}

[es=(ai_governor_window, target_down)]
function ai_governor_window_target_down(window) {
    city_ai_governor.target_population = Math.max(0, city_ai_governor.target_population - 100)
}

[es=(ai_governor_window, target_up)]
function ai_governor_window_target_up(window) {
    city_ai_governor.target_population = city_ai_governor.target_population + 100
}

[es=(ai_governor_window, funds_down)]
function ai_governor_window_funds_down(window) {
    city_ai_governor.min_funds = Math.max(0, city_ai_governor.min_funds - 100)
}

[es=(ai_governor_window, funds_up)]
function ai_governor_window_funds_up(window) {
    city_ai_governor.min_funds = city_ai_governor.min_funds + 100
}
