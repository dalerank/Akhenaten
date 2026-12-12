log_info("akhenaten: ui ai governor window started")

[es=modal_window]
ai_governor_window {
    allow_rmb_goback : true
    draw_underlying : true
    pos [(sw(0) - px(40))/2, (sh(0) - px(28))/2]

    ui {
        background         : outer_panel({size[40, 28]})
        title              : header({pos[0, 16], size[px(40), 20], text:"#ai_governor_title", align:"center"})

        active             : checkbox({pos[24, 56], checkedfn: function () { return city_ai_governor.active } })
        active_label       : text({pos[56, 61], text:"#ai_governor_active", font: FONT_NORMAL_BLACK_ON_LIGHT})

        clear_ruins        : checkbox({pos[24, 86], checkedfn: function () { return city_ai_governor.clear_ruins } })
        clear_ruins_label  : text({pos[56, 91], text:"#ai_governor_clear_ruins", font: FONT_NORMAL_BLACK_ON_LIGHT})

        cover_fire         : checkbox({pos[24, 116], checkedfn: function () { return city_ai_governor.cover_fire } })
        cover_fire_label   : text({pos[56, 121], text:"#ai_governor_cover_fire", font: FONT_NORMAL_BLACK_ON_LIGHT})

        cover_collapse     : checkbox({pos[24, 146], checkedfn: function () { return city_ai_governor.cover_collapse } })
        cover_collapse_label : text({pos[56, 151], text:"#ai_governor_cover_collapse", font: FONT_NORMAL_BLACK_ON_LIGHT})

        build_housing      : checkbox({pos[24, 176], checkedfn: function () { return city_ai_governor.build_housing } })
        build_housing_label : text({pos[56, 181], text:"#ai_governor_build_housing", font: FONT_NORMAL_BLACK_ON_LIGHT})

        serve_water        : checkbox({pos[24, 206], checkedfn: function () { return city_ai_governor.serve_water } })
        serve_water_label  : text({pos[56, 211], text:"#ai_governor_serve_water", font: FONT_NORMAL_BLACK_ON_LIGHT})

        serve_food         : checkbox({pos[24, 236], checkedfn: function () { return city_ai_governor.serve_food } })
        serve_food_label   : text({pos[56, 241], text:"#ai_governor_serve_food", font: FONT_NORMAL_BLACK_ON_LIGHT})

        serve_religion     : checkbox({pos[24, 266], checkedfn: function () { return city_ai_governor.serve_religion } })
        serve_religion_label : text({pos[56, 271], text:"#ai_governor_serve_religion", font: FONT_NORMAL_BLACK_ON_LIGHT})

        serve_health       : checkbox({pos[330, 56], checkedfn: function () { return city_ai_governor.serve_health } })
        serve_health_label : text({pos[362, 61], text:"#ai_governor_serve_health", font: FONT_NORMAL_BLACK_ON_LIGHT})

        serve_entertainment : checkbox({pos[330, 86], checkedfn: function () { return city_ai_governor.serve_entertainment } })
        serve_entertainment_label : text({pos[362, 91], text:"#ai_governor_serve_entertainment", font: FONT_NORMAL_BLACK_ON_LIGHT})

        collect_taxes      : checkbox({pos[330, 116], checkedfn: function () { return city_ai_governor.collect_taxes } })
        collect_taxes_label : text({pos[362, 121], text:"#ai_governor_collect_taxes", font: FONT_NORMAL_BLACK_ON_LIGHT})

        defend_city        : checkbox({pos[330, 146], checkedfn: function () { return city_ai_governor.defend_city } })
        defend_city_label  : text({pos[362, 151], text:"#ai_governor_defend_city", font: FONT_NORMAL_BLACK_ON_LIGHT})

        hold_funds         : checkbox({pos[330, 176], checkedfn: function () { return city_ai_governor.hold_funds } })
        hold_funds_label   : text({pos[362, 181], text:"#ai_governor_hold_funds", font: FONT_NORMAL_BLACK_ON_LIGHT})

        manage_trade       : checkbox({pos[330, 206], checkedfn: function () { return city_ai_governor.manage_trade } })
        manage_trade_label : text({pos[362, 211], text:"#ai_governor_manage_trade", font: FONT_NORMAL_BLACK_ON_LIGHT})

        open_routes        : checkbox({pos[330, 236], checkedfn: function () { return city_ai_governor.open_routes } })
        open_routes_label  : text({pos[362, 241], text:"#ai_governor_open_routes", font: FONT_NORMAL_BLACK_ON_LIGHT})

        target_label       : text({pos[24, 310], text:"#ai_governor_target_population", font: FONT_NORMAL_BLACK_ON_LIGHT})
        target_value       : text({pos[250, 310], font: FONT_NORMAL_BLACK_ON_LIGHT})
        target_down        : arrowdown({pos[330, 304], tiny:false, allow_repeat: true })
        target_up          : arrowup({pos[354, 304], tiny:false, allow_repeat: true })

        funds_label        : text({pos[24, 340], text:"#ai_governor_min_funds", font: FONT_NORMAL_BLACK_ON_LIGHT})
        funds_value        : text({pos[250, 340], font: FONT_NORMAL_BLACK_ON_LIGHT})
        funds_down         : arrowdown({pos[330, 334], tiny:false, allow_repeat: true })
        funds_up           : arrowup({pos[354, 334], tiny:false, allow_repeat: true })

        target_funds_label : text({pos[24, 370], text:"#ai_governor_target_funds", font: FONT_NORMAL_BLACK_ON_LIGHT})
        target_funds_value : text({pos[250, 370], font: FONT_NORMAL_BLACK_ON_LIGHT})
        target_funds_down  : arrowdown({pos[330, 364], tiny:false, allow_repeat: true })
        target_funds_up    : arrowup({pos[354, 364], tiny:false, allow_repeat: true })

        btnok              : ok_button({margin{centerx:-20, bottom:-40} })
    }
}

[es=(ai_governor_window, ui_draw_foreground)]
function ai_governor_window_draw(window) {
    window.target_value.text = "" + city_ai_governor.target_population
    window.funds_value.text = "" + city_ai_governor.min_funds
    window.target_funds_value.text = "" + city_ai_governor.target_funds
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

[es=(ai_governor_window, serve_water)]
function ai_governor_window_serve_water(window) {
    city_ai_governor.serve_water = !city_ai_governor.serve_water
}

[es=(ai_governor_window, serve_food)]
function ai_governor_window_serve_food(window) {
    city_ai_governor.serve_food = !city_ai_governor.serve_food
}

[es=(ai_governor_window, serve_religion)]
function ai_governor_window_serve_religion(window) {
    city_ai_governor.serve_religion = !city_ai_governor.serve_religion
}

[es=(ai_governor_window, serve_health)]
function ai_governor_window_serve_health(window) {
    city_ai_governor.serve_health = !city_ai_governor.serve_health
}

[es=(ai_governor_window, serve_entertainment)]
function ai_governor_window_serve_entertainment(window) {
    city_ai_governor.serve_entertainment = !city_ai_governor.serve_entertainment
}

[es=(ai_governor_window, collect_taxes)]
function ai_governor_window_collect_taxes(window) {
    city_ai_governor.collect_taxes = !city_ai_governor.collect_taxes
}

[es=(ai_governor_window, defend_city)]
function ai_governor_window_defend_city(window) {
    city_ai_governor.defend_city = !city_ai_governor.defend_city
}

[es=(ai_governor_window, hold_funds)]
function ai_governor_window_hold_funds(window) {
    city_ai_governor.hold_funds = !city_ai_governor.hold_funds
}

[es=(ai_governor_window, manage_trade)]
function ai_governor_window_manage_trade(window) {
    city_ai_governor.manage_trade = !city_ai_governor.manage_trade
}

[es=(ai_governor_window, open_routes)]
function ai_governor_window_open_routes(window) {
    city_ai_governor.open_routes = !city_ai_governor.open_routes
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

[es=(ai_governor_window, target_funds_down)]
function ai_governor_window_target_funds_down(window) {
    city_ai_governor.target_funds = Math.max(0, city_ai_governor.target_funds - 100)
}

[es=(ai_governor_window, target_funds_up)]
function ai_governor_window_target_funds_up(window) {
    city_ai_governor.target_funds = city_ai_governor.target_funds + 100
}
