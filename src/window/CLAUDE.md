# Window & Widget Subsystem

`window/` — modal UI screens (dialogs, panels, info windows).
`widget/` — persistent HUD elements (sidebar, top menu, minimap, city view).

## Key Files

### window/
| File | Purpose |
|------|---------|
| `autoconfig_window.h / .cpp` | Base class for all windows; auto-loads layout from config; inherits `ui::widget` |
| `message_dialog*.cpp` | Modal dialogs for game events, advisors, tutorials |
| `window_city.h / .cpp` | Main city view window |
| `editor/` | Scenario editor windows |

### widget/
| File | Purpose |
|------|---------|
| `widget_city.h` | Main gameplay screen: isometric rendering, tile input, overlay tooltips |
| `widget_sidebar.h` | Collapsible sidebar with expanded/collapsed states |
| *(JS)* | Top menu: `ui_top_menu_actions.js` / `ui_top_menu_widget.js` / `ui_top_menu_bar.js` (`top_menu_draw` / `top_menu_handle_input`) |
| `widget_minimap.h` | Small map overlay |
| `city/` | City rendering helpers (tile drawing, building ghosts, ornaments) |

## Window vs Widget

| | `window/` | `widget/` |
|--|-----------|-----------|
| Lifetime | Modal (shown/hidden) | Persistent (always active during gameplay) |
| Examples | Building info, message dialogs, empire map | Sidebar, top menu, minimap |
| Base class | `autoconfig_window` → `ui::widget` | `autoconfig_window` |

## Window Stack

`windows_manager_t` (`window_manager()`) — queue of up to 6 windows.
Windows are modal (one active), but underlying windows draw for dialogs over gameplay.

## Adding a New Window

1. Create `window_my_window.h` inheriting from `autoconfig_window`
2. Implement: `draw_background()`, `draw_foreground()`, `handle_input()`, `get_section()`
3. Override `archive_load()` to load element tree from config
4. Build UI in `draw_foreground()` using `ui::button()`, `ui::panel()`, `ui::label()`; act on a click where the button is drawn: `if (ui::button(...).clicked())`
5. Show it with `autoconfig_window::show(section)`; a plain `window_base` class is pushed with `window_manager().show(stack_ref())`

## Adding a New Widget

1. Create in `widget/` inheriting from `autoconfig_window`
2. Call from main game loop (see `js_call_event_handlers("top_menu_draw")`, `widget_sidebar_city_*()`)
3. Manages state across frames; handles its own input and drawing

## Adding a New UI Element Type

1. Create in `graphics/elements/` inheriting from `ui::element`
2. Override `draw()`, `load()`, property setters
3. Add `dcast_*` helper for type-safe access if needed
4. JavaScript bindings if needed: an `ANK_REGISTER_UI_ELEMENT_PROTO` function builds the type prototype with
   `ui_js_proto` (`ui_js.h`), which inherits `pos` / `screen_pos` / `size` / `enabled` from the shared element base
   prototype; register only the type's own accessors and functions

## Input Handling

- A button gets its click where it is drawn (ImGui `ButtonBehavior`, ImGui rules: press and release on the same item,
  the last overlapping item wins, hover counts from the previous frame); the drawn item reports it
  (`clicked()` / `rclicked()`). Arrow buttons too: a repeating arrow fires on the press, then repeats while held over
  it (OG timings from the ImGui hold duration)
- `ui::handle_input()` in a window's `handle_input` answers whether the UI took the mouse (an ImGui item other than
  the world is hovered or active and a button went down or up this frame) and runs the Enter accept of input boxes;
  return `true` from handlers if event consumed (prevents fallthrough)
- Mouse and touch: `input::` (`input/input.h`), a stateless view of the game UI ImGui IO — `mouse_pos()`, `down` /
  `pressed` / `released` / `clicked` per button, `wheel()`, `taken_by_ui(button)` (a UI item, not the world, held
  the released button), `is_touch()`. `handle_input` takes no arguments: keys go through `hotkey_state()`,
  `input_go_back_requested()` is RMB or Escape; JS reads the same through `__mouse`
- Tooltips: set via `ui::set_tooltip()` during draw or input; queried via `ui::get_tooltip()`; element hover is
  `ui::imgui_hovering_rect` (its ImGui window hovered and the mouse in the rect, inside the draw clip)

## JS Callbacks

`autoconfig_window` elements can have JavaScript callbacks.
Use `ui_js.h` bindings to expose new element events to scripts.

## Invariants

- Windows must go through `window_manager()`, not drawn directly
- Widgets called from main game loop — not modal, not pushed to window stack
- Game UI goes through `ui::` (the game UI ImGui context); stock ImGui widgets only in debug overlays
  (`overlay_menu_js.cpp`), not in regular windows/widgets
