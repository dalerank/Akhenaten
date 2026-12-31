module window_base

require engine_natives public
require game/script_events public
require elements public

struct WindowBase {
    w : Window?

    function config(var ui : WindowParams) {
    }
}

function window_object(name : string; t : type<auto(TT)>) : TT -const? {
    return unsafe(reinterpret<TT -const?>(window_object(name, typeinfo struct_name(type<TT>))))
}

function as_resource(value : int) : Resource {
    return unsafe(reinterpret<Resource>(value))
}

function available_goods() : array<int> {
    var goods : array<int>
    for (good in int(Resource.grain)..int(Resource.deben)) {
        if (resource_available(as_resource(good))) {
            goods.push(good)
        }
    }
    return <- goods
}

function px(blocks : int) : int {
    return blocks * 16
}

function sw(offset : int) : int {
    return game_screen_width() + offset
}

function sh(offset : int) : int {
    return game_screen_height() + offset
}

function month_text(month : int) : string {
    let names = fixed_array("jan", "feb", "mar", "apr", "may", "jun", "jul", "aug", "sep", "oct", "nov", "dec")
    return loc("#month_{names[month >= 0 && month < 12 ? month : 0]}")
}

function by_share(pct : int; values : auto(T)[]) : T {
    let count = length(values)
    return values[clamp(pct * count / 100, 0, count - 1)]
}
