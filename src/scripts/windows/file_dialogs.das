module file_dialogs

require window_base
require strings

let ERROR_FLASH_MS = 500
let TEXT_GROUP = 43
let TEXT_NO_FILE = 2
let TEXT_NOT_LOADED = 7

function without_extension(name, extension : string) : string {
    let suffix = ".{extension}"
    if (length(name) > length(suffix) && to_lower(name).ends_with(to_lower(suffix))) {
        return slice(name, 0, length(name) - length(suffix))
    }
    return name
}

function savegame_name(name : string) : string {
    return without_extension(without_extension(name, "sav"), "svx")
}

function bare_file_name(path : string) : string {
    let folder = max(rfind(path, "/"), rfind(path, "\\"))
    let name = slice(path, folder + 1)
    let dot = find(name, ".")
    return dot >= 0 ? slice(name, 0, dot) : name
}

function savegame_folder() : string {
    return "Save/{dynasty_name()}/"
}

function in_folder(path, folder, default_folder : string) : string {
    let head = to_lower(slice(path, 0, min(length(path), length(folder) + 1)))
    return head == "{folder}/" || head == "{folder}\\" ? path : "{default_folder}{path}"
}

function savegame_to_load(path : string) : string {
    let name = path.ends_with(".") ? slice(path, 0, length(path) - 1) : path
    let lower = to_lower(name)
    return lower.ends_with(".svx") || lower.ends_with(".sav") ? name : "{name}.svx"
}

struct FileDialog : WindowBase {
    chosen : string
    shown : string
    flash_start : int
    flash_title : int

    function add_dialog(var ui : WindowParams; folder, extension : string) {
        ui {
            pos = (sw(-px(24)) / 2, sh(-px(21)) / 2)
            draw_underlying = true

            OuterPanel background { size = (24, 21) }

            Text title {
                pos = (0, 14)
                size = (px(24), 22)
                align = "center"
                font = Font.large_black_on_light
            }

            Input filename {
                pos = (16, 44)
                size = (20, 2)
                max_length = 63
                oninput_event = "filename_input"
                onaccept_event = "ok"
            }

            ScrollableList files {
                pos = (16, 76)
                size = (20, 13)
                view_items = 12
                use_file_finder = true
                files_dir = folder
                file_ext = extension
                draw_scrollbar_always = true
                onclick_event = "select_file"
                ondoubleclick_event = "double_click_file"
            }

            Text hint {
                margin = Margin(centerx = -80, bottom = -35)
                align = "center"
                font = Font.normal_black_on_light
                text = loc(TEXT_GROUP, 5)
            }

            OkButton btn_ok {
                margin = Margin(centerx = 0, bottom = -40)
                onclick_event = "ok"
            }

            CancelButton btn_cancel {
                margin = Margin(centerx = 50, bottom = -40)
                onclick_event = "go_back"
            }
        }
    }

    function plain_name(name : string) : string {
        return name
    }

    function commit() {
    }

    function choose(name : string) {
        chosen = clone_string(self.plain_name(name))
        flash_start = 0
    }

    function open_with(name : string) {
        chosen = clone_string(name)
        shown = clone_string(name)
        flash_start = 0
        w.filename.value = name
    }

    function select_initial() {
        if (!empty(chosen)) {
            w.files.select_item(chosen)
            w.files.scroll_to_selected()
        }
    }

    function source_name() : string {
        let selected = w.files.selected_item(1)
        let typed = trim(w.filename.value)
        let typed_name = self.plain_name(typed)
        let selected_name = self.plain_name(selected)
        if (!empty(typed_name) && !empty(selected_name) && typed_name != selected_name) {
            return typed
        }
        return !empty(selected) ? selected : !empty(typed) ? typed : chosen
    }

    function flash(title : int) {
        flash_title = title
        flash_start = game_time_millis()
    }

    function flashing() : bool {
        return flash_start != 0 && game_time_millis() - flash_start < ERROR_FLASH_MS
    }

    function draw() {
        if (chosen != shown) {
            w.filename.value = chosen
            shown = clone_string(chosen)
        }
    }

    function on_filename_input(value : string) {
        self.choose(value)
    }

    function on_select_file(text : string) {
        self.choose(text)
    }

    function on_double_click_file(text : string) {
        self.choose(text)
        self.commit()
    }

    function on_ok() {
        self.commit()
    }

    function on_go_back() {
        window_go_back()
    }
}

struct LoadDialog : FileDialog {
    function load_file(name : string) : int {
        return 0
    }

    function commit() {
        let selected = w.files.selected_item(1)
        let source = !empty(selected) ? selected : chosen
        if (empty(source)) {
            return
        }
        chosen = clone_string(self.plain_name(source))
        let error = self.load_file(source)
        if (error != 0) {
            self.flash(error)
        }
    }

    function show_title(text_id : int) {
        w.title.text = loc(TEXT_GROUP, self.flashing() ? flash_title : text_id)
    }
}

[window(kind=window)]
struct FileDialogSave : FileDialog {
    function config(var ui : WindowParams) {
        self.add_dialog(ui, "Save/", "svx")
    }

    function plain_name(name : string) : string {
        return without_extension(name, "svx")
    }

    function init() {
        w.title.text = loc(TEXT_GROUP, 0)
        w.files.change_file_path(savegame_folder(), "svx")
        let last = game_get_last_loaded_file(FILE_SAVED_GAME)
        self.open_with(!empty(last) ? last : "savegame")
        w.files.refresh_files()
    }

    function commit() {
        let source = self.source_name()
        if (empty(source)) {
            return
        }
        if (game_option("gameopt_ironwill") != 0.) {
            city_show_warning("#ironwill_save_blocked")
            ui_window_city_show()
            return
        }
        let name = self.plain_name(source)
        game_write_savegame("{name}.svx")
        ui_window_city_show()
        set_last_loaded_utf8(FILE_SAVED_GAME, name)
    }
}

[window(kind=window)]
struct FileDialogLoad : LoadDialog {
    function config(var ui : WindowParams) {
        ui {
            self.add_dialog(ui, "Save/", "folders")
            allow_rmb_goback = true
        }
    }

    function plain_name(name : string) : string {
        return savegame_name(name)
    }

    function init() {
        log_marker("window_show:file_dialog_load")
        w.files.change_file_path(savegame_folder(), "sav")
        w.files.append_files(savegame_folder(), "svx")
        w.files.prioritize_files("autosave")
        self.open_with(self.last_save())
        self.select_initial()
    }

    function last_save() : string {
        let last = bare_file_name(game_get_last_loaded_file(FILE_SAVED_GAME))
        if (!empty(last)) {
            return last
        }
        let loaded = game_session_last_loaded_kind() == SESSION_SAVE ? game_session_last_loaded_mission() : ""
        return bare_file_name(!empty(loaded) ? loaded : game_option_text("gameopt_last_save_filename"))
    }

    function load_file(name : string) : int {
        let path = in_folder(name, "save", savegame_folder())
        if (!game_file_exists(path)) {
            return TEXT_NO_FILE
        }
        if (!game_load_savegame(savegame_to_load(path))) {
            return TEXT_NOT_LOADED
        }
        ui_window_city_show()
        set_last_loaded_utf8(FILE_SAVED_GAME, savegame_name(name))
        return 0
    }

    function draw() {
        super.draw()
        self.show_title(1)
    }
}

[window(kind=window)]
struct FileDialogDelete : FileDialog {
    function config(var ui : WindowParams) {
        ui {
            self.add_dialog(ui, "Save/", "folders")
            allow_rmb_goback = true
        }
    }

    function plain_name(name : string) : string {
        return savegame_name(name)
    }

    function init() {
        w.title.text = loc(TEXT_GROUP, 304)
        self.list_saves()
        let last = savegame_name(game_get_last_loaded_file(FILE_SAVED_GAME))
        self.open_with(!empty(last) ? last : "savegame")
    }

    function list_saves() {
        w.files.change_file_path(savegame_folder(), "sav")
        w.files.append_files(savegame_folder(), "svx")
    }

    function delete_save(name : string) : bool {
        for (extension in fixed_array("sav", "svx")) {
            let file = "{name}.{extension}"
            if (!empty(name) && game_file_exists("{savegame_folder()}{file}")) {
                return game_delete_savegame(file)
            }
        }
        return false
    }

    function commit() {
        let name = savegame_name(self.source_name())
        if (!self.delete_save(name)) {
            self.flash(0)
            return
        }
        set_last_loaded_utf8(FILE_SAVED_GAME, name)
        self.list_saves()
    }

    function on_double_click_file(text : string) {
    }

    function draw() {
        super.draw()
        w.title.pos = int2(0, self.flashing() ? 2 : 14)
    }
}

[window(kind=window)]
struct FileDialogLoadScenario : LoadDialog {
    function config(var ui : WindowParams) {
        ui {
            self.add_dialog(ui, "Maps/", "map")
            allow_rmb_goback = true
        }
    }

    function plain_name(name : string) : string {
        return without_extension(name, "map")
    }

    function init() {
        w.files.change_file_path("Maps/", "map")
        let last = bare_file_name(game_get_last_loaded_file(FILE_SCENARIO))
        let loaded = game_session_last_loaded_kind() == SESSION_CUSTOM_MAP ? game_session_last_loaded_mission() : ""
        self.open_with(!empty(last) ? last : bare_file_name(loaded))
        self.select_initial()
    }

    function load_file(name : string) : int {
        let path = in_folder(name, "maps", "Maps/")
        if (!game_file_exists(path)) {
            return TEXT_NO_FILE
        }
        if (!game_editor_load_scenario(path)) {
            return TEXT_NOT_LOADED
        }
        window_show_by_id("window_editor_map")
        set_last_loaded_utf8(FILE_SCENARIO, self.plain_name(name))
        return 0
    }

    function draw() {
        super.draw()
        self.show_title(4)
    }
}

[window(kind=window)]
struct FileDialogSaveScenario : FileDialog {
    function config(var ui : WindowParams) {
        self.add_dialog(ui, "Maps/", "map")
    }

    function plain_name(name : string) : string {
        return without_extension(name, "map")
    }

    function init() {
        w.title.text = loc(TEXT_GROUP, 3)
        w.files.change_file_path("Maps/", "map")
        let last = game_get_last_loaded_file(FILE_SCENARIO)
        self.open_with(!empty(last) ? last : "scenario")
        w.files.refresh_files()
    }

    function commit() {
        let source = self.source_name()
        if (empty(source)) {
            return
        }
        let name = self.plain_name(source)
        game_editor_write_scenario("Maps/{name}.map")
        window_show_by_id("window_editor_map")
        set_last_loaded_utf8(FILE_SCENARIO, name)
    }
}
