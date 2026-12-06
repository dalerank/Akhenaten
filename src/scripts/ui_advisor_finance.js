log_info("akhenaten: ui advisor financial started")

[es=advisor_window]
advisor_financial_window {
    advisor: ADVISOR_FINANCIAL
    allow_rmb_goback : true
    help_id: "message_overseer_treasury"
    ui : baseui(advisor_window_base, {
        advisor_area               : dummy({ pos [(sw(0) - px(40)) / 2, (sh(0) - px(30)) / 2], size:[px(40), px(27)]
            ui : {
                background         : outer_panel({size[40, 27]})
                advisor_icon       : image({pack:PACK_GENERAL, id:128, offset:10, pos[10, 10] })
                title              : header({pos[60, 17], text[60, 0]})

                inner_panel        : inner_panel({margin:{left:64, top:48}, size[34, 5]
                    ui {
                        treasury   : text({margin:{left:6, top:10}})

                        tax_header : text({text:"#tax_rate_of", margin:{left:70, top:30}, font:FONT_NORMAL_WHITE_ON_DARK})
                        tax_value  : text({margin:{left:240, top:30}, font:FONT_NORMAL_WHITE_ON_DARK})

                        tax_payers : text({margin:{left:10, top:60}, font:FONT_NORMAL_WHITE_ON_DARK})

                        dec_tax    : arrowdown({margin:{left:170, top:25}, tiny:false})
                        inc_tax    : arrowup({margin:{left:195, top:25}, tiny:false})
                    }
                })

                // table headers (HE grain expense row needs ~15px — pull tables up)
                last_year          : text({text[60, 6], pos[270, 128], font:FONT_NORMAL_BLACK_ON_LIGHT})
                this_year          : text({text[60, 7], pos[400, 128], font:FONT_NORMAL_BLACK_ON_LIGHT})

                incomes_base       : text({margin:{left:10, top:145}})
                expenses_base      : text({margin:{left:10, top:228}})

                button_help   : help_button({})
            }
        })
    })
}

[es=(advisor_financial_window, dec_tax)]
function advisor_financial_window_on_dec_tax(window) {
    emit event_finance_change_tax{ value: -1 }
}

[es=(advisor_financial_window, inc_tax)]
function advisor_financial_window_on_inc_tax(window) {
    emit event_finance_change_tax{ value: 1 }
}

function advisor_financial_window_update(window) {
    var ctreasury = city.finance.treasury
    var prefix = (ctreasury < 0) ? __loc(60, 3) : __loc(60, 2)

    window.treasury.text = prefix + " " + Math.abs(ctreasury)
    if (game_features.get('gameplay_enhanced_historical_economy')) {
        window.treasury.text = window.treasury.text + " (" + __loc("#finance_deben_unit_of_account") + ")"
    }
    window.treasury.font = (ctreasury < 0) ? FONT_NORMAL_YELLOW : FONT_NORMAL_WHITE_ON_DARK

    window.tax_value.text = city.taxes.tax_percentage + "% " + __loc(60, 4) + " " + __loc("#debens") + " " + city.taxes.estimated_income
    window.tax_payers.text = city.taxes.percentage_taxed_people + "% " + __loc(60, 5) + " " + __city_taxes_yearly_uncollected() + " Db " + __loc(60, 23)
}

function advisor_financial_window_update_incomes(window) {
    var last_year = city.finance.last_year
    var this_year = city.finance.this_year

    var line_y = window.incomes_base.screen_pos.y + 10
    var row_text_x = window.incomes_base.screen_pos.x + 80
    var row_last_year_x = window.incomes_base.screen_pos.x + 290
    var row_this_year_x = window.incomes_base.screen_pos.x + 430
    var line_start_x = window.incomes_base.screen_pos.x + 50
    var line_size_x = 550

    function format_income_val(val) {
        if (val > 0) {
            return "+" + val
        }
        return String(val)
    }

    function draw_row(text, y, value_last_year, value_this_year) {
        ui.label(text, vec2i(row_text_x, y), FONT_NORMAL_BLACK_ON_LIGHT)
        ui.label(format_income_val(value_last_year), vec2i(row_last_year_x, y), FONT_NORMAL_BLACK_ON_LIGHT)
        ui.label(format_income_val(value_this_year), vec2i(row_this_year_x, y), FONT_NORMAL_BLACK_ON_LIGHT)
        return y + 15
    }

    // INCOMES rows
    line_y = draw_row(__loc(60, 8), line_y, last_year.income.taxes, this_year.income.taxes)
    line_y = draw_row(__loc(60, 9), line_y, last_year.income.exports, this_year.income.exports)
    line_y = draw_row(__loc(60, 20), line_y, last_year.income.donated, this_year.income.donated)
    line_y = draw_row(__loc(60, 24), line_y, last_year.income.gold_delivered, this_year.income.gold_delivered)

    ui.line(true, vec2i(line_start_x, line_y), line_size_x)
    line_y += 5

    line_y = draw_row(__loc(60, 10), line_y, last_year.income.total, this_year.income.total)
}

function advisor_financial_window_update_expenses(window) {
    var last_year = city.finance.last_year
    var this_year = city.finance.this_year

    var line_y = window.expenses_base.screen_pos.y + 5
    var row_text_x = window.expenses_base.screen_pos.x + 80
    var row_last_year_x = window.expenses_base.screen_pos.x + 290
    var row_this_year_x = window.expenses_base.screen_pos.x + 430
    var line_start_x = window.expenses_base.screen_pos.x + 50
    var line_size_x = 550

    function format_expense_val(val) {
        if (val > 0) {
            return "-" + val
        }
        return String(val)
    }

    function draw_row(text, y, value_last_year, value_this_year) {
        ui.label(text, vec2i(row_text_x, y), FONT_NORMAL_BLACK_ON_LIGHT)
        ui.label(format_expense_val(value_last_year), vec2i(row_last_year_x, y), FONT_NORMAL_BLACK_ON_LIGHT)
        ui.label(format_expense_val(value_this_year), vec2i(row_this_year_x, y), FONT_NORMAL_BLACK_ON_LIGHT)
        return y + 15
    }

    function format_net_val(val) {
        if (val > 0) {
            return "+" + val
        }
        return String(val)
    }

    function draw_net_row(text, y, value_last_year, value_this_year) {
        ui.label(text, vec2i(row_text_x, y), FONT_NORMAL_BLACK_ON_LIGHT)

        var font_last = (value_last_year > 0) ? FONT_NORMAL_YELLOW : FONT_NORMAL_BLACK_ON_LIGHT
        var font_this = (value_this_year > 0) ? FONT_NORMAL_YELLOW : FONT_NORMAL_BLACK_ON_LIGHT

        ui.label(format_net_val(value_last_year), vec2i(row_last_year_x, y), font_last)
        ui.label(format_net_val(value_this_year), vec2i(row_this_year_x, y), font_this)
        return y + 15
    }

    function draw_balance_row(text, y, value_last_year, value_this_year) {
        ui.label(text, vec2i(row_text_x, y), FONT_NORMAL_BLACK_ON_LIGHT)
        ui.label(String(value_last_year), vec2i(row_last_year_x, y), FONT_NORMAL_BLACK_ON_LIGHT)
        ui.label(String(value_this_year), vec2i(row_this_year_x, y), FONT_NORMAL_BLACK_ON_LIGHT)
        return y + 15
    }

    // EXPENSES rows
    line_y = draw_row(__loc(60, 11), line_y, last_year.expenses.imports, this_year.expenses.imports)
    line_y = draw_row(__loc(60, 12), line_y, last_year.expenses.wages, this_year.expenses.wages)
    if (game_features.get('gameplay_enhanced_historical_economy')) {
        line_y = draw_row(__loc("#finance_wages_paid_in_grain"), line_y,
            city.finance.wages_grain_deben_last_year | 0,
            city.finance.wages_grain_deben_so_far | 0)
    }
    line_y = draw_row(__loc(60, 13), line_y, last_year.expenses.construction, this_year.expenses.construction)
    line_y = draw_row(__loc(60, 14) + " " + __city_finance_interest_rate() + "%", line_y, last_year.expenses.interest, this_year.expenses.interest)
    line_y = draw_row(__loc(60, 15), line_y, last_year.expenses.mayour_salary, this_year.expenses.mayour_salary)
    line_y = draw_row(__loc(60, 16), line_y, last_year.expenses.stolen, this_year.expenses.stolen)
    line_y = draw_row(__loc(60, 21), line_y, last_year.expenses.tribute, this_year.expenses.tribute)
    line_y = draw_row(__loc(60, 22), line_y, __city_finance_requests_and_festivals(false), __city_finance_requests_and_festivals(true))

    ui.line(true, vec2i(line_start_x, line_y), line_size_x);
    line_y += 5

    line_y = draw_row(__loc(60, 17), line_y, last_year.expenses.total, this_year.expenses.total)
    line_y = draw_net_row(__loc(60, 18), line_y, last_year.net_in_out, this_year.net_in_out)
    line_y = draw_balance_row(__loc(60, 19), line_y, last_year.balance, this_year.balance)

    if (game_features.get('gameplay_enhanced_historical_economy')) {
        ui.label(__loc("#finance_historical_economy_hint"), vec2i(row_text_x, line_y + 4), FONT_NORMAL_BLACK_ON_LIGHT)
    }
}

[es=(advisor_financial_window, init)]
function advisor_financial_window_on_init(window) {
    __city_finance_update_estimate_taxes()
    __city_finance_calculate_totals()
    advisors_toolbar_refresh(window, ADVISOR_FINANCIAL)
}

[es=(advisor_financial_window, ui_draw_foreground)]
function advisor_financial_window_on_draw(window) {
    advisor_financial_window_update(window)
    advisor_financial_window_update_incomes(window)
    advisor_financial_window_update_expenses(window)
}
