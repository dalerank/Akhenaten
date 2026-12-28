#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building.h"
#include "building/building_storage.h"
#include "city/city_kingdome_relations.h"
#include "das/das_types.h"
#include "game/game_config.h"
#include "graphics/elements/ui.h"
#include "graphics/window.h"
#include "input/cursor_look.h"
#include "sound/sound_music.h"
#include "sound/sound_speech.h"

MAKE_TYPE_FACTORY(UiElement, ui::element);

DAS_BASE_BIND_ENUM_FACTORY(e_cursor_look, "CursorLook")
DAS_BASE_BIND_ENUM_CAST(e_cursor_look, "CursorLook")
DAS_BASE_BIND_ENUM_FACTORY(e_font, "Font")
DAS_BASE_BIND_ENUM_CAST(e_font, "Font")
DAS_BASE_BIND_ENUM_FACTORY(e_storage_state, "StorageState")
DAS_BASE_BIND_ENUM_CAST(e_storage_state, "StorageState")

namespace {

    struct das_controls_bindings {
        static ui::escrollable_list* list(ui::element& e) { return e.dcast_scrollable_list(); }

        static char* copy(const xstring& text, das::Context* ctx, das::LineInfoArg* at) {
            return text.empty() ? nullptr : ctx->allocateString(text.c_str(), (uint32_t)strlen(text.c_str()), at);
        }

        static void clear_items(ui::element& e) {
            if (ui::escrollable_list* items = list(e)) {
                items->clear();
            }
        }
        static void add_item(ui::element& e, const char* text, int32_t value) {
            if (ui::escrollable_list* items = list(e)) {
                items->add_item(text ? text : "", (uintptr_t)value);
            }
        }
        static void select_item(ui::element& e, const char* text) {
            if (ui::escrollable_list* items = list(e)) {
                items->select_item(text ? text : "");
            }
        }
        static void select_index(ui::element& e, int32_t index) {
            if (ui::escrollable_list* items = list(e)) {
                items->select_entry(index);
            }
        }
        static void scroll_to_selected(ui::element& e) {
            if (ui::escrollable_list* items = list(e)) {
                items->scroll_to_selected();
            }
        }
        static char* selected_item(ui::element& e, int32_t syntax, das::Context* ctx, das::LineInfoArg* at) {
            const ui::escrollable_list* items = list(e);
            return items ? copy(items->selected_entry_text(syntax), ctx, at) : nullptr;
        }
        static void refresh_files(ui::element& e) {
            if (ui::escrollable_list* items = list(e)) {
                items->refresh_file_finder();
            }
        }
        static void use_file_finder(ui::element& e, bool use) {
            if (ui::escrollable_list* items = list(e)) {
                items->set_use_file_finder(use);
            }
        }
        static void change_file_path(ui::element& e, const char* folder, const char* extension) {
            if (ui::escrollable_list* items = list(e)) {
                items->change_file_path(xstring(folder ? folder : ""), xstring(extension ? extension : ""));
            }
        }
        static void append_files(ui::element& e, const char* folder, const char* extension) {
            if (ui::escrollable_list* items = list(e)) {
                items->append_files_with_extension(folder ? folder : "", extension ? extension : "");
            }
        }
        static void prioritize_files(ui::element& e, const char* prefix) {
            if (ui::escrollable_list* items = list(e)) {
                items->prioritize_files_prefix(prefix ? prefix : "");
            }
        }
        static int32_t items_count(const ui::element& e) {
            const ui::escrollable_list* items = list(const_cast<ui::element&>(e));
            return items ? items->items_count() : 0;
        }
        static int32_t view_items(const ui::element& e) {
            const ui::escrollable_list* items = list(const_cast<ui::element&>(e));
            return items ? items->view_items() : 0;
        }
        static void set_view_items(ui::element& e, int32_t count) {
            if (ui::escrollable_list* items = list(e)) {
                items->view_items(count);
            }
        }

        static generic_button button(const char* text, das::int2 pos, das::int2 size, e_font font, int32_t flags,
          const char* tooltip) {
            const bool underlying = window_manager().underlying_windows_redrawing > 0;
            generic_button btn = ui::button(text ? text : "", {pos.x, pos.y}, {size.x, size.y}, fonts_vec{font, font},
              flags | (underlying ? UiFlags_Readonly : UiFlags_None));
            if (tooltip && *tooltip && btn.hovered) {
                ui::set_tooltip(tooltip);
            }
            return btn;
        }
        static bool button_clicked(const char* text, das::int2 pos, das::int2 size, e_font font, int32_t flags,
          const char* tooltip) {
            generic_button btn = button(text, pos, size, font, flags, tooltip);
            return window_manager().underlying_windows_redrawing == 0 && btn.clicked();
        }

        static const storage_t* storage(const building& b) {
            const building_storage* store = const_cast<building&>(b).dcast_storage();
            return store ? store->storage() : nullptr;
        }
        static e_storage_state storage_state(const building& b, int32_t resource) {
            const storage_t* s = storage(b);
            return s ? (e_storage_state)s->resource_state[resource] : STORAGE_STATE_ACCEPT;
        }
        static int32_t storage_max_accept(const building& b, int32_t resource) {
            const storage_t* s = storage(b);
            return s ? s->resource_max_accept[resource] : 0;
        }
        static int32_t storage_max_get(const building& b, int32_t resource) {
            const storage_t* s = storage(b);
            return s ? s->resource_max_get[resource] : 0;
        }
        static bool storage_empties_all(const building& b) {
            const building_storage* store = const_cast<building&>(b).dcast_storage();
            return store && store->is_empty_all();
        }

        static game_features::game_feature* feature(const char* name) {
            return game_features::find(xstring(name ? name : ""));
        }
        static void music_update() { sound_music().update(true); }
        static void music_stop() { sound_music().stop(); }
        static void speech_stop() { sound_speech().stop(); }

        static float option_value(const char* name) {
            const game_features::game_feature* option = feature(name);
            return option ? option->to_float() : 0.f;
        }
        static void set_option_value(const char* name, float value) {
            if (game_features::game_feature* option = feature(name)) {
                option->set(value);
            }
        }
        static void set_option(const char* name, bool value) {
            if (game_features::game_feature* option = feature(name)) {
                option->set(value);
            }
        }
    };

} // namespace

namespace das {

    template <typename FuncT, FuncT fn>
    static void add_control(Module& module, ModuleLibrary& lib, const char* name,
      std::initializer_list<const char*> args, SideEffects effects) {
        addExtern<FuncT, fn>(module, lib, name, effects, name)->args(args);
    }

} // namespace das

void das_bind_controls(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_controls_bindings;
    const auto read = SideEffects::accessExternal;
    const auto write = SideEffects::modifyArgumentAndExternal;
    const auto action = SideEffects::worstDefault;

    addConstant(module, "UI_DARKENED", (int32_t)UiFlags_Darkened);
    addConstant(module, "UI_GRAYSCALE", (int32_t)UiFlags_Grayscale);
    addConstant(module, "UI_ALIGN_Y_CENTERED", (int32_t)UiFlags_AlignYCentered);
    addConstant(module, "UI_ALIGN_CENTERED", (int32_t)UiFlags_AlignCentered);
    addConstant(module, "UI_NO_BODY", (int32_t)UiFlags_NoBody);
    addConstant(module, "UI_NO_BORDER", (int32_t)UiFlags_NoBorder);
    addConstant(module, "UI_THIN_BORDER", (int32_t)UiFlags_ThinBorder);
    addConstant(module, "UI_READONLY", (int32_t)UiFlags_Readonly);
    addConstant(module, "UI_SELECTED", (int32_t)UiFlags_Selected);
    addConstant(module, "UI_RICH", (int32_t)UiFlags_Rich);
    addConstant(module, "COLOR_FONT_RED", (uint32_t)COLOR_FONT_RED);
    addConstant(module, "COLOR_BLACK", (uint32_t)COLOR_BLACK);
    addConstant(module, "COLOR_RED", (uint32_t)COLOR_RED);
    addConstant(module, "COLOR_FONT_PLAIN", (uint32_t)COLOR_FONT_PLAIN);
    addConstant(module, "COLOR_FONT_SHADOW", (uint32_t)COLOR_FONT_SHADOW);

    add_control<DAS_BIND_FUN(B::clear_items)>(module, lib, "clear_items", {"e"}, write);
    add_control<DAS_BIND_FUN(B::add_item)>(module, lib, "add_item", {"e", "text", "value"}, write);
    add_control<DAS_BIND_FUN(B::select_item)>(module, lib, "select_item", {"e", "text"}, write);
    add_control<DAS_BIND_FUN(B::select_index)>(module, lib, "select_index", {"e", "index"}, write);
    add_control<DAS_BIND_FUN(B::scroll_to_selected)>(module, lib, "scroll_to_selected", {"e"}, write);
    add_control<DAS_BIND_FUN(B::selected_item)>(module, lib, "selected_item", {"e", "syntax", "context", "at"}, read);
    add_control<DAS_BIND_FUN(B::refresh_files)>(module, lib, "refresh_files", {"e"}, write);
    add_control<DAS_BIND_FUN(B::use_file_finder)>(module, lib, "use_file_finder", {"e", "use"}, write);
    add_control<DAS_BIND_FUN(B::change_file_path)>(module, lib, "change_file_path", {"e", "folder", "extension"},
      write);
    add_control<DAS_BIND_FUN(B::append_files)>(module, lib, "append_files", {"e", "folder", "extension"}, write);
    add_control<DAS_BIND_FUN(B::prioritize_files)>(module, lib, "prioritize_files", {"e", "prefix"}, write);
    add_control<DAS_BIND_FUN(B::items_count)>(module, lib, ".`items_count", {"e"}, read);
    add_control<DAS_BIND_FUN(B::view_items)>(module, lib, ".`view_items", {"e"}, read);
    add_control<DAS_BIND_FUN(B::set_view_items)>(module, lib, ".`view_items`clone", {"e", "value"}, write);

    add_control<DAS_BIND_FUN(B::button_clicked)>(module, lib, "ui_button_clicked",
      {"text", "pos", "size", "font", "flags", "tooltip"}, action);
    add_control<DAS_BIND_FUN(ui::window_cursor)>(module, lib, "ui_cursor", {"look"}, action);

    add_control<DAS_BIND_FUN(B::storage_state)>(module, lib, "storage_state", {"b", "resource"}, read);
    add_control<DAS_BIND_FUN(B::storage_max_accept)>(module, lib, "storage_max_accept", {"b", "resource"}, read);
    add_control<DAS_BIND_FUN(B::storage_max_get)>(module, lib, "storage_max_get", {"b", "resource"}, read);
    add_control<DAS_BIND_FUN(B::storage_empties_all)>(module, lib, ".`empties_all", {"b"}, read);

    add_control<DAS_BIND_FUN(B::music_update)>(module, lib, "music_update", {}, action);
    add_control<DAS_BIND_FUN(B::music_stop)>(module, lib, "music_stop", {}, action);
    add_control<DAS_BIND_FUN(B::speech_stop)>(module, lib, "speech_stop", {}, action);
    add_control<DAS_BIND_FUN(B::option_value)>(module, lib, "game_option", {"name"}, read);
    add_control<DAS_BIND_FUN(B::set_option_value)>(module, lib, "set_game_option", {"name", "value"}, action);
    add_control<DAS_BIND_FUN(B::set_option)>(module, lib, "set_game_feature", {"name", "value"}, action);
}
