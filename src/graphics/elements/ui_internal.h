#pragma once

#include "core/flat_map.h"
#include "core/hvector.h"
#include "graphics/elements/arrow_button.h"
#include "graphics/elements/generic_button.h"
#include "graphics/elements/image_button.h"
#include "graphics/elements/tooltip.h"
#include "graphics/elements/ui.h"
#include "graphics/elements/ui_imgui.h"
#include "input/cursor_look.h"

#include <algorithm>
#include <cassert>
#include <stack>

struct js_Object;

namespace ui {

    struct universal_button {
        enum e_btn_type { unknown = -1, generic = 0, image, arrow };
        e_btn_type type = unknown;
        uint32_t id = 0;
        bool hovered = false;
        bool held = false;
        generic_button g_button;
        image_button i_button;
        arrow_button a_button;

        bool takes_clicks() const { return type != image || i_button.enabled; }

        imgui_press press() const {
            if (type != arrow) {
                return imgui_press::left_right_on_release;
            }
            return a_button.allow_repeat ? imgui_press::left_on_click : imgui_press::left_on_release;
        }

        ::rect clip() const { return type == generic ? g_button.clip : ::rect{{0, 0}, {0, 0}}; }

        vec2i pos() const {
            switch (type) {
            case generic:
                return {g_button.x, g_button.y};
            case image:
                return {i_button.x, i_button.y};
            case arrow:
                return {a_button.x, a_button.y};
            default:
                assert(false);
            }

            return {0, 0};
        }

        vec2i size() const {
            switch (type) {
            case generic:
                return g_button.size();
            case image:
                return {i_button.width, i_button.height};
            case arrow:
                return a_button.size();
            default:
                assert(false);
            }

            return {0, 0};
        }

        universal_button() {}
        ~universal_button() {}

        universal_button(const universal_button& o) {
            type = o.type;
            id = o.id;
            hovered = o.hovered;
            held = o.held;
            switch (type) {
            case generic:
                g_button = o.g_button;
                break;
            case image:
                i_button = o.i_button;
                break;
            case arrow:
                a_button = o.a_button;
                break;
            default:
                assert(false);
            }
        }

        universal_button(const generic_button& b) {
            type = generic;
            g_button = b;
        }

        universal_button(const image_button& b) {
            type = image;
            i_button = b;
        }

        universal_button(const arrow_button& b) {
            type = arrow;
            a_button = b;
        }
    };

    struct ui_state_t {
        std::stack<vec2i> _offset;
        scrollable_list* keyboard_list = nullptr;
        einput* accept_input = nullptr;
        einput* active_input = nullptr;
        std::stack<widget*> current_widget_stack;
        uint32_t input_window = 0;
        hvector<uint32_t, 4> input_windows;
        hvector<uint8_t, 8> layer_inputs;
        bool world_mouse = false;
        e_cursor_look cursor = CURSOR_LOOK_ARROW;

        bool takes_input(uint32_t window) const {
            return window && std::find(input_windows.begin(), input_windows.end(), window) != input_windows.end();
        }

        bool layer_takes_input() const { return !layer_inputs.empty() && layer_inputs.back() != 0; }
        uint32_t frame = 0;

        void reset() {
            while (!_offset.empty()) {
                _offset.pop();
            };
            while (!current_widget_stack.empty()) {
                current_widget_stack.pop();
            }
            keyboard_list = nullptr;
            accept_input = nullptr;
            input_windows.clear();
            layer_inputs.clear();
        }

        void remove_scrollable_list(scrollable_list* p) {
            if (keyboard_list == p) {
                keyboard_list = nullptr;
            }
        }

        inline const vec2i offset() { return _offset.empty() ? vec2i{0, 0} : _offset.top(); }

        tooltip_context tooltip;
        element dummy_element;
        image_desc resource_icons;
        flat_map<xstring, js_Object*, 32> element_protos;
        js_Object* element_base_proto = nullptr;
    };

    ui_state_t& ui_state();

    template <class T>
    universal_button add_button(const T& b, bool usable = true) {
        universal_button added(b);
        bool clicked = false;
        bool rclicked = false;
        if (!added.takes_clicks()) {
            added.id = imgui_item_add(added.type, added.pos(), added.size());
        } else {
            const imgui_button_state state
              = imgui_button(added.type, added.pos(), added.size(), added.clip(), added.press());
            added.id = state.id;
            added.hovered = state.hovered;
            added.held = state.held;
            if (state.hovered && usable) {
                ui_state().cursor = CURSOR_LOOK_HAND;
            }
            if (added.type == universal_button::arrow) {
                clicked = arrow_button_fires(added.a_button, state);
            } else {
                clicked = state.left_pressed;
                rclicked = state.right_pressed;
            }
        }
        if (added.type == universal_button::generic) {
            added.g_button.was_clicked = clicked;
            added.g_button.was_rclicked = rclicked;
        } else if (added.type == universal_button::image) {
            added.i_button.was_clicked = clicked;
            added.i_button.was_rclicked = rclicked;
        } else if (added.type == universal_button::arrow) {
            added.a_button.was_clicked = clicked;
        }
        return added;
    }

    void fire_ui_hover_edge(element& el, bool hover_now, bool& hover_prev);
    bool push_widget(widget* w);
    void pop_widget(bool pushed);
    void element_click(xstring es_event, const button_onclick_cb& func, const button_onclick_simple_cb& sfunc,
      int param1, int param2, vec2i func_params);

} // namespace ui
