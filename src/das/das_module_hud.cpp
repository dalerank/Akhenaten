#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "city/city_floods.h"
#include "das/das_types.h"
#include "das/das_windows.h"
#include "editor/tool.h"
#include "game/ai_governor.h"
#include "graphics/elements/ui.h"
#include "graphics/render_device.h"
#include "graphics/screenshot.h"
#include "graphics/view/view.h"
#include "input/scroll.h"
#include "input/touch.h"
#include "core/script_native.h"
#include "core/script_struct.h"
#include "scenario/scenario.h"
#include "sound/sound_city.h"
#include "sound/sound_music.h"
#include "widget/map_editor.h"
#include "widget/sidebar/editor.h"
#include "widget/widget_city.h"
#include "window/select_list.h"
#include "window/window_city.h"


MAKE_TYPE_FACTORY(Window, ui::widget);

namespace {

    struct das_hud_bindings {
        static das::int2 to_das(vec2i v) { return {v.x, v.y}; }
        static das::int2 to_das(tile2i t) { return {t.x(), t.y()}; }

        static void fire(ui::widget& w, const char* event) {
            if (w.script && event) {
                das_windows().event(*w.script, w, event, {});
            }
        }

        struct list_choice {
            ui::widget* window;
            xstring event;
        };
        static inline list_choice choice;

        static void pick_from_list(ui::widget& w, das::int2 pos, int32_t group, int32_t count, const char* event) {
            choice = {&w, event ? event : ""};
            window_select_list_show(pos.x, pos.y, group, count, [](int value) {
                if (choice.window && choice.window->script) {
                    das_windows().event(*choice.window->script, *choice.window, choice.event,
                      {{"value", (int32_t)value}});
                }
            });
        }

        static void hud_layer(const char* name, das::int2 pos, das::int2 size, const das::TBlock<void>& draw,
          das::Context* context, das::LineInfoArg* at) {
            ui::hud_scope hud(name ? name : "", {pos.x, pos.y}, {size.x, size.y});
            das::das_invoke<void>::invoke(context, at, draw);
        }
        static void clear_screen() { g_render.clear_screen(); }
        static bool editor_tool_is_active() { return editor_tool().is_active(); }

        static das::int4 camera_view_rect() {
            const viewport_t& view = camera();
            return {view.offset.x, view.offset.y, view.size_pixels.x, view.size_pixels.y};
        }
        static das::int2 camera_position() { return to_das(camera().camera_position); }
        static das::int2 camera_view_center() { return to_das(camera().view_center); }
        static das::int2 camera_tile() { return to_das(camera().tile_internal); }
        static das::int2 camera_snap_to_tile(das::int2 pixel, das::int2 dir) {
            return to_das(viewport_t::snap_to_tile({pixel.x, pixel.y}, {dir.x, dir.y}));
        }
        static void scroll_camera(das::int2 delta) { camera().scroll(delta.x, delta.y); }
        static das::int2 city_scroll_delta(bool& tile_step) {
            const scroll_intent intent = scroll_state().intent(scroll_t::type::city);
            tile_step = intent.tile_step;
            return to_das(intent.delta);
        }
        static void scroll_set_margins(das::int2 pos, das::int2 size) {
            scroll_state().set_custom_margins({pos.x, pos.y}, {size.x, size.y});
        }
        static void scroll_restore_margins() { scroll_state().restore_margins(); }
        static bool touch_earliest_not_click() { return touch_input().earliest()->not_click(); }
        static bool touch_latest_was_click() { return touch_input().latest()->was_click(); }
        static void decay_city_sound_views() { sound_city().decay_views(); }

        static das::int2 screen_city_current_tile() { return to_das(screen_city().current_tile); }
        static bool screen_city_captures_input() { return screen_city().capture_input; }

        static bool ai_governor_active() { return ai_governor().active(); }
        static int32_t governor_option(const char* name) {
            if (!strcmp(name ? name : "", "active")) {
                return ai_governor().active();
            }
            const auto value = archive_helper::get(ai_governor().settings(), name ? name : "", true);
            return !value ? 0 : value->is_bool() ? (int32_t)value->as_bool() : value->int32_or_def(0);
        }
        static void set_governor_option(const char* name, int32_t value) {
            if (!strcmp(name ? name : "", "active")) {
                ai_governor().set_active(value != 0);
            } else {
                archive_helper::set(ai_governor().settings(), name ? name : "", bvariant(value), true);
            }
        }
        static const char* scenario_name(das::Context* context, das::LineInfoArg* at) {
            const xstring& name = scenario().scenario_name;
            return name.empty() ? nullptr : context->allocateString(name.c_str(), (uint32_t)strlen(name.c_str()), at);
        }

        static void play_intro_music() { sound_music().play_intro(); }

        static int32_t flood_water_level() { return 30 - std::clamp(floods().flood_progress, 0, 30); }
    };

} // namespace

void das_bind_hud(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_hud_bindings;
    const auto read = SideEffects::accessExternal;
    const auto action = SideEffects::worstDefault;

    addConstant(module, "UI_PANEL_SMALL", (int32_t)UiFlags_PanelSmall);
    addConstant(module, "UI_PANEL_OUTER", (int32_t)UiFlags_PanelOuter);
    addConstant(module, "UI_PANEL_INNER", (int32_t)UiFlags_PanelInner);
    addConstant(module, "SCREENSHOT_DISPLAY", (int32_t)SCREENSHOT_DISPLAY);
    addConstant(module, "SCREENSHOT_FULL_CITY", (int32_t)SCREENSHOT_FULL_CITY);

    addExtern<DAS_BIND_FUN(B::fire)>(module, lib, "fire", action, "B::fire")->args({"w", "event"});
    addExtern<DAS_BIND_FUN(B::pick_from_list)>(module, lib, "pick_from_list", action, "B::pick_from_list")
      ->args({"w", "pos", "group", "count", "event"});
    addExtern<DAS_BIND_FUN(B::hud_layer)>(module, lib, "ui_hud_layer", action, "B::hud_layer")
      ->args({"name", "pos", "size", "draw", "context", "at"});
    addExtern<DAS_BIND_FUN(B::clear_screen)>(module, lib, "ui_clear_screen", action, "B::clear_screen");
    addExtern<DAS_BIND_FUN(ui::world_item)>(module, lib, "ui_world_item", action, "ui::world_item");
    addExtern<DAS_BIND_FUN(sidebar_common_get_x_offset_expanded)>(module, lib, "ui_widget_sidebar_editor_offset_x",
      read, "sidebar_common_get_x_offset_expanded");
    addExtern<DAS_BIND_FUN(widget_sidebar_editor_draw_background)>(module, lib,
      "ui_widget_sidebar_editor_draw_background", action, "widget_sidebar_editor_draw_background");
    addExtern<DAS_BIND_FUN(widget_sidebar_editor_draw_foreground)>(module, lib,
      "ui_widget_sidebar_editor_draw_foreground", action, "widget_sidebar_editor_draw_foreground");
    addExtern<DAS_BIND_FUN(widget_map_editor_draw)>(module, lib, "ui_widget_map_editor_draw", action,
      "widget_map_editor_draw");
    addExtern<DAS_BIND_FUN(widget_map_editor_handle_input)>(module, lib, "ui_widget_map_editor_handle_input", action,
      "widget_map_editor_handle_input");
    addExtern<DAS_BIND_FUN(B::editor_tool_is_active)>(module, lib, "editor_tool_is_active", read,
      "B::editor_tool_is_active");
    addExtern<DAS_BIND_FUN(B::camera_view_rect)>(module, lib, "camera_view_rect", read, "B::camera_view_rect");
    addExtern<DAS_BIND_FUN(B::camera_position)>(module, lib, "camera_position", read, "B::camera_position");
    addExtern<DAS_BIND_FUN(B::camera_view_center)>(module, lib, "camera_view_center", read, "B::camera_view_center");
    addExtern<DAS_BIND_FUN(B::camera_tile)>(module, lib, "camera_tile", read, "B::camera_tile");
    addExtern<DAS_BIND_FUN(B::camera_snap_to_tile)>(module, lib, "camera_snap_to_tile", SideEffects::none,
      "B::camera_snap_to_tile")
      ->args({"pixel", "dir"});
    addExtern<DAS_BIND_FUN(B::scroll_camera)>(module, lib, "scroll_camera", action, "B::scroll_camera")
      ->args({"delta"});
    addExtern<DAS_BIND_FUN(B::city_scroll_delta)>(module, lib, "city_scroll_delta",
      SideEffects::modifyArgumentAndExternal, "B::city_scroll_delta")
      ->args({"tile_step"});
    addExtern<DAS_BIND_FUN(B::scroll_set_margins)>(module, lib, "scroll_set_margins", action, "B::scroll_set_margins")
      ->args({"pos", "size"});
    addExtern<DAS_BIND_FUN(B::scroll_restore_margins)>(module, lib, "scroll_restore_margins", action,
      "B::scroll_restore_margins");
    addExtern<DAS_BIND_FUN(B::touch_earliest_not_click)>(module, lib, "touch_earliest_not_click", read,
      "B::touch_earliest_not_click");
    addExtern<DAS_BIND_FUN(B::touch_latest_was_click)>(module, lib, "touch_latest_was_click", read,
      "B::touch_latest_was_click");
    addExtern<DAS_BIND_FUN(B::decay_city_sound_views)>(module, lib, "decay_city_sound_views", action,
      "B::decay_city_sound_views");
    addExtern<DAS_BIND_FUN(B::screen_city_current_tile)>(module, lib, "screen_city_current_tile", read,
      "B::screen_city_current_tile");
    addExtern<DAS_BIND_FUN(B::screen_city_captures_input)>(module, lib, "screen_city_captures_input", read,
      "B::screen_city_captures_input");
    addExtern<DAS_BIND_FUN(B::ai_governor_active)>(module, lib, "ai_governor_active", read, "B::ai_governor_active");
    addExtern<DAS_BIND_FUN(B::scenario_name)>(module, lib, "scenario_name", read, "B::scenario_name")
      ->args({"context", "at"});
    addExtern<DAS_BIND_FUN(B::governor_option)>(module, lib, "governor_option", read, "B::governor_option")
      ->args({"name"});
    addExtern<DAS_BIND_FUN(B::set_governor_option)>(module, lib, "set_governor_option", action,
      "B::set_governor_option")
      ->args({"name", "value"});
    addExtern<DAS_BIND_FUN(window_is_city_view)>(module, lib, "window_is_city_view", read, "window_is_city_view");
    addExtern<DAS_BIND_FUN(B::play_intro_music)>(module, lib, "play_intro_music", action, "B::play_intro_music");
    addExtern<DAS_BIND_FUN(B::flood_water_level)>(module, lib, "flood_water_level", read, "B::flood_water_level");
}
