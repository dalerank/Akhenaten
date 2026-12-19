# Graphics Subsystem

Rendering abstraction over SDL2. Owns the painter, image atlas, fonts, and the UI command system.

## Key Files

| File | Purpose |
|------|---------|
| `img_flags.h` | `ImgFlags` for painter draws (lines, rects, clip and saved textures go through `g_render` or `painter`) |
| `graphics.h` | Only `image.h` + `img_flags.h` + `render_queue.h`, for the four `building/` files whose include of it is a baselined layer violation; new code includes the specific header |
| `render_queue.h / .cpp` | Render command queue (`render_queue()`): records, sort, execute through `painter` |
| `painter.h / .cpp` | Sprite drawing: image anchoring, `sprite_request` submission (atlas lookup, tint, scaling); draws through `g_render` |
| `sprite_clip.h / .cpp` | `clip_sprite`: software clip of a sprite's source/screen rects against the clip rectangle |
| `render_device.h` | Render device interface (`g_render`, `sprite_draw_t`); implemented in `platform/renderer.cpp` |
| `screen.h / .cpp` | Global screen state (width, height, dialog offset) |
| `image.h / .cpp` | Image atlas management: SDL texture loading/caching |
| `image_desc.h` / `image_groups.h` / `imagepak_holder.h` | Image id descriptors, atlas group enums, pak ownership |
| `residency_atlas.h` | Residency atlas (implementation in `platform/residency_atlas.cpp`): repacks the frame's live sprites onto one page (`res_atlas::`) |
| `animation.h` / `animkeys.h` | Animation descriptors and config keys |
| `window.h / .cpp` | Window stack (`window_manager()`, up to 6) of `window_base` classes (virtual draw / input / tooltip / on_restore): a registered window is pushed with `stack_ref()` (non-owning), a per-show one with `make_shared`. `stack` changes at once (`window_get_id`, `window_is`); `shown` (what draws and takes input) switches when the draw or input phase ends. A window with the top's id or `stack_group` replaces it; overflow drops the window above the root |
| `font.h / .cpp` | Font definitions, glyph management (10+ font types) |
| `text.h` | Text measuring / drawing helpers |
| `video.h` | Intro / cutscene video playback |
| `screenshot.h` | Screenshot capture (`--screenshot-dir`) |
| `elements/ui.h / .cpp` | Core UI: immediate helpers (buttons, labels, images, scrollbar), element loading and JS event dispatch; element classes load / draw in `ui_elements.cpp`; state both share in `ui_internal.h` (`ui::ui_state()`: input state, tooltip, icons, JS element protos); low-level drawing is `ui::draw::*` (`ui_render.cpp`), recorded into the game UI ImGui draw list at the call |
| `elements/generic_button.h` | Button geometry and its frame click state (`clicked()` / `rclicked()`, set by `ui::` when the item gets the click) |
| `elements/scrollbar.h` | Scrollbar state and drawing; `ui::scrollbar_input` takes its arrows, dot drag (ImGui item held from the press) and the wheel (one taker per frame: the first whose window and area are under the mouse) where it is drawn |
| `elements/panel.h` | Panel rendering (outer/inner styles) |
| `elements/background.h` | Textured full-screen background (`ui::textured::graphics_draw_background`) |
| `elements/imui.h / .cpp` | ImGui integration (debug/overlay UIs only) |

## Frame

`akhenaten_launcher_t::run_and_draw()` (`platform/akhenaten.cpp`), in order:

1. `game.update()` — simulation ticks.
2. `game.frame_begin()` — first `frame_events().on_frame_begin` (the touch module turns the fingers into
   ImGui IO events); then, under `draw_phase::scope`, the window stack draws itself
   (`graphics/window.cpp`). During this phase the simulation must not change:
   `draw_phase::check_write` logs `[draw-phase] ... writes the simulation during the draw`
   (tests 289, 334, 572, 581 check that drawing leaves the saved state unchanged).
3. `game.handle_input_frame()` — `frame_events().on_input` (hotkeys), the window input, planner; then the
   touch reset and the cursor update. OG order (`game/run.c`): mouse_update, draw, input,
   clear clicks. `graphics/window.cpp` only resets the input when the window changes.
4. `frame_events().on_pre_present.run()` — the residency atlas packs this frame's misses and blits them onto
   its page. `g_render.renderer()` flushes the queued sprites first, so code that calls SDL itself
   (the atlas, ImGui) always draws after them.
5. `platform_renderer_render()` — last sprite flush, filter, render texture copied to the window, present.

### City view (`widget/widget_city.cpp`, `screen_city_t::draw`)

- The visible tile rows are split into blocks, one task per block on `threading::task_pool()`. A worker gets a
  copy of the `painter` whose `recording.commands` / `recording.subcommands` point at its block
  (`render_queue().block_commands(blk)`), and writes `render_command_t` records — it draws nothing.
  `painter::recording` (those two buffers and the fog `tile_tint`) is read only by `render_queue_t::push` /
  `push_sub`; drawing never looks at it.
- `render_queue().merge_blocks()` appends the blocks in row order and rebases the subcommand ranges.
- `render_queue().sort_and_execute` sorts 16-byte keys (layer, sort y, sort x descending, record index) — above 256 records
  the blocks are sorted in parallel and merged — then executes every record through `painter` on the
  main thread and clears the list.
- Two such passes: flat (ground, flat figures/ornaments, then terrain height) and height
  (buildings, animations, figures). Then single-threaded passes push records the same way:
  placement preview, post-processing effects, debug. `finalize` runs the debug records.
  The overlay view (`draw_with_overlay`) walks the tiles on the main thread only.
- Workers must not write anything shared. What a tile draw has to change goes through a queue
  applied on the main thread between the passes: water animation frames (`g_water_frame_queue` in
  `widget_city.cpp`), city ambient sounds (`sound_city().view_queue`). A figure's per-frame draw state
  lives in `figure_draw_state` (`grid/figure`), filled by `map_figure_sort_by_y`; pyramid ramp links
  are resolved by `pyramid_ramp_prepare_frame_links()` before the height pass.

### Records

`render_command_t` (`render_queue.h`, trivially copyable, 72 bytes; 60 without Tracy, where the `location` tag is compiled out): `rtype`, `layer`
(`layer_ground` sorts before `layer_scene`), `image_id`, `pixel`, an optional `sort_pixel`,
`mask`, `scale`, `flags`, and `start_subcommand..finish_subcommand` — a range in the subcommand
buffer drawn right after the parent, in order (`push_sub` attaches to the last
non-ground record). The sort moves keys; records stay where they were recorded.

### painter → device

`painter::img_*` resolve the image and anchor it (pure `*_anchor` helpers in `painter.cpp`); they return nothing
except `isometric_from_drawtile`, whose image `render_queue` reads. Every sprite then goes through `painter::draw(sprite_request)`
(texture, source offset/size, position, scale, tint, angle, `ImgFlags`: `ImgFlag_Grayscale` draws the gray copy,
`ImgFlag_Linear` forces linear filtering). It picks the source (residency-atlas slot from `res_atlas::resolve`, the
gray copy or the original texture), the tint and blend, scales to screen coordinates, clips with `clip_sprite`
(`sprite_clip.h`) and hands a `sprite_draw_t` to `g_render.draw_sprite`. The device (`platform/renderer.cpp`) queues sprites; `flush_sprites()` merges
consecutive sprites with the same material and clip into one `SDL_RenderGeometry`. Every primitive,
texture create/destroy or read-back flushes the queue first.

Window UI draws through `ui::draw::*`: each call is recorded at once into the game UI draw list, and
`ui::imgui_end_pass()` at the end of the window draw renders the list over what was drawn directly.
`ui::command_mark()` / `ui::move_commands_below()` reorder what is already recorded.

### Frame timers

`render_stats::phase_scope` charges main-thread time to one frame part; a nested scope pauses the
outer one, so the parts never overlap: `update`, `assets` (`images().pump()`), `sound` (sound manager
and city sounds frame begin), `window` (the window stack draw outside the nested parts: window JS handlers such as the paused panel), `ui_frame` (ImGui and UI frame begin, screen clear), `win_background` (the top window's `draw_background`), `sidebar` and `top_menu` (city HUD), `tooltip`, `record` (city walk
and record, waiting for the workers), `merge`, `sort`, `execute` (records through `painter`), `ui_record`
(`ui::draw::*` recorded into the game UI draw list), `ui_render` (`ui::imgui_end_pass()`), `input`
(`game.handle_input_frame()`), `device` (sprite flushes), `hud` (`handle_hud_end`), `debug` (debug console and
debug UI), `imgui` (debug ImGui overlay render), `atlas` (`frame_pre_present`), `present`. Console `render_stats <tag>` logs the averages since the
last call (`render_stats[<tag>] parts_ms ...`, `other` = what no part covers); perfmon shows each part.

## Rendering Patterns

### UI drawing (primary pattern)
```cpp
ui::draw::image(id, pos);    // recorded now into the UI draw list
ui::imgui_end_pass();        // render the list (end of the window draw)
```
Use `ui::button()`, `ui::panel()`, `ui::label()` helpers; `ui::draw::*` is the layer under them.

### Render Command System (lower level)
`render_command_t` describes tile/sprite/ornament rendering.
Parallel support: per-thread command buffers merged after workers finish.
Types: tiles, sprites, ornaments, generic draws, rectangles.

### Drawing conventions
- Positions in screen pixels; blocks are 16×16
- Colors: `color` type (32-bit ARGB)
- Fonts: pick from `FONT_*` enum
- Image IDs reference atlas groups (e.g., `GROUP_DIALOG_BACKGROUND`)
- Images must be pre-loaded into atlases; IDs are stable references

### Residency atlas (`res_atlas::`)
The SDL2 OpenGL renderer merges consecutive draws only while the bound texture and blend mode
stay put (the D3D9 backend never merges: one draw call per sprite whatever we do).
The residency atlas repacks the sprites actually touched this frame onto a single page,
so consecutive draws share one texture.

- Gated by the `graphics_atlas_render` game feature (`res_atlas::set_render`), wired in
  `platform/akhenaten.cpp`; on by default on every platform.
  Sources register from `platform/renderer.cpp`.
- Page size is `graphics_atlas_page_size` capped by 8192 and the renderer's max texture size.
  A full page is recycled (at most once per 600 frames); when it fills again, sprites that do not
  fit draw from their pak pages and one warning is logged.
- `painter` calls `res_atlas::resolve()` to swap a draw onto the page; a miss falls back
  to the original texture, so correctness never depends on the atlas.
- An `ImgFlag_Grayscale` draw resolves with the gray bit: its slot gets the pixels of
  `g_render.take_grayscale_texture()` when packed. On a miss painter draws `g_render.grayscale_texture()`, a cache
  in `platform/renderer.cpp` that `destroy_texture()` drops together with the source texture.
- Anything that reloads or frees image paks must `invalidate()` / `forget_source()`, or
  the page keeps stale rects.
- SDL queues draws only with `SDL_HINT_RENDER_BATCHING`, which it drops for a renderer chosen by name;
  `platform/renderer.cpp` sets it. Of the queued copies only the opengl backend merges same-texture runs;
  direct3d / direct3d11 / direct3d12 still issue one draw per copy from a single vertex upload.
- Stats are exposed through `dev/perfmon.cpp` (fill %, pack+blit ms); `dump()` writes the page.
- `render_stats` (console, perfmon) counts sprite draws, texture/blend switches and estimated
  batches per frame, plus draw/present ms.
- Every painter draw uses the premultiplied blend mode; `ImgFlag_Alpha` scales the tint by the
  alpha instead of switching to `SDL_BLENDMODE_BLEND`. Only PNG textures marked straight
  (`platform/texture_alpha.h`, asked through `g_render.is_straight_alpha`) still blend as straight alpha.

## SDL2 Usage

The SDL render API is called only in `platform/` (`renderer.cpp`, `residency_atlas.cpp`, the Switch/Vita backends). Graphics, widget and window code draws through `g_render` from `graphics/render_device.h` and through `painter`; render entry points log `called off the main thread` when used from a worker (`core/main_thread.h`).

## ImGui Usage

ImGui has two contexts. The debug one (`widget/debug_console.cpp`, window coordinates, drawn over everything) serves
debug/overlay UIs. The game UI one (`elements/ui_imgui.cpp`, plan `tmp/plan-imgui-ui.md`) draws the game UI:
one ImGui frame per game frame. During a `ui::draw::*` call the device sink (`g_render.set_sink`) turns painter sprites
into draw-list quads and other device calls into callbacks; the UI keeps its own clip rectangle, so its clip commands
do not reach direct draws. `ui::imgui_end_pass()` renders the list back through `g_render` (sprites through
`draw_sprite`, so batching is unchanged); `ui::imgui_discard_pass()` drops what was recorded outside the draw. `ui::`
buttons are ImGui items with `ButtonBehavior` (`ui::imgui_button`, AllowOverlap: the last item drawn under the mouse wins, one
frame after the mouse reaches it), so a click is known where the button is drawn.
Each window of the stack draws in its own ImGui window (`ui::stack_window_scope`, named by stack slot and window id, so
item ids are scoped per window); only the items of the top window take the mouse, the Enter accept and the keyboard
list scroll. Content of another window drawn as a dialog background (city behind a message, editor map behind editor
dialogs) goes inside `ui::passive_scope`, an ImGui window whose items never take input.
Wrapper: `ui::Begin(name)` draws a game-style background panel then calls `ImGui::Begin()`.
Main game UI draws through `ui::draw::*`.
ImGui's own Metrics/Debugger, ID Stack Tool and Debug Log can be shown inside the game UI context (`ui::imgui_debug_windows()`, drawn at the end of its frame): console `ui_debug [ids|log|off]` or the "Game UI" section of the debug Properties window, which also shows the last frame's `window` / `ui_record` / `ui_render` ms.

## Layer Stack

```
painter (SDL2 wrapper)
  ↑
screen (resolution state)
  ↑
image (texture atlas cache)
  ↑
ui elements (buttons, panels, text)
  ↑
windows (modal screens)
  ↑
widgets (persistent HUD)
```

## Invariants

- No SDL render calls outside `platform/` (see SDL2 Usage)
- Game UI: `ui::draw::*` into the game UI ImGui context; debug overlays: the debug ImGui context
- Texture atlas IDs are stable — never hardcode pixel coordinates
