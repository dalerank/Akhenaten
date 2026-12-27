module config_values

typedef ByDifficulty = tuple<int; int; int; int; int>

function operator = (var to : int_dcy; value : ByDifficulty) {
    to.set(value._0, value._1, value._2, value._3, value._4)
}

function operator = (var to : int8_dcy; value : ByDifficulty) {
    to.set(value._0, value._1, value._2, value._3, value._4)
}

function operator = (var to : int16_dcy; value : ByDifficulty) {
    to.set(value._0, value._1, value._2, value._3, value._4)
}

function operator = (var to : pick_limits; value : int4) {
    to.set(value.x, value.y, value.z, value.w)
}

function operator = (var to : vec2i_list_8; points : array<tuple<int; int>>) {
    to = [for (point in points); int2(point._0, point._1)]
}
