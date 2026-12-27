module house

require building_base public
require building_config public

function every(var list : int8_dcy; value : int) {
    list.set(value, value, value, value, value)
}

function every(var list : int16_dcy; value : int) {
    list.set(value, value, value, value, value)
}

struct House : BuildingBase {
    function house_config(var p : building_static_params) {
        p {
            building_size = 1
            labor_category = LaborCategory.house
            info_sound = "Wavs/housing_r.wav"

            flags { is_house = true }

            animations {
                Anim minimap { pack = Pack.general; id = 148 }
            }

            house_params {
                model {
                    devolve_delay.every(2)
                    entertainment_juggler_divider.every(50)
                    entertainment_musician_divider.every(40)
                    entertainment_dancer_divider.every(30)
                    entertainment_senet_divider.every(25)
                    days_without_food_devolve_threshold.every(3)
                }
            }
        }
    }

    function plot_art(var p : building_static_params; id : int; first : int) {
        p {
            animations {
                Anim house { pack = Pack.general; id = id; offset = first }
            }

            house_params {
                variants {
                    Anim _1 { pack = Pack.general; id = id; offset = first }
                    Anim _2 { pack = Pack.general; id = id; offset = first + 1 }
                }
                variants_merged {
                    Anim _1 { pack = Pack.general; id = id; offset = 4 + first / 2 }
                }
            }
        }
    }

    function villa_art(var p : building_static_params; id : int; offset : int) {
        p {
            animations {
                Anim house { pack = Pack.general; id = id; offset = offset }
            }

            house_params {
                variants {
                    Anim _1 { pack = Pack.general; id = id; offset = offset }
                }
            }
        }
    }

    function food_per_type() : int {
        let food_types = b.house_model().food_types.get()
        let pct = adjust_food_consumption(b.house_model().food_consumption_percentage.get())
        var amount = pct * b.house_population / 100
        if (food_types > 1) {
            amount /= food_types
        }
        if (amount > 0) {
            amount = amount * bast_food_consumption_pct() / 100
        }
        return amount > 0 ? max(amount / 2, 1) : amount
    }

    function consume_food_weekly() {
        let amount = self.food_per_type()
        b.house_num_foods = 0
        if (kingdom_supplies_grain()) {
            b.set_house_food(0, amount)
            note_consumed(Resource.grain, amount)
            b.house_num_foods = 1
            return
        }
        let food_types = b.house_model().food_types.get()
        if (food_types > 0) {
            self.eat_foods(food_types, amount)
        }
    }

    function eat_foods(food_types : int; amount : int) {
        var eaten : bool[4]
        var wanted = amount * food_types
        for (_pass in range(2)) {
            for (slot in range(4)) {
                if (b.house_num_foods >= food_types && !eaten[slot]) {
                    continue
                }
                let stored = b.house_food(slot)
                let portion = min(stored, amount)
                if (portion <= 0) {
                    continue
                }
                wanted -= portion
                b.set_house_food(slot, stored - portion)
                note_consumed(allowed_food(slot), portion)
                if (!eaten[slot]) {
                    eaten[slot] = true
                    b.house_num_foods = b.house_num_foods + 1
                }
            }
            if (wanted <= 0) {
                break
            }
        }
    }
}
