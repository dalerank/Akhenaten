module window_features

require window_base

let FEATURES_PER_PAGE = 14
let TAB_SLOTS = 18
let GODS_COUNT = 5

enum FeatureKind {
    option
    animals
    flotsam
    god
    resource
    language
}

struct Feature {
    kind : FeatureKind
    text : string
    name : string
    id : int
}

struct FeaturePage {
    title : string
    first : int
    features : array<Feature>
}

[window(kind=window)]
struct WindowFeatures : WindowBase {
    pages : array<FeaturePage>
    page : int
    rebuild : bool

    function config(var ui : WindowParams) {
        ui {
            pos = self.centered()
            defer_relayout = true
            default_font = Font.normal_black_on_light

            Background background_image {
                pack = Pack.unloaded
                id = 9
            }

            OuterPanel background { size = (48, 35) }

            Text title {
                pos = (0, 16)
                size = (px(48), 20)
                align = "center"
                font = Font.large_black_on_light
            }

            Text page_label {
                pos = (530, 433)
                size = (100, 20)
                align = "right"
                font = Font.normal_black_on_light
            }

            Button btn_prev {
                pos = (638, 428)
                size = (50, 25)
                text = "#features_prev_page"
            }

            Button btn_next {
                pos = (694, 428)
                size = (50, 25)
                text = "#features_next_page"
            }

            for (i in range(TAB_SLOTS)) {
                Button "btab{i}" {
                    pos = (16, 48 + i * 22)
                    size = (176, 20)
                    param1 = i
                    onclick_event = "select_tab"
                }
            }

            for (i in range(FEATURES_PER_PAGE)) {
                Checkbox "bfeature{i}" {
                    pos = (208, 72 + i * 25)
                    param1 = i
                    onclick_event = "toggle"
                }

                Label "tfeature{i}" {
                    pos = (240, 78 + i * 25)
                    size = (px(48) - 264, 20)
                    font = Font.normal_black_on_light
                }
            }

            Button btn_defaults {
                pos = (314, 468)
                size = (150, 30)
                text = "#TR_BUTTON_RESET_DEFAULTS"
            }

            Button btn_hotkeys {
                pos = (154, 468)
                size = (150, 30)
                text = "#TR_BUTTON_CONFIGURE_HOTKEYS"
            }

            Button btn_close {
                pos = (474, 468)
                size = (100, 30)
                text = "#TR_BUTTON_CANCEL"
            }

            Button btn_save {
                pos = (584, 468)
                size = (100, 30)
                text = "#TR_BUTTON_OK"
            }

            Button btn_display {
                pos = (179, 506)
                size = (200, 30)
                text = "#display_options_title"
            }

            Button btn_sound {
                pos = (389, 506)
                size = (200, 30)
                text = loc(46, 0)
            }
        }
    }

    function centered() : int2 {
        return int2(sw(-px(48)) / 2, sh(-px(35)) / 2)
    }

    function init() {
        self.build_pages()
        if (page >= length(pages)) {
            page = 0
        }
        rebuild = true
    }

    function draw_background() {
        w.pos = self.centered()
        w.title.text = pages[page].title
        if (rebuild) {
            rebuild = false
            self.show_page()
        }
    }

    function build_pages() {
        pages.clear()
        self.add_options()
        if (game_session_active()) {
            self.add_scenario()
            self.add_gods()
            self.add_resources()
        }
        self.add_languages()
    }

    function add_tab(title : string; features : array<Feature>) {
        let first = length(pages)
        for (feature, i in features, count()) {
            if (i % FEATURES_PER_PAGE == 0) {
                pages.emplace(FeaturePage(title = title, first = first))
            }
            pages[length(pages) - 1].features.push(feature)
        }
    }

    function add_options() {
        for (group in range(game_feature_groups_count())) {
            var features : array<Feature>
            for (i in range(game_feature_group_size(group))) {
                let name = game_feature_group_feature(group, i)
                if (!self.is_hidden(name)) {
                    features.push(Feature(kind = FeatureKind.option, text = game_feature_text(name), name = name))
                }
            }
            self.add_tab(game_feature_group_title(group), features)
        }
    }

    function is_hidden(name : string) : bool {
        return ((name == "gameopt_ironwill" && game_mission_options_locked())
            || (name == "gameopt_auto_update" && !updater_available()))
    }

    function add_scenario() {
        var features : array<Feature>
        features.push(Feature(kind = FeatureKind.animals, text = "#TR_CONFIG_ANIMALS"))
        features.push(Feature(kind = FeatureKind.flotsam, text = "#TR_CONFIG_FLOTSAM"))
        self.add_tab("#TR_CONFIG_HEADER_SCENARIO_CHANGES", features)
    }

    function add_gods() {
        var features : array<Feature>
        for (god in range(GODS_COUNT)) {
            features.push(Feature(kind = FeatureKind.god, id = god,
                text = "{loc("#features_god_enabled")} {city_god_name(god)}"))
        }
        self.add_tab("#TR_CONFIG_HEADER_GODS_CHANGES", features)
    }

    function add_resources() {
        var features : array<Feature>
        for (resource in int(Resource.grain)..int(Resource.deben)) {
            features.push(Feature(kind = FeatureKind.resource, id = resource,
                text = "{loc("#features_city_allow")} {city_resource_name(resource)}"))
        }
        self.add_tab("#TR_CONFIG_HEADER_RESOURCES", features)
    }

    function add_languages() {
        var features : array<Feature>
        for (i in range(game_languages_count())) {
            features.push(Feature(kind = FeatureKind.language, name = game_language_id(i),
                text = game_language_caption(i)))
        }
        self.add_tab("#TR_CONFIG_HEADER_LANGUAGES", features)
    }

    function is_on(feature : Feature) : bool {
        if (feature.kind == FeatureKind.option) {
            return feature_enabled(feature.name)
        } elif (feature.kind == FeatureKind.animals) {
            return mission().has_animals
        } elif (feature.kind == FeatureKind.flotsam) {
            return mission().flotsam_enabled
        } elif (feature.kind == FeatureKind.god) {
            return city_god_is_known(feature.id)
        } elif (feature.kind == FeatureKind.resource) {
            return city_resource_can_produce(feature.id)
        }
        return game_language_current() == feature.name
    }

    function switch_feature(feature : Feature) {
        let on = !self.is_on(feature)
        if (feature.kind == FeatureKind.option) {
            set_feature_enabled(feature.name, on)
        } elif (feature.kind == FeatureKind.animals) {
            mission().has_animals = on
        } elif (feature.kind == FeatureKind.flotsam) {
            mission().flotsam_enabled = on
        } elif (feature.kind == FeatureKind.god) {
            city_god_set_known(feature.id, on)
        } elif (feature.kind == FeatureKind.resource) {
            city_resource_set_produce(feature.id, on)
        } else {
            game_language_set_current(feature.name)
        }
    }

    function group_size() : int {
        var size = 0
        for (other in pages) {
            if (other.first == pages[page].first) {
                size++
            }
        }
        return size
    }

    function tab_page(index : int) : int {
        var tab = 0
        for (other, i in pages, count()) {
            if (other.first == i) {
                if (tab == index) {
                    return i
                }
                tab++
            }
        }
        return -1
    }

    function show_page() {
        let first = pages[page].first
        for (i in range(TAB_SLOTS)) {
            let target = self.tab_page(i)
            var tab & = unsafe(w.element("btab{i}"))
            tab.enabled = target >= 0
            tab.text = target >= 0 ? pages[target].title : ""
            tab.selected = target == first
        }

        let size = self.group_size()
        w.btn_prev.enabled = size > 1
        w.btn_next.enabled = size > 1
        w.page_label.text = size > 1 ? "{loc("#features_page")} {page - first + 1}/{size}" : ""

        let shown = length(pages[page].features)
        for (i in range(FEATURES_PER_PAGE)) {
            let used = i < shown
            w.element("bfeature{i}").enabled = used
            w.element("bfeature{i}").selected = used && self.is_on(pages[page].features[i])
            w.element("tfeature{i}").text = used ? pages[page].features[i].text : ""
            w.element("tfeature{i}").tooltip = used ? self.tooltip(pages[page].features[i]) : ""
        }
    }

    function tooltip(feature : Feature) : string {
        return feature.kind == FeatureKind.option ? game_feature_tooltip(feature.name) : ""
    }

    function on_toggle(param1 : int) {
        self.switch_feature(pages[page].features[param1])
        rebuild = true
    }

    function on_select_tab(param1 : int) {
        let target = self.tab_page(param1)
        if (target >= 0) {
            page = target
            rebuild = true
        }
    }

    function turn_page(step : int) {
        let first = pages[page].first
        let size = self.group_size()
        page = first + (page - first + step + size) % size
        rebuild = true
    }

    function on_btn_prev() {
        self.turn_page(-1)
    }

    function on_btn_next() {
        self.turn_page(1)
    }

    function on_btn_defaults() {
        rebuild = true
    }

    function on_btn_display() {
        emit(event_show_window(id = "display_options_window"))
    }

    function on_btn_sound() {
        emit(event_show_window(id = "sound_options_window"))
    }

    function on_btn_hotkeys() {
        emit(event_show_window(id = "window_hotkey_config"))
    }

    function on_btn_close() {
        window_go_back()
    }

    function on_btn_save() {
        window_go_back()
    }
}
