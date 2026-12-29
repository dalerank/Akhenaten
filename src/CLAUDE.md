# Source Architecture

## Module Responsibilities

| Directory | What it owns |
|-----------|-------------|
| `building/` | Building instances, types, static params, construction planner, monuments |
| `city/` | City simulation aggregate — population, labor, finance, religion, sentiment, resources |
| `figure/` | Figure base framework — movement, routing, AI state machine, formations, combat |
| `figuretype/` | Concrete figure types (cartpusher, soldier, immigrant, merchant, enemy, animal, etc.) |
| `graphics/` | SDL2 rendering, image atlas, fonts, UI command system, painter abstraction |
| `grid/` | Tile map data grids, pathfinding/routing, terrain, water, floodplain |
| `window/` | Modal UI windows (city info, building panels, message dialogs, empire screen) |
| `widget/` | Persistent HUD elements (sidebar, top menu, minimap, city view) |
| `scenario/` | Mission metadata, win criteria, timed events, requests, invasions |
| `editor/` | Scenario editor screens and tools |
| `io/` | Chunk-based save/load, localization strings |
| `game/` | Main game loop, resource type enums, config, simulation tick |
| `config/` | Game settings and config-archive readers |
| `content/` | Content/asset registration and loading |
| `resource/` | Resource type metadata |
| `empire/` | Empire cities, trade routes, caravans, ships |
| `overlays/` | Map overlay rendering (desirability, crime, water, labor, etc.) |
| `input/` | Mouse, keyboard, touch, hotkey handling |
| `sound/` | Music, speech, effects, city ambient sounds |
| `net/` | Networking / remote services |
| `debug/` | Tile overlay / ImGui debug registration modules |
| `dev/` | Dev tooling: console commands, event history ringbuffer |
| `js/` | MuJS VM integration, script loading, DAP debugger server |
| `scripts/` | Embedded game das (`das/`: figures, buildings, missions, overlays, windows) and JS (`building/`, `city/`) |
| `localization/` | Texts of every language (`*.loc`): tables read as data, never run |
| `platform/` | Platform-specific init code (Android, PS Vita, Nintendo Switch) |
| `events/` | Typed event bus infrastructure (`g_city_events`) |
| `app/` | Application shell: SDL event loop, keyboard/mouse/touch/user-event and HUD modules |
| `core/` | Utilities: CRC32, event bus, ZIP, threading, math, logging |

Vendored third-party sources — do not edit: `bzip/`, `lame/`, `lzma/`.

`mujs/` is also vendored, but it is a **fork we actively modify** (C→C++ migration,
project-specific value types, frame arena). Read `src/mujs/CLAUDE.md` before touching it.

## Key Global Singletons

```cpp
g_city           // city_t — city simulation aggregate root
window_manager() // windows_manager_t — modal window stack
g_chunk_io       // ChunkSerializer — save/map/pak chunk schema I/O
player_profile() // player_profile_t module — current dynasty: name, campaign progress, last autosave;
                 // records a campaign win itself on event_mission_won
g_highscores     // highscores_t — Save/highscore.jas table, one per installation
```

## Common Patterns Across the Codebase

### METAINFO macro (building and figure registration)
Both buildings and figures use a macro to register their type:
```cpp
BUILDING_METAINFO(BUILDING_GRANARY, building_granary, building_storage)
FIGURE_METAINFO(FIGURE_CARTPUSHER, figure_cartpusher)
```
This sets `TYPE` constant and registers the type in the factory. Never skip it.

### Runtime data buffer
Both buildings (186 bytes) and figures (40 bytes) carry a fixed-size `runtime_data` buffer
for type-specific mutable state. Access via macro-generated accessors.
Do not exceed the buffer limit — enforced by `static_assert`.

### Static params (immutable config)
Per-type configuration loaded once from config archives at startup.
`building_static_params`, `figure_static_params` — never modified at runtime.
Access: `building::current_params()`, figure equivalent.

### Type-safe downcasting
```cpp
auto *farm = building->dcast<building_farm>();   // returns nullptr if wrong type
auto *farm = building->dcast_farm();              // convenience shorthand
```
Never use `static_cast` for building/figure downcasts.

### Update cycle (day/week/month/year)
Simulation runs: `update_day → update_week → update_month → update_year`
Each subsystem hooks into the relevant frequency. City drives building and figure updates.

### Event bus
Cross-subsystem notifications use typed events:
```cpp
events::emit(event_finance_changed{amount});
```
Subscribers register callbacks; no direct cross-module coupling.
Dev ringbuffer (`game_events_history`) logs each emit with call site
(`__builtin_FILE/LINE`), demangled type name, and optional ADL `describe_into`
for hot types. Console: `events_history [substr]`.

### Config/content loading
`ANK_CONFIG_PROPERTY(struct, field1, field2...)` exposes struct fields for JSON serialization
and JS property get/set via `archive_helper`. Same for `ANK_CONFIG_STRUCT` (archive readers).
Both macros must be used at **global scope** (they open `namespace archive_helper`); do not
place them inside an anonymous namespace — MSVC fails with C2988 / nested `archive_helper`.
Content loaded from SGX/SGX archives at startup.

## Data Flow Summary

```
scenario (mission config)
    ↓
grid (tile map data, pathfinding)
    ↓
city (simulation state)
   ├─ buildings (spawn figures, consume labor/resources)
   ├─ figures (walk grid, deliver goods, fight)
   └─ grid (desirability, crime, routing updated by both)
    ↓
graphics/window/widget (render city state to screen)
    ↓
io (persist all state to disk)
```
