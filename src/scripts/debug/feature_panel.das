module feature_panel

require engine_natives
require game/debug/text_filter

let TYPE_BOOL = "setting_bool"
let TYPE_STRING = "setting_string"
let TYPE_FLOAT = "setting_float"
let TYPE_POINT = "setting_vec2i"

function type_of(name : string) : string {
    return game_feature_type_name(game_feature_type(name))
}

function shows_feature(filter : TextFilter; name : string) : bool {
    return filter.matches(name) || filter.matches(game_feature_text(name))
}

function features_of_type(kind : string; filter : TextFilter = TextFilter()) : array<string> {
    var names : array<string>
    for (i in range(game_features_count())) {
        let name = game_feature_name(i)
        if (type_of(name) == kind && filter.shows_feature(name)) {
            names.push(name)
        }
    }
    return <- names
}

function filtered_features(filter : TextFilter) : array<string> {
    var names : array<string>
    for (i in range(game_features_count())) {
        let name = game_feature_name(i)
        if (filter.shows_feature(name)) {
            names.push(name)
        }
    }
    return <- names
}

function count_rows() {
    let floats = length(features_of_type(TYPE_FLOAT))
    let points = length(features_of_type(TYPE_POINT))
    imgui_begin_table("GameFeatures")
    show_row("total_features", game_features_count())
    show_row("bool_features", length(features_of_type(TYPE_BOOL)))
    show_row("string_features", length(features_of_type(TYPE_STRING)))
    if (floats > 0) {
        show_row("float_features", floats)
    }
    if (points > 0) {
        show_row("vec2i_features", points)
    }
    imgui_end_table()
}

function feature_rows(name : string) {
    if (!imgui_tree_node(name)) {
        return
    }
    let kind = type_of(name)
    imgui_begin_table(name)
    show_row("name", name)
    if (!empty(game_feature_text(name))) {
        show_row("text", game_feature_text(name))
    }
    show_row("default", game_feature_default(name))
    if (kind == TYPE_BOOL) {
        debug_feature_bool(name, "current_value")
    } elif (kind == TYPE_STRING) {
        show_row("current_value", game_option_text(name))
    }
    show_row("type", kind)
    imgui_end_table()
    imgui_tree_pop()
}

function features_panel() {
    if (!imgui_tree_node("Game Features")) {
        return
    }
    var filter = text_filter("##filter")
    filter.draw()
    count_rows()
    let flags <- features_of_type(TYPE_BOOL, filter)
    let texts <- features_of_type(TYPE_STRING, filter)
    let shown <- filtered_features(filter)
    if (imgui_tree_node("Bool Features", "Bool Features ({length(flags)})")) {
        imgui_begin_table("BoolFeatures")
        for (name in flags) {
            debug_feature_bool(name, "")
        }
        imgui_end_table()
        imgui_tree_pop()
    }
    if (imgui_tree_node("String Features", "String Features ({length(texts)})")) {
        imgui_begin_table("StringFeatures")
        for (name in texts) {
            show_row(name, game_option_text(name))
        }
        imgui_end_table()
        imgui_tree_pop()
    }
    if (imgui_tree_node("All Features (Detailed)", "All Features (Detailed) ({length(shown)})")) {
        for (name in shown) {
            feature_rows(name)
        }
        imgui_tree_pop()
    }
    imgui_tree_pop()
}
