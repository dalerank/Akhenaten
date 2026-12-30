module hold_festival_window

require modal_window
require game/city/festivals

let GODS = 5
let GOD_PORTRAITS = 16

[window(kind=window)]
struct HoldFestivalWindow : ModalWindow {
    function config(var ui : WindowParams) {
        ui {
            help_id = "message_overseer_temples"
            self.place(ui, int2(34, 20))

            OuterPanel background { size = (34, 20) }

            TextCenter title {
                pos = (0, 20)
                size = (px(34), -1)
                font = Font.large_black_on_light
            }

            for (god in 0..GODS) {
                ImageButton "god{god}" {
                    pos = (100 * god + 30, 66)
                    pack = Pack.unloaded
                    id = 21
                    offset = GOD_PORTRAITS + god
                    offset_pressed = 5
                    offset_focused = 5
                    offset_disabled = 0
                    border = 1
                    param1 = god
                    onclick_event = "choose_god"
                }
            }

            ui.add("small_festival", self.size_button(FestivalType.small, -140))
            ui.add("middle_festival", self.size_button(FestivalType.large, -110))
            ui.add("large_festival", self.size_button(FestivalType.grand, -80))

            OkButton button_ok { margin = Margin(centerx = 20, bottom = -40) }
            CancelButton button_cancel { margin = Margin(centerx = 70, bottom = -40) }

            Text festival_type {
                margin = Margin(centerx = -115, bottom = -35)
                size = (544, -1)
            }

            HelpButton button_help {}
        }
    }

    function size_button(size : FestivalType; bottom : int) : Button {
        return Button(margin = Margin(centerx = -215, bottom = bottom), size = int2(430, 26), rich = true,
            param1 = int(size), onclick_event = "choose_size")
    }

    function init() {
        drop_grand_without_beer()
        let coins = "@I{image_id(Pack.general, 103, 18)}"
        let beer = "@I{image_id_resource_icon_int(int(Resource.beer))}"
        let broke = is_out_of_money()
        w.small_festival.text = "{loc(58, 31)} {festival_cost(FestivalType.small)} {coins}"
        w.small_festival.darkened = broke ? 1 : 0
        w.middle_festival.text = "{loc(58, 32)} {festival_cost(FestivalType.large)} {coins}"
        w.middle_festival.darkened = broke ? 1 : 0
        w.large_festival.text = "{loc(58, 32)} {festival_cost(FestivalType.grand)} {coins} {festival_beer()}  {beer}"
        w.large_festival.darkened = broke || short_of_beer() ? 1 : 0
        for (god in 0..GODS) {
            if (!god_known(god)) {
                w.element("god{god}").darkened = UI_GRAYSCALE
                w.element("god{god}").readonly = true
            } elif (festival().chosen_god >= GODS) {
                festival().chosen_god = god
            }
        }
        self.show_choice()
    }

    function show_choice() {
        let chosen = festival().chosen_god
        for (god in 0..GODS) {
            w.element("god{god}").selected = god == chosen && god_known(god)
        }
        w.title.text = "{loc("#hold_festival_to")} {loc("#" + to_lower(city_god_name(chosen)))}"
        w.festival_type.text = loc(58, 30 + festival().chosen_size)
    }

    function on_choose_god(param1 : int) {
        festival().chosen_god = param1
        self.show_choice()
    }

    function on_choose_size(param1 : int) {
        choose_festival(unsafe(reinterpret<FestivalType>(uint8(param1))))
        self.show_choice()
    }

    function on_button_ok() {
        if (!is_out_of_money()) {
            emit(event_player_schedule_festival(god = unsafe(reinterpret<God>(festival().chosen_god)),
                size = festival().chosen_size, theme = 0, cult = 0))
        }
        window_go_back()
    }

    function on_button_cancel() {
        window_go_back()
    }
}
