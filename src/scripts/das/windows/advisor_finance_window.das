module advisor_finance_window

require advisor_window
require math

let FINANCE_ROW = 15
let FINANCE_LINE = 550

[window(kind=advisor_window)]
struct AdvisorFinancialWindow : AdvisorWindow {
    row : int2

    function config(var ui : WindowParams) {
        ui {
            self.add_advisor(ui, Advisor.financial, 10, "message_overseer_treasury")

            Header title {
                pos = (60, 17)
                text = loc(60, 0)
            }

            InnerPanel inner_panel {
                margin = Margin(left = 64, top = 48)
                size = (34, 5)

                Text treasury { margin = Margin(left = 6, top = 10) }

                Text tax_header {
                    margin = Margin(left = 70, top = 30)
                    text = "#tax_rate_of"
                    font = Font.normal_white_on_dark
                }

                Text tax_value {
                    margin = Margin(left = 240, top = 30)
                    font = Font.normal_white_on_dark
                }

                Text tax_payers {
                    margin = Margin(left = 10, top = 60)
                    font = Font.normal_white_on_dark
                }

                ArrowDown dec_tax { margin = Margin(left = 170, top = 25) }
                ArrowUp inc_tax { margin = Margin(left = 195, top = 25) }
            }

            Text last_year {
                pos = (270, 128)
                text = loc(60, 6)
                font = Font.normal_black_on_light
            }

            Text this_year {
                pos = (400, 128)
                text = loc(60, 7)
                font = Font.normal_black_on_light
            }

            Text incomes_base { margin = Margin(left = 10, top = 145) }
            Text expenses_base { margin = Margin(left = 10, top = 228) }
            HelpButton button_help {}
        }
    }

    function on_dec_tax() {
        emit(event_finance_change_tax(value = -1))
    }

    function on_inc_tax() {
        emit(event_finance_change_tax(value = 1))
    }

    function draw() {
        self.show_taxes()
        self.draw_incomes()
        self.draw_expenses()
    }

    function show_taxes() {
        let treasury = city_finance_treasury()
        let in_debt = treasury < 0
        var line = "{loc(60, in_debt ? 3 : 2)} {abs(treasury)}"
        if (historical_economy()) {
            line = "{line} ({loc("#finance_deben_unit_of_account")})"
        }
        w.treasury.text = line
        w.treasury.font = in_debt ? Font.normal_yellow : Font.normal_white_on_dark
        w.tax_value.text = ("{city().tax_percentage}% {loc(60, 4)} {loc("#debens")} "
            + "{city_taxes_estimated_income()}")
        w.tax_payers.text = ("{city().percentage_taxed_people}% {loc(60, 5)} {city_taxes_yearly_uncollected()} Db "
            + loc(60, 23))
    }

    function draw_incomes() {
        let last & = unsafe(finance_last_year())
        let now & = unsafe(finance_this_year())
        row = w.incomes_base.screen_pos + int2(0, 10)
        self.income_row(loc(60, 8), last.income.taxes, now.income.taxes)
        self.income_row(loc(60, 9), last.income.exports, now.income.exports)
        self.income_row(loc(60, 20), last.income.donated, now.income.donated)
        self.income_row(loc(60, 24), last.income.gold_delivered, now.income.gold_delivered)
        self.draw_separator()
        self.income_row(loc(60, 10), last.income.total, now.income.total)
    }

    function draw_expenses() {
        let last & = unsafe(finance_last_year())
        let now & = unsafe(finance_this_year())
        row = w.expenses_base.screen_pos + int2(0, 5)
        self.expense_row(loc(60, 11), last.expenses.imports, now.expenses.imports)
        self.expense_row(loc(60, 12), last.expenses.wages, now.expenses.wages)
        if (historical_economy()) {
            self.expense_row(loc("#finance_wages_paid_in_grain"), finance().grain_wages_last_year,
                finance().grain_wages)
        }
        self.expense_row(loc(60, 13), last.expenses.construction, now.expenses.construction)
        self.expense_row("{loc(60, 14)} {city_finance_interest_rate()}%", last.expenses.interest,
            now.expenses.interest)
        self.expense_row(loc(60, 15), last.expenses.salary, now.expenses.salary)
        self.expense_row(loc(60, 16), last.expenses.stolen, now.expenses.stolen)
        self.expense_row(loc(60, 21), last.expenses.tribute, now.expenses.tribute)
        self.expense_row(loc(60, 22), last.expenses.requests_and_festivals, now.expenses.requests_and_festivals)
        self.draw_separator()
        self.expense_row(loc(60, 17), last.expenses.total, now.expenses.total)
        self.draw_row_values(loc(60, 18), signed(last.net_in_out, "+"), signed(now.net_in_out, "+"),
            profit_font(last.net_in_out), profit_font(now.net_in_out))
        self.draw_row_values(loc(60, 19), "{last.balance}", "{now.balance}")
        if (historical_economy()) {
            draw_text(loc("#finance_historical_economy_hint"), row + int2(80, 4), Font.normal_black_on_light)
        }
    }

    function income_row(text : string; last, now : int) {
        self.draw_row_values(text, signed(last, "+"), signed(now, "+"))
    }

    function expense_row(text : string; last, now : int) {
        self.draw_row_values(text, signed(last, "-"), signed(now, "-"))
    }

    function draw_row_values(text, last, now : string; last_font : Font = Font.normal_black_on_light;
            now_font : Font = Font.normal_black_on_light) {
        draw_text(text, row + int2(80, 0), Font.normal_black_on_light)
        draw_text(last, row + int2(290, 0), last_font)
        draw_text(now, row + int2(430, 0), now_font)
        row.y += FINANCE_ROW
    }

    function draw_separator() {
        ui_draw_line(true, row + int2(50, 0), FINANCE_LINE)
        row.y += 5
    }
}

function historical_economy() : bool {
    return game_feature("gameplay_enhanced_historical_economy")
}

function signed(value : int; sign : string) : string {
    return value > 0 ? "{sign}{value}" : "{value}"
}

function profit_font(value : int) : Font {
    return value > 0 ? Font.normal_yellow : Font.normal_black_on_light
}
