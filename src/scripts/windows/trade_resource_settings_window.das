module trade_resource_settings_window

require modal_window

let TRADE_STEP = 100

[window(kind=window)]
struct TradeResourceSettingsWindow : ModalWindow {
    function config(var ui : WindowParams) {
        ui {
            self.place(ui, int2(36, 15))

            OuterPanel background { size = (36, 15) }
            ResourceIcon icon { pos = (16, 18) }

            TextCenter title {
                pos = (0, 16)
                size = (px(36), -1)
                font = Font.large_black_on_light
            }

            self.add_line(ui, "production_state", int2(48, 42), int2(px(8), -1))
            self.add_line(ui, "production_store", int2(48, 62), int2(px(8), -1))
            self.add_line(ui, "could_import", int2(46, 92), int2(px(10), 30))
            self.add_status(ui, "import", 32)
            self.add_line(ui, "could_export", int2(314, 101), int2(px(8), -1))
            self.add_status(ui, "export", px(36) / 2)

            Button toggle_industry {
                pos = (-1, 130)
                margin = Margin(centerx = -200)
                size = (400, 30)
            }

            Button stockpile_industry {
                pos = (-1, 168)
                margin = Margin(centerx = -200)
                size = (400, 50)
                split = true
            }

            CloseButton button_close {}
            HelpButton button_help {}
        }
    }

    function add_line(var ui : WindowParams; name : string; pos, size : int2) {
        ui {
            TextCenter "{name}" {
                pos = pos
                size = size
                font = Font.normal_black_on_light
            }
        }
    }

    function add_status(var ui : WindowParams; name : string; x : int) {
        let button = "{name}_status"
        ui {
            Button "{button}" {
                pos = (x, 92)
                size = (px(16), 30)
                align = "left"

                ArrowDown "{name}_dec" {
                    pos = (px(16) - 51, 3)
                    onclick_event = "trade_less"
                }

                ArrowUp "{name}_inc" {
                    pos = (px(16) - 28, 3)
                    onclick_event = "trade_more"
                }
            }
        }
    }

    function init() {
        let good = w.argument
        w.icon.resource = self.traded_good()
        w.title.text = city_resource_name(good)
        w.production_state.text = self.production_text(good)
        w.production_store.text = "{city_yards_stored(good)} {loc(8, 10)} {loc(54, 15)}"
    }

    function production_text(good : int) : string {
        if (!city_resource_can_produce(good)) {
            return loc(54, 25)
        }
        let total = city_count_industry_total(good)
        let active = city_count_industry_active(good)
        let plural = total > 1 ? 1 : 0
        if (total <= 0) {
            return loc(54, 7)
        }
        if (city_resource_is_mothballed(good)) {
            return "{total} {loc(54, 10 + plural)}"
        }
        if (total == active) {
            return "{total} {loc(54, 8 + plural)}"
        }
        return "{active} {loc(54, 12)}, {total - active} {loc(54, 14)}"
    }

    function traded_good() : Resource {
        return as_resource(w.argument)
    }

    function draw_background() {
        let good = w.argument
        self.show_import(good)
        self.show_export(good)
        w.toggle_industry.enabled = city_count_industry_total(good) > 0
        w.toggle_industry.text = loc(54, city_resource_is_mothballed(good) ? 17 : 16)
        let first_line = city_resource_is_stockpiled(good) ? 26 : 28
        w.stockpile_industry.text = "{loc(54, first_line)}\n{loc(54, first_line + 1)}"
    }

    function amount_text(good, text_id : int) : string {
        return "{loc(54, text_id)} {city_resource_stack_proper_quantity(good, city_resource_trading_amount(good))}"
    }

    function show_import(good : int) {
        let status = trade_status(self.traded_good())
        let possible = city_resource_can_import(good, true)
        let importing = possible && status == TradeStatus.import
        w.could_import.enabled = !possible
        w.could_import.text = loc(54, city_resource_can_import(good, false) ? 34 : 41)
        w.import_status.enabled = possible
        w.import_status.text = (importing ? self.amount_text(good, 19)
            : loc(54, status == TradeStatus.import_as_needed ? 43 : 39))
        w.import_dec.enabled = importing
        w.import_inc.enabled = importing
    }

    function show_export(good : int) {
        let status = trade_status(self.traded_good())
        let possible = city_resource_can_export(good, true)
        let exporting = possible && status == TradeStatus.export
        w.could_export.enabled = !possible
        w.could_export.text = loc(54, city_resource_can_import(good, false) ? 35 : 42)
        w.export_status.enabled = possible
        w.export_status.text = (exporting ? self.amount_text(good, 20)
            : loc(54, status == TradeStatus.export_surplus ? 44 : 40))
        w.export_dec.enabled = exporting
        w.export_inc.enabled = exporting
    }

    function on_import_status() {
        emit(event_player_cycle_trade_import(resource = self.traded_good()))
    }

    function on_export_status() {
        emit(event_player_cycle_trade_export(resource = self.traded_good()))
    }

    function on_trade_less() {
        emit(event_player_change_trading_amount(resource = self.traded_good(), delta = -TRADE_STEP))
    }

    function on_trade_more() {
        emit(event_player_change_trading_amount(resource = self.traded_good(), delta = TRADE_STEP))
    }

    function on_toggle_industry() {
        emit(event_toggle_industry_mothballed(resource = self.traded_good()))
    }

    function on_stockpile_industry() {
        emit(event_player_toggle_stockpiled(resource = self.traded_good()))
    }

    function on_help() {
        ui_window_message_dialog_show("message_game_concept_industry")
    }
}
