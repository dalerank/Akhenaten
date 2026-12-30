# Akhenaten integral tests

Tests run by `--integraltests`: das tests `NNN_name.das` and JS tests `NNN_name.js` in one suite, plus a small C++ smoke suite (`SDL_strlen`, `vec2i`, `bstring::cat`, `es_hash_str`, …) in `integral_tests.cpp` before them. The JS tests are being moved to das; new tests are written in das.

## Running

```bash
# Linux / macOS (adjust build dir if needed)
./build/akhenaten --integraltests --no-logo --no-resource --window --size 800x600

# Windows (Debug MSVC preset)
build\Debug\akhenaten.exe --integraltests --no-logo --no-resource --window --size 800x600
```

`--window --size 800x600` keeps `screen_width`/`screen_height` stable so input-simulation tests can rely on fixed pixel coordinates instead of recomputing them per machine.

### Running with Pharaoh resources (real image packs / data)

The suite normally runs hermetic (`--no-resource`). To exercise tests that need the real
game data (e.g. monument image packs like the sphinx `sphinx1a..6c` `.sg3`), **omit
`--no-resource`** and pass the Pharaoh data directory as the last positional argument. Add
`--nointro` so startup does not enter the intro video (which otherwise plays, and crashes
under `--nosound` in `video_init`):

```bash
# Windows, with resources (data dir last)
build\Debug\akhenaten.exe --integraltests --nointro --no-logo --window --size 800x600 "d:/Work/Cleop"
```

Screenshot-producing tests also want `--nomouse` (suppresses mouse-edge/drag camera
scroll so a programmatically centered view doesn't drift) and optionally
`--screenshot-dir PATH` (created if missing) to collect the PNGs.
Use an **absolute** path (forward slashes) — relative `tmp\…` can fail to open on Windows:

```bash
build\Debug\akhenaten.exe --integraltests --integraltest-only 43_sphinx --nointro --nomouse --no-logo --window --size 800x600 --screenshot-dir D:/Work/Akhenaten/tmp/shots "d:/Work/Cleop"
```

After each test the driver also saves a display shot `end_<stem>.png` (skipped under
`--no-resource`).

Both modes pass equally (use the resource mode to verify pack
loading / art resolution for data-dependent buildings).

Run a single file (substring match, case-insensitive):

```bash
build\Debug\akhenaten.exe --integraltests --integraltest-only 11 --no-logo --no-resource --window --size 800x600
```

The game starts normally (logo skipped, no Pharaoh data required), then iterates over `tests/*.das` and `tests/*.js` in alphabetical order. Each test drives the game and checks the result. Two files with one stem (`007_x.das` and `007_x.js`) are an error. Process exit code is `0` if every test passed, `1` otherwise.

Results are written to `akhenaten-log.txt` as lines like `[test:tests/000_main_menu.js] PASS` or `FAIL: …`, plus a final `[integraltests] N passed, M failed` summary.

C++ smoke checks run first (before the test files): `SDL_strlen`/`strcmp`, `vec2i`, `get_version`, `bstring::cat`, `es_hash_str`, and `archive_helper::coerce`/`set`/`get` for `xstring` (and `vec2i`) property binding.

### Mutating city / features state

The driver calls `test_reset_session_between_tests()` before every test: city/editor
session ends, scenario events clear, UI returns to the main menu. The next
`test_ensure_city_session()` therefore `load_map`s a clean map.

Tests still share one process. The runner also restores `game_features`. A test restores the globals that a
map load does not reset (language, difficulty). Pattern: `380_defeat_lower_difficulty_og.das`.
See **IT1** in `REMAKE_TODO.md` / `REMAKE_NOTES.md` §4.

## Test files (current)

| File | What it checks |
|------|----------------|
| `000_main_menu.das` | Main menu shown marker |
| `001_main_menu_buttons.das` | Synthetic clicks on main-menu buttons |
| `002_mission_won_window.das` | `show_mission_won` console command → mission won window |
| `003_scenario_selection_guard.das` | Scenario selection guard |
| `004_scenario_selection_titles.das` | Scenario selection titles |
| `006_stonemason_guild_info_window.das` | Stonemason guild info window (`test_ensure_city_session` + `test_building_create`) |
| `007_file_dialog_load_show.das` | Load savegame file dialog |
| `008_granary_info_window.das` | Granary info window |
| `009_ui_button_nonbool_flags.das` | UI button non-boolean flags regression |
| `021_work_camp_info_window.das` | Work camp info window |
| `040_road_segment_placement.das` | Road via `build_planner` on a valid segment near map center; all routed tiles have `TERRAIN_ROAD` |
| `122_irrigation_ditch_place.das` | Irrigation ditch JS `can_place` / `can_construction_start` reject inland; `construction_update` preview-places canals; `construction_place` sets `TERRAIN_CANAL` next to water |
| `095_floodplain_road_click.das` | #648: single-tile road start on dry floodplain (`map_can_place_initial` allows CITIZEN_2 floodplain) |
| `062_hotkey_config_window.das` | Hotkey config window (`window_show_by_id`) |
| `073_victory_dialog_window.das` | `show_victory_dialog` console command → victory dialog |
| `093_fishing_wharf_placement.das` | Fishing wharf on synthetic shoreline via `test_building_place` |
| `215_warship_wharf_og.das` | OG warship wharf spawn: clear stale boat, labor seeker, request ship |
| `229_warship_wharf_max_og.das` | OG max 6 warship wharves + inland open-water refusal |
| `138_dock_placement.das` | Dock on synthetic shoreline |
| `189_brewery_placement.das` | Brewery via `test_building_place`; also reads `stored_resource(Resource.water)` pseudo-resource |
| `120_clay_pit_overlay.das` | Clay pit `overlay_anims.clay` seeded on place; `update_graphic` removes it when `destroy_reason` is set |
| `302_meadow_farm_placement.das` | Grain meadow farm on synthetic meadow; rejected on clear land |
| `309_house_evolve_text_property.das` | House runtime `{}` property bindings: `evolve_text` xstring roundtrip, `worst_desirability_building_id` int (uint16) roundtrip, and the info-window fill path (`house_determine_*` helpers) without TypeError (H1) |
| `314_farm_preview_images.das` | Farm preview smoke: crops ≠ 0, get_image meadow/floodplain routing, `draw_from_below` |
| `319_color_mask_passing.js` | Full `COLOR_MASK_*` (> INT_MAX) survive MuJS→C++ as `color` (uint32): `__test_color_roundtrip` for GREEN/RED/BLUE + `draw_flat_tile` with a full mask without TypeError (J1) |
| `327_enemy_chariot_registered.das` | Every `FIGURE_ENEMY_*_CHARIOT` resolves to a registered enemy class (`test_enemy_figure_registered`) instead of asserting; Assyrian/Hyksos chariots (missions 32/33) covered (F2) |
| `391_enemy_warship_registered.das` | Every `FIGURE_ENEMY_*_WAR_SHIP` (+ galera / generic 93) resolves to a registered enemy class (`test_enemy_figure_registered`); E3a enemy fleet start |
| `010_enemy_transport_registered.das` | Every `FIGURE_ENEMY_*_TRANSPORT_SHIP` (+ generic 92 / egyptian 51 / barbarian 115) resolves to a registered enemy class; E3b |
| `011_enemy_transport_disembark.das` | E3b disembark smoke + E3c `via_sea` fleet spawn + E3a-smoke `sink_all_ships` on enemy warship |
| `522_egyptian_melee_registered.das` | ES2: egyptian melee 45/49/50/53 registered (`test_enemy_figure_registered`) |
| `526_egyptian_mount_registered.das` | ES3: camel 46 + mounted archer 52 register + spawn smoke |
| `012_egyptian_elephant.das` | ES4: elephant 47 register + spawn + soldier target |
| `013_transport_embark_js_api.das` | TE1: player transport embark/disembark UI + engine smoke |
| `051_naval_mission_sea.das` | E3d Rowarty + CC52.N Actium: mission `via_sea` fleet spawn (transport+warship) |
| `014_kingdome_army.das` | ES6: KINGDOME kind remaps to figures 55–57; pause/retreat types |
| `328_hippo_spawn.das` | Spawn `FIGURE_HIPPO` on land and water; `update_animation` → `walk` / `swim` (#77) |
| `483_bast_lion_curse.das` | Bast lion raid (CF5): feature ON spawn at temple; OFF / smash / no-temple fallback → no lions; raid prey skips ostrich; 1-day timer poof |
| `513_seth_asp_curse.das` | Seth asp raid (CF7): feature ON spawn at temple; OFF / no-temple fallback → no asps; raid prey skips ostrich; 1-day timer poof |
| `514_plagued_citizen.das` | Plague carriers: from a house, the minor curse of Bast and `plague_start`; a herbalist on the tile ends one; `plague_no` |
| `516_ironwill.das` | Ironwill: the city window opens no save or load dialog, no save or autosave is written; the checkpoint of the exit is |
| `521_ptah_scorpion_curse.das` | Ptah scorpion raid (CF6): feature ON spawn at temple when no industry; OFF / no-temple fallback → no scorpions; raid prey skips ostrich; 1-day timer poof |
| `518_locust_swarm.das` | Locust: register, walk anim; Osiris/EVENT/pak-chain/console start the OG countdown |
| `509_mummy_attack.das` | BF3 mummy: register; `EVENT_TYPE_MUMMY` msg 496 without a source; mummy from a temple is a soldier target + kill |
| `515_popup_messages.das` | OG Popup Messages: category map + banner/click-open vs modal; unlisted stays modal |
| `466_asp_spawn.das` | Cleopatra `FIGURE_ASP`: spawn + type + `update_animation` → `walk` (SprMain2 group 0; CF3 spawn) |
| `050_alt_predator_herds.das` | CF3a-smoke: `climate_predator_type` 6-way map + `create_herds` humid→asp / arid→scorpion / northern→lion on killer points |
| `077_nubt_ostrich_spawn.das` | #616/#621: mission 0 load must spawn ostriches from `herd_points_prey` (create_herds path) |
| `094_mission_herd_points.das` | #624: every campaign mission with prey points in config must actually spawn prey |
| `082_editor_map_roundtrip.das` | ED1–ED3/ED6: `game_init_editor` → write/load `Maps/_editor_rt.map` → `editor_is_active` |
| `085_editor_request_slots.das` | ED4a: editor request slots (tag 8000+N) ↔ `EVENT_TYPE_REQUEST` save/get/delete + sparse |
| `086_editor_map_meta_roundtrip.das` | ED4b/ED5: map write strips events; `*.meta.js` requests/invasions/price/demand round-trip |
| `087_editor_invasion_meta_play.das` | ED5: custom-map play loads sidecar invasions before `invasions().init` |
| `089_editor_price_demand_meta_play.das` | ED5: custom-map play loads sidecar price/demand before `scenario_*_change_init` |
| `090_editor_win_criteria_meta.das` | ED5: win_criteria map round-trip + `*.meta.js` mirror/override on editor/play load |
| `054_invasion_bribe.das` | Enhanced bribe (BO*): flag OFF refuse; ON pay+despawn+KR−2; no COMPLETED tag; kingdom army banned |
| `457_fixed_workers.das` | Fixed worker ratio: `gameplay_fixed_worker_percent` (default 38% plebs), advisor % of total, age-skew ON/OFF (WR1/WR4) |
| `467_workers_staffing_ui.das` | Staffing UI smoke: open pottery/firehouse/dock/granary/temple info → `workers_text` contains needed count (WR2/WR4) |
| `329_city_smoke_run.das` | Broad crash smoke (TS1): 12 building types placed with the planner, each opens its info window, then 480 frames; an error in a das script fails the test |
| `353_bridge_placement.das` | Low Bridge on synthetic 3-wide channel: place (`WATER\|ROAD` + `bridge_part`/`bridge_type` + sprite dual-write), floodplain reject, max_length reject, citizen `CITIZEN_0_ROAD` |
| `047_ship_bridge_placement.das` | SB3: Ship Bridge via `__map_bridge_add(_, true)` (no menu): min_length reject vs low, place len≥5 (parts 7–15), long span 10 OK for ship / reject for low |
| `359_js_hotreload_stack.das` | The stack of the JS machine stays as it was after 20 registrations of the JS handlers and 20 reloads of `:empire.js` (HR1) |
| `332_enemy_config_valid.das` | Static validator (V1) for all 13 `enemy_*` army configs in `das/enemies/*_army.das`: `percentage_type1+2+3 == 100`, a nonzero share has a non-NONE `figure_types[i]` (F1), and every declared figure type resolves to a registered enemy class via `test_enemy_figure_registered` (F2) |
| `338_sphinx_place.das` | C6 Sphinx: planner-place, 3 parts, a second one refused, the work of a stonemason with a save in the middle, painting with the option on, info window |
| `342_obelisk_place.das` | C7 Small Obelisk: reject without granite / second unfinished; then staffed SY + 100 granite → place 3×3 (no parts), granite consumed, scaffold by a carpenter, finished after 10 stages; display + full-city screenshots |
| `349_mastaba_place.das` | Small mastaba placed through the planner: 10 linked parts, `image_stick` resolves (#431), every phase, bricks, info window, screenshots |
| `379_invasion_bind_resolve.das` | Invasion bind: spawn + `on_completed_tag` deferred KR + history ring (JS calendar model; native EVENT_TYPE_INVASION cancelled) |
| `490_building_road_access.das` | Building road-access marker (EE*): Preview/Commit resolve, booth assume, temple variant, config flag |
| `519_delivery_paths.das` | A building keeps the last 4 recorded paths, newest first; the oldest one is released; `gameui_show_delivery_paths` |
| `520_dike_place.das` | Enhanced dikes (DK1): place strip on floodplain, clear+undo, flag OFF rejects (`gameplay_enhanced_flood_basins`) |
| `100_music_random_track.das` | #634: forced `music_update(1)` re-rolls a different random city track from the population tier; regular updates keep the track until the tier changes |
| `101_music_track_advance.das` | #634: city tracks play once; `music_next_track` picks a different track, follows music.txt main/alternate order per mission, keeps the track across population changes, stops when music is disabled |
| `523_flood_basin_seal.das` | Flood basins (FB1): sealed detect, spur/thick crest, breach hole, flag OFF |
| `528_flood_basin_bonus.das` | Flood basins (FB2): fertility bump + farm progress in sealed basin |
| `017_flood_basin_irrigation_hold.das` | Flood basins (DK3): half-rate canal decay, IRRIGATION_RANGE restamp/clip, reseal, flag OFF |
| `023_flood_basin_breach.das` | Flood basins (DK4): perimeter dike breach unseals; flag OFF no-op; overlay id |
| `019_true_pyramid_small_place.das` | C3a/C3.4 small true pyramid: place + parts, polish schedule (no limestone), natural finish/terminal keep-progress/congrats |
| `020_true_pyramid_medium_place.das` | C3a2 medium true pyramid (12×12): height→polish 32–34→terminal 35, no-lime polish, saveload, natural finish |
| `022_true_pyramid_large_place.das` | C3b large true pyramid (64 parts): height→polish 36–40→terminal 41, no-lime polish, saveload, natural finish |
| `024_true_pyramid_complex_place.das` | C3c true pyramid complex (20×20 on-land): same large polish schedule, parts/phases |
| `044_pyramid_complex_causeway.das` | Complex causeway: grand east-only (south reject), plain south place+claim |
| `045_grand_stepped_place.das` | C1c grand stepped 252: south reject, east place+claim, type/parts/schedule |
| `025_frog_plague.das` | CF1 Frog: register/anim walk (OG one group, no idle); Ptah/EVENT/cheat start the OG countdown; happiness; house infest + lockout; saveload |
| `026_bridge_menu_smoke.das` | BR2: Perwadjyt Low Bridge locked→`use_building` unlock; Bridges.map day-0 ON (else Nekhen hermetic fallback). Editor-flag table: [`docs/bridge_editor_allow_triage.md`](../docs/bridge_editor_allow_triage.md) |
| `027_canal_shore_refresh.das` | IR3a: adding WATER next to existing canal restamps neighbor canal image |
| `489_brick_wall_placement.das` | Brick wall L-drag; material; clear+undo; mud↔brick overwrite no-op |
| `486_invasion_auto_resolve.das` | Enhanced auto-resolve invasions (AC*): freeze/pending, lose/win KR, queue timer, flag OFF, natives out, Pharaoh, queue full, save/load, chain spawn |
| `488_bazaar_multi_buyer.das` | Multi-buyer bazaar (BB*): complementary/fallback/demand freeze/OFF slot1; slots; -3 |
| `399_medium_stepped_first_stone.das` | Medium stepped first brick tier screenshots (companion/regress for large) |
| `041_stepped_sm_midphase_saveload.das` | MS1: small+medium stepped mid-phase save/load (phase 10 / 18) |
| `410_request_cleared.das` | B13 `event_request_cleared`: ok fulfill, overdue fulfill → late, grace expire → refuse |
| `413_large_stepped_first_tier.das` | C1a first brick tier: place large stepped, part layout (64 parts / 3 corners / 24 walls), stage 13, screenshot |
| `425_thinis_protect_nonrebuild.das` | Thinis (23): Osiris temple complex + mansions are map-only (not rebuildable); altar/oracle upgrades stay allowed |
| `421_autosave_slots.das` | Autosave slot filename format + pick missing/oldest (`test_autosave_*`; AS4) |
| `442_trader_capacity.das` | Trade capacity: OG roll to 800 (`uint16` random), flag 1600, buy gate, `has_traded_max(cap)` (TC*) |
| `446_zoo_place.das` | Cleopatra Zoo: place 6×6, stock straw+gamemeat, spawn `FIGURE_ZOOKEEPER`, animals-present timer, no spawn without stock (Z5) |
| `465_artisans_guild.das` | Artisans guild (OG): clay trip before paint, one 100-load per trip, no stock no artisan, staffing caps 1-4 artisans, animation needs paint |
| `053_small_royal_tomb.das` | C10: Small royal tomb cliff place + finish rating W=4 |
| `055_medium_royal_tomb.das` | C10: Medium royal tomb cliff place + finish rating W=8 |
| `057_large_royal_tomb.das` | C10: Large royal tomb cliff place + finish rating W=13 |
| `058_grand_royal_tomb.das` | C10: Grand royal tomb cliff place + finish rating W=18 |
| `475_antelope_hunt.das` | Antelope hunter prey filter (ignore ostrich) → kill → gamemeat (AH4) |
| `479_hunter_climate_resolve.das` | Lodge hunter by climate: with prey points Central→birds, Desert→ostrich, Northern→antelope; without them Central→antelope, Northern→ostrich (BH3) |
| `506_birds_hunt.das` | Birds hunter prey filter (ignore ostrich/antelope) → kill → gamemeat (BH3) |
| `507_construction_blessing.das` | `gameopt_pyramid_speedup`: blocks of a major and a minor blessing below 50%, up to 75% and above; site preparation; saveload |
| `508_funeral_procession.das` | BF2 funeral walker: register, provisions gate, goto mastaba, abort leaves `funeral_done` clear, arrive + no re-spawn, steal/re-dispatch keeps done, no-provisions-required spawn, multi-tomb, finished small stepped pyramid + mausoleum spawn, inert action=0 revive, mid-walk save/load (`funeral_done` and the procession) |
| `511_tomb_robber.das` | Tomb robber TR1–TR4: path, steal ledger, crime-wave, arrest, preexisting threat, prefer-steal-over-preexisting |
| `046_carry_personal_savings.das` | CL-X/CO4: carry savings apply on mission load; `player_rank` from the mission config, not scenario_id; menu clear |
| `048_troop_carry.das` | CL-X/CO2: troop snapshot activate → fort fill; CO2b expire; menu clear |
| `049_monument_carry.das` | CL-X/CO1+CO1b: monument store set/apply + preexisting; survives troop activate(mask=0); bad tile → clear-land fallback |
| `052_prosperity_finance_estimate.das` | FN1: finance advisor yearly uncollected grows only from uncovered houses and with tax% |
| `510_pharaoh_figure_smoke.das` | BF4 `FIGURE_PHARAOH`: spawn + type + CREATED→ROAMING + anim `walk` (SprMain 28); neighbor ids 108–110 |
| `512_flat_buildings.das` | Flat buildings view: On → flatten palace; raise excludes; overlay blocks; Off clears raise |
| `042_birds_herd_scare.das` | Birds companion gets `e_figure_flag_scared` after kill in range (BH0b) |
| `043_nilometer_ui.das` | Nilometer of the city panel and the chief advisor: hidden missions, quality tiers, phases, Enhanced lines |
| `083_invasion_warnings_saveload.das` | B3/B4: invasion_warnings saveload + MESSAGE phrase from reasons / fallback |
| `084_iunet_request_outcomes.das` | B13a: Iunet meat/pottery late→rating only, no raid; ok leaf; limestone refuse→egypt×24 ≠ favour |
| `097_request_saveload.das` | Pharaoh request `.svx` round-trip: tag/state/months/faction; fulfill after load keeps `event_request_cleared.tag_id` |
| `091_north_dahshur_henna_raid.das` | B12/B13d: North Dahshur troops refuse/late→Libyan×10-15; on-time fulfill no raid |
| `310_mods_fixture.das` | Folder mod `fixtures/mods/akh_test_mod`: a mission of the mod + script override applied on enable, gone after disable (VM rebuild) |
| `311_mods_order.das` | Two mods with the same `migration.js`: the later id (`akh_test_mod_b`) wins regardless of enable order; clash logged |
| `312_mods_broken.das` | Mod whose script throws is reported broken; the next mod queued in the same sync still runs |
| `313_mods_saveload.das` | `.svx` chunk `mods`: loading a save made with another mod set logs the mismatch and leaves mods as they are; `test_mods_apply_saved` (the popup's Yes) enables the saved mods and reloads |
| `331_artisans_guild_og.das` | Artisans guild (OG): needs-clay-and-paint placement warning (gone with clay+paint in a yard), info state line 312.2/8/9/3, 15/20 workers by difficulty |
| `363_zoom_wheel_returns_to_default.das` | Zoom: wheel steps stay on the 100% + k*step grid after hitting zoom_min, so scrolling back returns to exactly 100% (stepped and smooth modes) |
| `364_building_record_size_all_types.das` | Save records: for every building type with a model, header + `bind_dynamic` of a fresh unplaced building fit the 186-byte record head; logs each type over budget |
| `365_entertainment_record_saveload.das` | Save records: booth, bandstand and pavilion keep num_shows, show days, play_index, spawned_entertainer_days, conservatory_help, consume_material_id, booth corner, latched stand offsets and orientation through save -> load |

Farm **placement** tests (34/35) cover `can_place` / terrain rules; **37** covers preview image helpers.
When adding more preview draw coverage, follow JS draw conventions in
[`src/building/CLAUDE.md`](../src/building/CLAUDE.md) (ghost_preview section) and
[`src/js/CLAUDE.md`](../src/js/CLAUDE.md).

## Canary tests (QA4)

Minimal regressions for a **bug class** — add one before merging a MuJS wave that could
reintroduce that class.

The integral driver (**HR5**):
- clears stale MuJS stack slots before each test (`cleared N stale MuJS stack slot(s)`);
- fails the test if the stack is not idle-empty afterward.

Hot-reload sync logs (**HR7**): `JS: vm_sync done files=N (…) refresh=full elapsed_ms=…`.

| Test | Bug class |
|------|-----------|
| `309_house_evolve_text_property.das` | xstring / house `{}` property binding (H1) |
| `319_color_mask_passing.js` | `color` / `COLOR_MASK_*` > INT_MAX (J1) |

Shared helpers for city tests and placement live in [`src/scripts/integral_test.js`](../src/scripts/integral_test.js), imported from `modules.js` (always loaded with the game VM, not via `include()` from test files).

## Writing a test

A das test is one file `tests/NNN_name.das` with an exported `run_test()`. The end of the function ends the test:

```das
require tests/integral_test

let FEATURE = "gameplay_change_religion_coverage_influence_sentiment"
let GOD_STATUS_KNOWN = 1

[export]
function run_test() {
    test_reload_city_session()
    test_set_god_status(God.god_ra, GOD_STATUS_KNOWN)

    set_feature(FEATURE, false)
    check_equal(test_sentiment_religion_contribution(), 0, "OG: a city without temples")
    set_feature(FEATURE, true)
    check_equal(test_sentiment_religion_contribution(), -3, "Enhanced: a city without temples")
}
```

The file loads from disk, so a changed test or a changed `tests/das/integral_test.das` needs no rebuild.

### What a das test can call

`require tests/integral_test` gives all of this; the compiler checks every name and type before the test starts.

| Source | What it has |
|--------|-------------|
| `tests/das/integral_test.das` | checks and helpers (sessions, placement, goods, waiting) |
| `tests/das/animals.das`, `tests/das/frogs.das` | the same and the helpers of the animal, hunter and frog tests: `require tests/animals` instead of `tests/integral_test` |
| `tests/das/monuments.das` | the same and placing, building and finishing a monument, its save, screenshots and causeway: `require tests/monuments` |
| `tests/das/tombs.das` | the same and royal tombs, burial provisions, tomb robbers, funerals and tomb artisans: `require tests/tombs` |
| `tests/das/pyramid_crews.das` | the same and the bricklayers, stonemasons, laborers and sled trains of the pyramids: `require tests/pyramid_crews` |
| `tests/das/military.das`, `tests/das/invasions.das`, `tests/das/ships.das` | the same and the helpers of forts, towers, gatehouses and missiles; armies of enemies and of Pharaoh; ships, wharves and shipwrights |
| `tests/das/events.das`, `tests/das/requests.das` | the same and the events of a mission that a test creates and fires, their messages; requests and gifts with their answers |
| `tests/das/law.das` | the same and a police station or courthouse with its walker |
| `tests/das/land.das`, `tests/das/warnings.das` | the same and terrain, roads, dikes, walls, canals, farms, bridges and fishing spots; the hints after a building is placed |
| `tests/das/industry.das` | the same and workshops with their cycle, cart and animation, quarries, lumberjacks |
| `tests/das/services.das`, `tests/das/markets.das`, `tests/das/ferries.das` | the same and the walker, the coverage and the goods of a service building; a bazaar with a granary and a storage yard; a river with a pair of ferry landings |
| `tests/das/raids.das`, `tests/das/plague.das`, `tests/das/festivals.das` | the same and beasts that a curse sends into the city; huts with people and carriers of the plague (with `tests/das/frogs.das`); a festival square, its celebrants and their homes |
| `tests/das/venues.das`, `tests/das/mods.das` | the same and the road patterns of booth, bandstand and pavilion; switching the mods of `tests/fixtures/mods` |
| `tests/das/state_hash.das`, `tests/das/random_streams.das` | the same and comparing two states of the city by chunks; the random numbers of the original game |
| `tests/das/mission_start.das` | `events.das` and the start of a mission: its events, cities, routes, allowed buildings and monuments |
| `tests/das/display.das`, `tests/das/city_view.das` | the same and the size and full screen of the window; a hut under the cursor, a draw that changes no state |
| `tests/das/reference.das` | the same and `play_reference(mission)`: the AI builds the city of a mission by its reference plan until the mission is won |
| test natives | every `ANK_FUNCTION*` of `src/js/test/`, without the leading underscores: `__test_set_treasury` is `test_set_treasury` |
| engine natives | the natives of the game's scripts, named the same way: `__building_type` is `building_type` |
| `[script_call]` functions | the functions of the game's das that C++ calls, for example `mission_goal_lines()`; they run in the context of the game |
| events | `emit(event_city_building_mode(value = 3))` |
| engine objects | `building_at(id)`, `figure_at(id)`, `city()`, the enums (`BuildingType.dock`, `Resource.reeds`), `map_size()` |

- A native that returns a value of any type has one name per type: `test_building_property_int(id, "library")`, also `_bool`, `_float`, `_string`, `_point`. A value of another type stops the test with an error.
- A native that takes a record (`ANK_FUNCTION_UNIFIED`) is called by `call_record_native("name", struct)`; see `start_foreign_army_invasion`.
- The fields of an `ANK_GLOBAL_OBJECT` are functions: `city_labor_workers_available()`, `set_win_criteria_culture_goal(65)`.
- The test natives exist only under `--integraltests`, and only the files of `tests/` may require them. A script of the game or a mod that does is rejected.

### Checks

| Function | Passes when |
|----------|-------------|
| `check(ok, what)` | `ok` is true |
| `check_equal(got, want, what)` / `check_not_equal(got, unwanted, what)` | the values are equal / differ |
| `check_near(got, want, tolerance, what)` | two floats differ by at most `tolerance` |
| `check_log(text)` / `check_no_log(text)` | the log of this test has / does not have the line; only for lines the game itself writes, such as window markers |
| `check_building_placed(id, kind)` | the building exists, has this type and stands on its tile of the map |

A check returns whether it passed. A failed one is logged with the file, the line and both values and the test goes on, so leave the function yourself (`if (!check(hut != 0, "the hut")) { return }`) where the rest makes no sense without it.

`wait_until(max_frames) { return condition }` pumps frames until the condition holds, `test_pump_frames(n)` pumps `n` frames, `test_run_ticks(n)` advances the game.

### When a das test fails

The `.result` file has the reason, and the suite goes on with the next test:

- a failed check: `tests/581_religion_sentiment.das:12: OG: a city without temples: got 1, want 0`;
- `das compile error: …` with the file and the line;
- a runtime error (`panic`, an index out of range, a null pointer) with the file and the line;
- `timeout after 600 s` (`--integraltest-timeout SEC`); the time is checked when the test calls a native;
- `no check was executed`;
- `das error in the game's scripts`: a script of the game failed while the test ran, even if all checks passed.

`checks=N` in the `.result` file is the number of executed checks.

### JS tests

Each `tests/*.js` file (except names starting with `_`) must define exactly two global functions:

```js
function run_test() {
    // Drive the game: trigger UI actions, advance time, etc.
    // MUST eventually call __test_signal_ready(), either here or from
    // an async handler (e.g. [es=event_advance_day]).
    __test_signal_ready();
}

function check_valid() {
    // Search akhenaten-log.txt for a marker (C++ grep; log is not loaded into the VM).
    return __test_find_inlog('[test-marker] something');
}
```

If `__test_signal_ready()` is never called, the driver times out after ~10 seconds (600 frames at 60 fps) and the test is marked FAIL.

After each test finishes pumping frames, the driver scans `akhenaten-log.txt` for `!!! TypeError:` (MuJS runtime errors logged during the test). If that substring appears, the test fails even when `check_valid()` would return true.

**The scan reads the whole log, which is truncated per _process_, not per _test_.** So a single `!!! TypeError:` fails that test **and every test after it** in the same run (cascade). When many tests fail at once, isolate the first with `--integraltest-only N` — usually only it is the real failure. (This also means a broad smoke test like `41` benefits from the earlier tests being clean.)

After each test script loads, the driver calls `js_vm_sync({})` so any top-level `include()` in that file is flushed before `run_test()` runs.

## Naming convention

- `NNN_short_name.das` (or `.js`) — the `NNN_` prefix orders the run sequence.
- Basenames starting with `_` are skipped by the driver (e.g. old shared snippets under `tests/`). Prefer adding helpers to `tests/das/integral_test.das` or `integral_test.js` instead.
- The name in log lines is the **full path** returned by the VFS iterator, e.g. `tests/000_main_menu.js` → `[test:tests/000_main_menu.js] PASS`.

## C++ test bindings (`src/js/test/`)

Test-only natives live in `src/js/test/js_test_<domain>.cpp` (runner, city, map, buildings, figures,
economy, monuments, military, water, animals, editor). Each file includes `js/test/js_test_common.h`
**first**: that routes its `ANK_FUNCTION*` registrations to `config::TestFunctionIterator`, which is
registered only under `--integraltests` (`src/scripts/integral_test.js` is imported only then too).
A das test calls the same function without the leading underscores; use enum types (`e_building_type`, not `int`)
in the declaration, so the das compiler checks the arguments.
A new test binding goes into the matching domain file; a new domain file needs a CMake reconfigure.

| Function | Returns | Purpose |
|----------|---------|---------|
| `__test_find_inlog(marker)` | boolean | True if `marker` appears in `akhenaten-log.txt` |
| `__test_signal_ready()` | undefined | Stop frame pump; run `check_valid()` |
| `__test_pump_frames(n)` | undefined | Advance the game loop by `n` frames (capped at 240) |
| `__test_mouse_click(x, y)` | undefined | Synthetic left click at screen pixels |
| `__test_mouse_right_click(x, y)` | undefined | Synthetic right click |
| `__test_mouse_down(x, y, right)` / `__test_mouse_up(x, y, right)` | undefined | Synthetic left (or right) button press (held until `__test_mouse_up`) and release; `__test_mouse_move` moves the held cursor |
| `__test_minimap_offset()` / `__test_minimap_size()` | {x, y} | Screen position and pixel size of the sidebar minimap |
| `__test_run_console_command(line)` | undefined | Run a debug-console command |
| `__log_info_native(msg)` | undefined | Log a diagnostic line |
| `__log_marker(tag)` | undefined | In `--integraltests`, logs `[test-marker] tag` (and plain `tag`); use from window `init` handlers |
| `__test_start_city_session(map_path)` | boolean | Load map and start city session |
| `__test_set_treasury(amount)` | undefined | Set treasury deben |
| `__test_process_events()` | undefined | Drain C++ event queue after `emit` (e.g. `event_city_building_mode`) |
| `__test_building_create(type, x, y)` | building id | Fast spawn without terrain checks; reuses first building of that type if present; center tile when `x` or `y` is negative |
| `__test_figure_create(type, x, y)` | figure id | Fast spawn via `figure_create` (no herd/formation); center tile when `x` or `y` is negative |
| `__test_figure_set_action(fid, action)` | undefined | Set figure `action_state` via `advance_action` |
| `__test_figure_action_perform(fid)` | undefined | Call `figure::action_perform()` once |
| `__test_figure_update_animation(fid)` | undefined | Call `figure_impl::update_animation()` |
| `__test_figure_update_day(fid)` | undefined | Call `figure_impl::update_day()` (e.g. curse-raid timer) |
| `__test_burial_provisions_force_dispatched(res, n)` | undefined | Set burial `dispatched` count for resource |
| `__test_monument_set_preexisting(bid, on)` | undefined | TR4b/CO3: sealed carry-over tomb flag |
| `__test_funeral_target_tomb(fid)` | building id | BF2: funeral walker runtime `target_tomb_id` |
| `__test_funeral_dest_is_road(fid)` | 0\|1 | BF2: figure `destination_tile` is road/ferry |
| `__test_monument_funeral_done(bid)` | 0\|1 | BF2: whether tomb has `funeral_done` |
| `__test_monument_set_funeral_done(bid, done)` | undefined | BF2: set/clear `funeral_done` |
| `__test_mummy_start_plague(amount)` | figure id | OG `city_mummies_start`: one mummy at a random source building, `amount` caps risen ones |
| `__test_figure_is_enemy(fid)` | 0\|1 | Whether figure has enemy flag |
| `__test_soldier_combat_target(x,y,d)` | figure id | Soldier combat target near tile |
| `__test_figure_kill(fid)` | undefined | Kill live figure (reset wait_ticks) |
| `__test_locust_farm(fid)` | building id | Farm a locust flies to |
| `__test_frog_house(fid)` | building id | House a frog walks to |
| `__test_plagues_locusts_countdown()` / `__test_plagues_set_locusts_countdown(v)` | ticks | OG `city_locusts_countdown` (-1 = waits for the flood) |
| `__test_plagues_frogs_countdown()` | ticks | OG `city_frogs_countdown` |
| `__test_plagues_mummies_max()` | count | OG `mummies_max` |
| `__test_plagues_tick(n)` | undefined | Run n city ticks of the plague countdowns |
| `__test_floods_season_month()` | month | OG floods `season_month` (`season / 30`, 0 without floodplain) |
| `__test_overlay_show_figure(overlay, fid)` | 0\|1 | `city_overlay::show_figure` of that overlay |
| `__test_overlay_column_height(overlay, bid)` / `__test_overlay_tooltip(overlay, bid)` | height / string | Column height (-1 = no column) and tooltip text of a building in that overlay |
| `__test_figure_current_height(fid)` | height | Figure `current_height` (float) |
| `__test_animal_start_raid(fid, days)` | boolean | Lion, asp or scorpion on the raid of a curse for these days |
| `__figure_get_anim_key(fid)` | string | Current `animctx.key` (e.g. `walk`, `swim`) |
| `__test_show_tile_info(bid)` | undefined | Open building info window for `bid` |
| `__test_info_ui_text(element_id)` | string | Text of a named element on the current building/terrain info window (e.g. `workers_text`) |
| `__test_color_roundtrip(color)` | number | Echo a `color` (uint32) back through the binding conversion; asserts full `COLOR_MASK_*` survive MuJS→C++ (J1) |
| `__test_count_scenario_map_points(kind)` | int | Valid map points of `prey` / `animals` / `fishing` in the loaded scenario |
| `__test_enemy_figure_registered(type)` | boolean | Spawn `type` and report whether it resolved to a registered enemy class (`dcast_enemy` != null); false for a missing `FIGURE_METAINFO` (F2) |
| `__test_monument_set_phase(bid, phase)` | undefined | Force monument (+ linked parts) construction phase |
| `__test_monument_add_resource(bid, resource, amount)` | boolean | Deliver resource units into monument (`deliver_resource`) |
| `__test_monument_resource_pct(bid, resource)` | int | Monument `resources_pct[resource]` (0..100+; −1 if invalid) |
| `__test_storage_yard_add_resource(bid, resource, amount)` | boolean | Force-stock a Storage Yard (bypass accept rules) |
| `__test_yards_stored(resource)` / `__test_yards_stored_staffed(resource)` | int | City granite/etc. in yards (all / staffed only) |
| `__test_building_current_image(bid)` | int | Monument `building_image_get()` |
| `__test_camera_center_building(bid)` | undefined | Center camera on building / monument `center_point` |
| `__test_js_hotreload_handlers_stack_ok(n)` | boolean | Re-run `js_register_game_handlers` `n` times; true if MuJS stack depth unchanged (HR1) |
| `__test_js_hotreload_file_stack_ok(path, n)` | boolean | `js_vm_reload_file` + `js_vm_sync` `n` times; true if stack depth unchanged (HR1) |
| `__test_trader_capacity(fid)` | int | Caravan runtime / ship effective max capacity (TC*) |
| `__test_trader_static_max_capacity(type)` / `__test_trader_static_capacity_random(type)` | int | Static caravan/ship params |
| `__test_trader_set_bought(fid, amount)` / `__test_trader_buy_under_capacity(fid)` | void / 0\|1 | Buy-capacity gate without warehouse |
| `__test_empire_trader_has_traded_max(bought, sold, capacity)` | 0\|1 | `has_traded_max(capacity)` |

## JS helpers (`integral_test.js`)

Loaded via `import integral_test` in `modules.js` (after `city_planner`).

| Function | Returns | Purpose |
|----------|---------|---------|
| `test_ensure_city_session(map_path)` | boolean | If `game.session_active`, no-op; else `__test_start_city_session` |
| `test_reload_city_session(map_path)` | boolean | Always `__test_start_city_session` (fresh map; use after tests that mutate the map) |
| `test_planner_enter_build_mode(type)` | boolean | Allow building, `emit event_city_building_mode`, drain events |
| `test_planner_exit_build_mode()` | undefined | Cancel construction, exit build mode |
| `test_find_buildable_tile(type)` | `{x,y}` or null | Scan map for a valid tile near center |
| `test_building_place(type, x, y)` | building id | Full placement via `city_planner`; auto-tile when `x` or `y` is negative; calls `test_log_building_placed` |
| `test_prepare_shoreline_patch(cx, cy, w, h)` | undefined | Paint water and rebuild shores (land row at `cy - 1`) |
| `test_prepare_bridge_channel(cx, cy, w, len)` | start tile | Paint a straight N–S water channel (width ≥ 3) for Low Bridge tests |
| `test_assert_building_placed(bid, type, tag)` | boolean | Type, map tile, and per-bid marker checks |
| `test_log_building_placed(bid)` | undefined | `[test-marker] test_building_placed:…` (work camp uses `work_camp` suffix) |
| `test_figure_create(type, x, y)` | figure id | `__test_figure_create` + marker; auto-tile when `x`/`y` omitted or negative |
| `test_assert_figure_created(fid, type, tag)` | boolean | Type, validity, map occupancy, and marker checks |
| `test_log_figure_created(fid)` | undefined | `[test-marker] test_figure_created:type_<n>:<fid>:x,y` |

`city_planner` is an `ANK_GLOBAL_OBJECT` (`build_type`, `in_progress`, methods in [`city_planner.js`](../src/scripts/city_planner.js)).

### Building placement vs. quick create

- **`test_building_place`** — real placement path (`emit event_city_building_mode`, `city_planner.construction_*`, `validate_last_created`). Needs treasury/terrain; call `test_reload_city_session` and `__test_set_treasury` first.
- **`__test_building_create`** — spawn for UI/info-window tests only (06/08/10); may ignore terrain and reuse an existing building of the same type.

### Other APIs used by tests

`game.session_active`, `__building_type`, `__building_tile`, `city.get_building_at`, `__scenario_map`, `__scenario_building_allow` / `__scenario_building_allowed`, `emit`, `window_*`, etc. — same VM as normal play.

## Window markers

There is no global window-init hook. Each observable window logs `window_show:<name>` when it opens: a das window (`src/scripts/das/windows/*.das`) with `log_marker("window_show:<name>")` in its `init`.

When adding a test that asserts a window transition, add the matching marker to that window's `init` so a broken script fails the test if `init` never runs.

## Constraints

- One process, sequential. Tests share global state (session, map, buildings). Later tests may need `test_reload_city_session` if an earlier test left buildings on the map (see 10 → 11).
- The log file is truncated on each process start. Under `--integraltests` it is written to `platform.user_directory()` (e.g. `%APPDATA%\Akhenaten` on Windows); `__test_find_inlog` reads `logs::output_path()`.
- The driver expects `--no-logo --no-resource` for a hermetic run; CI sets `SDL_VIDEODRIVER=dummy` for headless runs.
- Mods come only from `--mods PATH` (default `tests/fixtures/mods`); the user's enabled-mods list and `Scripts/` folders are ignored, and nothing is written back to the config. A test that disables a mod rebuilds the VM; the driver then reloads the test file before `check_valid()`, so keep state for `check_valid()` in the log or in C++, not in JS globals.
