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
| `src/scripts/windows/top_menu.das` | The top menu, `sidebar.das` the sidebar's buttons |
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

## Windows in das

The windows are das structs in `src/scripts/windows/*.das` (listed in `src/scripts/windows.das`), run by
`das_windows()` (`src/das/das_windows.cpp`).

```
[window(kind=modal_window)]
struct DifficultyOptionsWindow : ModalWindow {
    function config(var ui : WindowParams) {
        ui {
            allow_rmb_goback = true

            InnerPanel choices {
                pos = (16, 60)
                size = (22, 8)

                Button btn_gods {
                    pos = (222, 42)
                    size = (50, 22)
                    onclick_event = "toggle_gods"
                }
            }
        }
    }

    function init() { ... }
    function draw_background() { ... }
    function on_toggle_gods() { ... }
}
```

- The section is the struct name in snake case (`difficulty_options_window`) unless `name=` gives one. `kind` picks the
  C++ class: `modal_window`, `building_info_window`, `advisor_window`, `figure_info_window`, `terrain_info_window`,
  `popup_dialog`, `hud`, …
- An info window names in `config` what it is for: `ui.add_related(BuildingType.x)`, `FigureType.x` or
  `TerrainInfoType.x`. What kind of terrain a clicked tile is, `terrain_info_kind` in
  `src/scripts/rules/terrain_info_rules.das` decides; the sound and the help link of these windows are
  `TerrainInfoWindow.on_open`, which runs before `init`.
- `config` builds the element tree; it runs again when the UI relayouts, so it reads no state that `init` should set.
  `Type name { field = value }` in the `ui { }` block adds an element, a nested one gets the outer one as its `parent`
  and a position relative to it. `for`, `if`, `let` and calls work in between; a name made at run time is a string:
  `Text "line_{i}" { ... }`. An element built by a function is added with `ui.add(name, element)`.
  Element structs and their fields: `elements.das`.
- `init`, `draw_background`, `draw` and `on_<event>` are called when they exist. An element without `onclick_event`
  emits its own name (`ArrowDown dec_tax { ... }` → `on_dec_tax`). `on_event_<name>` hears a game event
  whether the window is open or not. Parameters are taken from the event payload by name.
- `w.<element>` is an element of the live window: `w.title.text = ...`, `w.btn.enabled = false`.
- Another window's struct is `window_object("section", type<Struct>)`, null when the window is not that struct:
  `top_menu()` in `top_menu.das` is the menu that `window_city.das`, the build menu and the overlay menu draw,
  `editor_menu()` in `editor_menu.das` the one of `window_editor_map.das`. From C++ the same goes through an event of
  the window: `window_city::instance().draw_top_menu()`.
- `ui_hud_layer("name", pos, size) $() { ... }` draws its block in an own layer over the map (`ui::hud_scope`): the bar
  and the sidebar of `window_editor_map.das`.
- Shared behaviour is inheritance: a parent struct without `[window]` (`BuildingInfoWindow`, `AdvisorWindow`,
  `ModalWindow`) gives its children the frame, the common buttons and their handlers; `super.config(ui)` calls the parent.
- Adding a panel under a name that is already there replaces it and drops its children.
- `"#key"` as a `text` follows a language switch; `loc("#key")` in `config` is resolved once.
- A das error in a window fails the start of the integral tests (exit code 2).

## Adding a New Window

1. Add the struct to a file in `src/scripts/windows/` and, for a new file, a `require` line to `windows.das`
2. Show it with `emit(event_show_window(id = "my_window"))` from das, `autoconfig_window::show(section)` from C++
3. Only a window with its own C++ drawing needs a class: inherit from `autoconfig_window`, implement `draw_background()`,
   `draw_foreground()`, `handle_input()`, `get_section()`, take extra config fields in `setup(const ui::window_params&)`,
   act on a click where the button is drawn (`if (ui::button(...).clicked())`); a plain `window_base` class is pushed
   with `window_manager().show(stack_ref())`

## Adding a New Widget

1. Create in `widget/` inheriting from `autoconfig_window`
2. Call from main game loop (see `widget_sidebar_city_*()`)
3. Manages state across frames; handles its own input and drawing

## Adding a New UI Element Type

1. Create in `graphics/elements/` inheriting from `ui::element`
2. Override `draw()`, `load()`, property setters
3. Add `dcast_*` helper for type-safe access if needed
4. Script access if needed: natives on the element in `src/das/das_module_controls.cpp`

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
  `input_go_back_requested()` is RMB or Escape
- Tooltips: set via `ui::set_tooltip()` during draw or input; queried via `ui::get_tooltip()`; element hover is
  `ui::imgui_hovering_rect` (its ImGui window hovered and the mouse in the rect, inside the draw clip)

## Invariants

- Windows must go through `window_manager()`, not drawn directly
- Widgets called from main game loop — not modal, not pushed to window stack
- Game UI goes through `ui::` (the game UI ImGui context); stock ImGui widgets only in the debug windows
  (`src/scripts/debug/`, `src/dev/`), not in regular windows/widgets
