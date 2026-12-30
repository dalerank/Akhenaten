module population_graphs

require advisor_window public
require math

let GRAPH_AREA = int2(395, 195)
let GRAPH_LABEL_WIDTH = 60
let AXIS_HEIGHT = 177
let PREVIEW_HEIGHT = 45
let PREVIEW_WIDTH = 96

struct GraphScale {
    top : int
    shift : int
}

struct GraphColumn {
    x : int
    width : int
}

function graph_scale(highest : int) : GraphScale {
    var top = 100
    var shift = -1
    for (limit in fixed_array(200, 400, 800, 1500, 3000, 6000, 12000, 25000, 50000)) {
        if (highest <= top) {
            break
        }
        top = limit
        shift++
    }
    return GraphScale(top = top, shift = shift)
}

function highest_of(values : array<int>) : int {
    var highest = 0
    for (value in values) {
        highest = max(highest, value)
    }
    return highest
}

function graph_column(index, count, width : int) : GraphColumn {
    let left = index * width / count
    return GraphColumn(x = left, width = max(1, (index + 1) * width / count - left))
}

function draw_graph_label(text : string; pos : int2) {
    draw_centered(text, pos, Font.small_plain, GRAPH_LABEL_WIDTH)
}

function draw_value_axis(pos : int2; scale : GraphScale) {
    let left = pos - int2(57, 0)
    draw_graph_label("{scale.top}", left)
    draw_graph_label("{scale.top / 2}", left + int2(0, AXIS_HEIGHT / 2))
    draw_graph_label("0", left + int2(0, AXIS_HEIGHT))
}

function draw_index_axis(pos : int2; marks, step : int) {
    for (i in 0..marks + 1) {
        draw_graph_label("{i * step}", pos + int2(8 - 30 + i * (GRAPH_AREA.x - 16) / marks, 212))
    }
}

function bar_height(value : int; scale : GraphScale) : int {
    return min(AXIS_HEIGHT, scale.shift < 0 ? 2 * value : value >> scale.shift)
}

function draw_bars(pos : int2; values : array<int>; scale : GraphScale; padding : int = 8) {
    ui_set_clip_rectangle(pos, GRAPH_AREA)
    for (value, i in values, count()) {
        let height = bar_height(value, scale)
        if (height > 0) {
            let column = graph_column(i, length(values), GRAPH_AREA.x - 2 * padding)
            ui_fill_rect(pos + int2(padding + column.x - 5, AXIS_HEIGHT - height + 20), int2(column.width, height),
                COLOR_RED)
        }
    }
    ui_reset_clip_rectangle()
}

function draw_preview(pos : int2; values : array<int>) {
    let scale = graph_scale(highest_of(values))
    let highest = highest_of(values) >> (scale.shift + 2)
    for (value, i in values, count()) {
        let scaled = value >> (scale.shift + 2)
        if (scaled > 0) {
            let column = graph_column(i, length(values), PREVIEW_WIDTH)
            let height = max(1, scaled * PREVIEW_HEIGHT / highest)
            ui_fill_rect(pos + int2(4 + column.x, PREVIEW_HEIGHT - height + 4), int2(column.width, height), COLOR_RED)
        }
    }
}

function draw_census_preview(pos : int2; values : array<int>) {
    let shift = graph_scale(highest_of(values)).shift + 2
    for (value, i in values, count()) {
        let height = value >> shift
        if (height > 0) {
            ui_fill_rect(pos + int2(4 + i, 50 - height), int2(1, height), COLOR_RED)
        }
    }
}
