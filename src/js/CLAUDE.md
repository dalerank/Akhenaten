# JS / MuJS bindings

Bridge between game C++ and embedded MuJS scripts (`src/scripts/`).

## UI callbacks (ES-only)

New windows are written in das (`src/window/CLAUDE.md` → «Windows in das»). This is the canon for the element trees
still in JS (`ui { … }` in `src/scripts/ui_*.js`).

**Do:**

- Push callbacks via `*_event` fields: `onclick_event`, `onrclick_event`,
  `ondraw_event`, `onhover_event`, `oninput_event`, `ondoubleclick_event`.
- Or omit `onclick_event`: click dispatches `[es=(widget_id, element_id)]`
  (element key in `ui { }`). Use explicit `onclick_event` when the event
  name should differ from the element id (shared handlers, helpers).
- Put logic in `[es=(widget_id, event_name)]` handlers.
- Helpers: override —
  `help_button({ onclick_event: "help" })` + `[es=(W, help)]`
  (defaults already use `onclick_event: "help"` / `"go_back"`).
- Shared chrome across a window family: tag windows `[es=ParentType]` and
  register one `[es=(ParentType, event)]`. Dispatch tries exact
  `section+event` first, then falls back to `ParentType+event`
  (advisor strip, building_info mothball/overlay).

**Do not (new code):**

- `onclick: function(){…}` / other anonymous push callbacks in config
- `onclick: factory(…)` (e.g. `show_window_by_id("…")`, `show_advisor_window(…)`)
- `onclick: named_global` / `.onclick = …` on button elements (accessor removed)

Named `onclick` / `onrclick` / `onhover` / `onunhover` on button elements
and named `onclick_item` / `onrightclick_item` / `ondoubleclick_item` on
scroll lists are removed (use `*_event` or omit click for element-id ES).
JS `onclick` accessor removed.

**Out of scope for this rule:** anonymous `textfn` / `checkedfn` (pull APIs).

## Placement preview draw APIs

Ghost previews are das code (`ghost_preview` of a building, see `src/building/CLAUDE.md` → «Ghost previews in das»).
`city_planner` (`src/scripts/city/planner.js` → `src/js/city_planner_js.cpp`) keeps only what the integral tests call.
A binding takes a color as `color` (== `uint32_t`, via `js_touint32`), never as `int`: `COLOR_MASK_*` exceeds `INT_MAX`.
