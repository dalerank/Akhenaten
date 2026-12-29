# Akhenaten — Developer Guide for Claude

## Project

Modern open-source reimplementation of the classic city-builder **Pharaoh (1999)** by Impressions Games.
Fork of Julius/Augustus, targets Pharaoh + Cleopatra expansion. Full savegame compatibility with the original.
Version: 0.2.9 | License: AGPL-3.0 | Solo maintainer + community contributors.

## Build (Windows)

### Visual Studio (recommended)
```bat
update-workspace.bat   # downloads dependencies, generates VS solution in ./build
```
Then open `./build/akhenaten.sln` in Visual Studio.

### CMake presets
```powershell
cmake --list-presets                          # see all options
cmake --preset win-msvc-debug-vs2022          # configure (Debug)
cmake --build --preset win-msvc-debug-vs2022  # build
# or RelWithDebInfo (stack trace + optimizations):
cmake --preset win-msvc-relwithdebinfo-vs2022
cmake --build --preset win-msvc-relwithdebinfo-vs2022
```
Preset families (each has a matching build preset of the same name):
- Windows / MSVC: `win-msvc-{debug,relwithdebinfo}-{vs2019,vs2022,vs2026,ninja}`,
  plus the short aliases `win-debug` / `win-relwithdebinfo` and `win-clang-cl-relwithdebinfo[-ninja]`
- Linux: `linux-gcc-{debug,release,relwithdebinfo}-make`, `linux-clang-{debug,relwithdebinfo}-ninja`
- macOS: `macos-clang-relwithdebinfo-{make,ninja}[-arm64|-x86_64]`
- iOS / iPadOS (macOS host with Xcode): `ios-xcode-release`

CI builds `linux-gcc-release-make`; that is the preset the integral-test gate runs against.
All dependencies (SDL2, FreeType, Tracy, etc.) are auto-downloaded via CMake FetchContent — no manual DLL copying.

Build output: `./build/`

### iOS / iPadOS (macOS host only)
```bash
bash packaging/ios/build_ios.sh build/ios     # CMake -G Xcode -DCMAKE_SYSTEM_NAME=iOS, then xcodebuild
```
Produces `build/ios/Akhenaten.ipa` (arm64, iPhone + iPad, landscape, iOS 13.0+), unsigned unless
`AKHENATEN_IOS_TEAM=<team ID>` is set (Xcode automatic signing). CI: `.github/workflows/akhenaten_ios.yml`.
The bundle id is the cache variable `AKHENATEN_IOS_BUNDLE_ID`. On iOS, Tracy, curl (mods download, bug report,
GitHub module), cpptrace, innoextract/unshield, OpenH264 recording, the updater, Discord RPC and the startup options
window are off. The player copies the Pharaoh folder into the app's Documents through the Files app
(On My iPhone / iPad > Akhenaten); Documents itself and each folder in it are searched for `campaign.txt`.
Engine `data/` ships inside the app bundle. The iOS build cannot be built or run on Windows/Linux, only CI checks it.

### Useful CMake flags
```
-DOPTION_ENABLE_TRACY=OFF    # disable Tracy profiler
-DCMAKE_BUILD_TYPE=Debug     # force debug
```

### Adding a new source file
Sources are collected via `file(GLOB ...)` with **no `CONFIGURE_DEPENDS`**, so a brand-new
`.cpp`/`.h` is **not** picked up by a plain `cmake --build`. Re-run the configure step first
(`cmake --preset <preset>`), then build. Editing existing files needs no reconfigure.
(`src/scripts/*.js` are embedded at build time into `*.js.cpp` — a rebuild re-embeds them;
`tests/*.das` and `tests/*.js` load from disk and need no rebuild.)

## Run & Debug

### Command-line parameters
```
--help                print every registered argument (authoritative list — see src/platform/arguments.cpp)
--window              windowed mode
--fullscreen          fullscreen mode for this run (the opposite of --window)
--size WxH            window size, e.g. 800x600
--pos X,Y             window position
--display-scale N     display scale factor, 0.5..5 (e.g. 1.5; a percentage like 150 is out of range and aborts)
--cursor-scale N      cursor scale factor, 1 / 1.5 / 2
--render RENDERER     force renderer (direct3d11, opengl, direct3d, software); without it Windows tries
                      opengl -> direct3d11 -> direct3d -> software, other platforms SDL's pick -> software
--font PATH           use custom TTF font (overrides the font of the language)
--language ru         set language (en, ru, fr, de, it, sp, po, pr, sw, tc, sc, kr)
--nosound             disable audio (skips sound manager init and audio file probing)
--no-resource         run without Pharaoh data files (skips campaign.txt and AUDIO/ probing)
--nodatacheck         skip Pharaoh/Cleopatra install validation at startup
--no-logo             skip the logo screen, go straight to the main menu
--nointro             skip the intro video on startup
--no-update           do not check for or download a newer build (the updater exists only in CI builds)
--nomouse             disable edge scrolling (cursor at the screen border); arrows and drags still work — for screenshots
--config              show configuration dialog on startup
--noconfig-window     skip configuration dialog on startup (even without akhenaten.cfg)
--og                  force original Pharaoh behavior (disable all Enhanced / gameplay-change features)
--enhanced            enable all Enhanced / gameplay-change features (overrides --og if both are set)
--mods PATH           mods folder instead of <data>/mods (relative to the working directory);
                      with --integraltests the only mod source (default tests/fixtures/mods),
                      the user's enabled list and <data>/Scripts, ./Scripts are ignored
--mixed PATH          hot-reload JS scripts from PATH (dev mode); PATH is searched before every other
                      script folder (mods still come first); the texts in PATH/../localization are hot-reloaded too
--unpack_scripts      extract embedded JS and texts (localization/*.loc) to <data>/Scripts with akhenaten_scripts_version.txt; a Scripts/
                      folder (in <data> or the working dir) is used only while that stamp matches the
                      running build, otherwise it is ignored with a "[scripts] ignoring" log line
--integraltests       run the built-in integral test suite and exit (see "Testing" below)
--integraltest-only NAME  with --integraltests, run only tests whose filename starts with NAME (else: contains NAME)
--integraltest-keep   with --integraltests, keep the window open after the suite (inspect final state)
--integraltest-timeout SEC  with --integraltests, fail a das test that runs longer than SEC seconds (default 600)
--integraltest-realtime  with --integraltests, tests that advance the game by ticks (__test_run_ticks) let it run
                      at normal game speed in the window instead, e.g. to watch a reference playthrough
--editor              start in the scenario editor (dev-only; blank map, bypasses main menu)
--load-map PATH       load a .map straight into the city, bypassing the main menu
--screenshot-dir PATH directory for screenshots (created if missing; default: working dir)
--das-run PATH        compile the das file, run its main() : int, log and exit with it
                      (the das smokes are tests/das/*.das, run from the repository root)
--config-compare NAME compare the das config of a building or figure with its JS config (NAME = building_x, figure_x
                      or all), log the differences, exit with the number of configs that differ (for moving configs
                      to das)
--check-texts LANG    check the text files of a language (or all) against the English ones: broken rows, repeated keys,
                      lost [names], how much is translated; with one language also log every text left to translate;
                      exits with 1 on errors
--governor-report FILE [FILE2]  summarise a governor journal (<user-dir>/governor/*.jsonl) and, with a second
                      journal, show where the two runs diverge; prints to stdout and exits
--logjsfiles          log which JS files are opened
--log-js-handlers     log when JS event handlers are registered
--log-resources       log resource loading (textures, image packs)
--log-sound           log which sound files the game tries to load
--log-sound-events    log each sound effect / music event: where it is sent (file:line) and when it plays
--log-config-keys     warn about config keys nothing reads and non-zero C++ defaults a missing key resets to 0
                      (a value of the wrong type is always reported as "[config] ... expected number")
--config-keys-baseline PATH  with --integraltests, fail on config key issues not listed in PATH (implies --log-config-keys)
--config-keys-update  with --config-keys-baseline, rewrite PATH from this run instead of checking it
--user-dir PATH       use PATH instead of the per-user app folder (integral-test log, options) — for parallel runs
--discord-log         verbose Discord RPC logging
--nocrashdlg          suppress crash dialog
--fulldmp             create full crash dump
--extract-installer PATH  extract Pharaoh data from Inno/GOG Setup.exe via innoextract
--extract-dir PATH    output dir for --extract-installer (default: …/akhenaten/pharaoh-data)
--save_debug_texture  save debug textures to DEV_TESTING/tex/
SDL_LOG_PRIORITY=debug  env var for verbose logging (info by default)
```
Last positional argument = path to Pharaoh installation directory.

### Tracy profiler
Tracy v0.13.1 is enabled by default. **Must use Tracy GUI v0.13.1** — other versions cause protocol mismatch.
Download: https://github.com/wolfpld/tracy/releases/tag/v0.13.1

### JS debugging (VS Code)
MuJS scripts can be debugged via DAP:
1. In-game console: `js_debugger start` (default port 4711)
2. In VS Code: attach configuration, type `mujs`, `localhost:4711`
See `DEBUGGER_VSCODE.md` for full walkthrough.

## Code Style

Enforced by **clang-format 20.1.0** (rules in `.clang-format`).
Format changed files before committing:
```
git clang-format --style=file --extensions cpp,cc,cxx,h,hpp
```
CI will reject PRs that fail formatting checks.
Version matters: the CI job installs `clang-format-20`, and `.clang-format` is written for it.
An older local clang-format (e.g. the 19.x bundled with Visual Studio) produces a diff CI rejects —
check `clang-format --version` before formatting.

### Include layers

`tools/check_layers.cpp` (CI gate `akhenaten_layers.yml`; build it with the CMake target `check_layers`, or
`g++ -std=c++17 -O2 tools/check_layers.cpp -o check_layers`, and run it from the repository root) enforces the include
direction core < grid < sim < presentation < app (directory → layer map in the source): a file may include
headers of its own layer or lower. Known violations live in `tools/layers_baseline.txt`; only new ones
fail. When you remove a violation, delete its baseline line (or run `--update` after a cleanup);
never add lines to silence a new one. `--summary` prints counts per layer pair.

`--integraltests --config-keys-baseline tools/config_keys_baseline.txt` (what the integral-test CI job runs)
fails the suite on C++ defaults zeroed by a missing config key and on unknown keys that the baseline does not
list (`[config-keys]` lines in the log); a wrong-typed value always fails. Add `--config-keys-update` to rewrite
the baseline after a cleanup; never add lines to silence a new issue.

### Comments

Do **not** sprinkle comments everywhere. Prefer clear names and structure over narration.
(Mirrored for Cursor in `.cursor/rules/minimal-comments.mdc`.)

Comment when:
- a non-obvious invariant, quirk, or workaround needs explaining (why, not what)
- a dangerous edge case would be mis-fixed by a future reader
- data is provisional / a TODO has a clear follow-up

Do not comment:
- restating the next line of code
- section banners for routine logic
- self-evident control flow
- "as above" / history dumps that belong in the commit message

```cpp
// BAD — narrates the obvious
// Advance phase for all linked parts
advance_phase_all_parts(this);

// GOOD — the reason is non-obvious
// Mastaba-style: progress() later does phase+1 per part — main-only bump desyncs path/hall.
advance_phase_all_parts(this);
```

When editing existing code, do not add new comments unless they meet the bar above;
leave useful existing comments alone.

## Testing — integral tests

`tests/*.das` and `tests/*.js` are the integral test suite (598 files, numbered `000`-`597` in run order; the JS tests
are being moved to das, a stem exists only once). It is a CI gate
(`.github/workflows/akhenaten_integral_tests.yml`); a red run blocks the PR.
**This is the default way to verify a change.**

Run the whole suite in parallel (the invocation CI uses): the process starts N copies of itself, each running
every N-th test with its own user dir `<user-dir>/shard-<i>`, then prints the failures with their reasons, the slowest
tests and `[integraltests] N passed, M failed, K problem(s)`, and writes `summary.txt` / `summary.md` to `--user-dir`:
```
build/RelWithDebInfo/akhenaten.exe --integraltests --integraltest-jobs 8 --user-dir build/integraltests --no-logo --no-resource --nosound --window --size 800x600 --config-keys-baseline tools/config_keys_baseline.txt
```
One process, no shards:
```
build/RelWithDebInfo/akhenaten.exe --integraltests --no-logo --no-resource --nosound --window --size 800x600
```
Run one test — the tests whose filename stem starts with NAME (case-insensitive; `006` runs `006_*`; `06` runs
`060_*`..`069_*`); when no stem starts with NAME, every stem that contains it:
```
build/RelWithDebInfo/akhenaten.exe --integraltests --integraltest-only 006 --no-logo --no-resource --nosound --window --size 800x600
```
Exit code is `0` only when every test passed. `--integraltest-shard I/N` keeps every N-th selected test from
index I (what `--integraltest-jobs` passes to each child).

Every test leaves `<user-dir>/results/<test stem>.result` (`status=PASS|FAIL`, `ms=`, `checks=` for das, and for a failure `reason=`
plus the test's `FAIL`/`error:` log lines), so a run is read from those files, not from one shared log.

Results go to the log, **not** to stdout:
- Windows: `%APPDATA%/Akhenaten/akhenaten-log.txt`
- Linux: `${XDG_DATA_HOME:-~/.local/share}/Akhenaten/akhenaten-log.txt`
- with `--user-dir PATH`: `PATH/akhenaten-log.txt`. The default log is shared by every exe, so two suites
  running at once (e.g. from two worktrees) overwrite each other's results — give each its own `--user-dir`.

Grep it for `\[test:.*\] (PASS|FAIL)` per test and `\[integraltests\] N passed, M failed`
for the summary.

Under `--integraltests` saves go to `<user-dir>/Save`, the monthly and replay autosaves are off and the renderer
runs without vsync. Tests check save/load in memory (`__test_save_memory(name)` / `__test_load_memory(name)`,
`__test_save_roundtrip(name)`); only `516_ironwill` (quicksave + Ironwill), `280_save_roundtrip` and `313_mods_saveload` (the mods switch reloads the
save file) write a save file.

Tests that need real Pharaoh data take the install path as the last positional argument;
`--no-resource` covers the rest.

### Enhanced run
The suite also runs with every Enhanced / gameplay-change feature on: add `--enhanced` to any command above.
CI runs it in `.github/workflows/akhenaten_integral_tests_enhanced.yml` with its own `--user-dir`.
The runner snapshots the features after the profile is applied and restores them before every test, so a test
may set features freely.
A test that asserts OG behaviour pins what it depends on at the start of `run_test()`:
`set_feature("<feature>", false)` (JS: `game_features.set('<feature>', false)`) for the features it checks, or
`test_features_default()` (JS only so far: every toggleable feature back to its default) when it depends on the whole
default set, like the reference playthroughs.
Pin the OG value; never change the expected numbers to the Enhanced ones.

### Writing a test
New tests are written in das. A test is `tests/NNN_name.das`, discovered automatically, with
`require tests/integral_test` and `[export] function run_test()`; the end of the function ends the test:
- it calls the test natives (`src/js/test/*.cpp`) and engine natives without the leading underscores, typed by the compiler:
  `__test_set_treasury` is `test_set_treasury`; also the game's `[script_call]` functions and `emit(event_x(...))`
- it checks with `check(ok, "what")`, `check_equal(got, want, "what")`, `check_near`, and `check_log("[test-marker] …")`
  only for lines the game itself writes; a failed check does not stop the test
- a compile error, a runtime error, a timeout, an error in the game's das or a test without a single executed check fails
  the test with the reason in its `.result` file
- shared helpers live in `tests/das/integral_test.das`; `tests/README.md` lists what is there

A JS test defines two globals:
- `run_test()` — drives the game via `__test_*` helpers, must end with `__test_signal_ready()`
  (otherwise the runner fails it on a frame timeout)
- `check_valid()` — returns truthy on success; usually asserts via
  `__test_find_inlog('[test-marker] …')` against markers the game logs

A regression test must be seen failing on the old code before the fix (or say why it cannot be); a test that
passes on both says nothing about the bug.

Test files load from disk, so a new or edited test needs **no rebuild** — unlike
`src/scripts/*.js`, which are embedded at build time.

## Verification

Before starting any task, state how you will verify the result.
Default to the integral tests above; say so explicitly when a change cannot be covered by them.

## Git Commits

Do not add `Co-Authored-By` (Cursor, Claude, Codex, or any other AI/tool) or similar attribution to commit messages or pull request bodies. Do not include "Generated with …" lines in PR descriptions.

## Documentation

The wiki lives in `docs/wiki/`. When editing mission scripts or their data, update the corresponding wiki page:

- **Mission scripts** (`src/scripts/das/missions/m_NNN_*.das`) — if you change win criteria, starting funds, tutorial thresholds, event logic, or available buildings, update `docs/wiki/player/missions/<cityname>.html`.  
  The Developer Reference section on each mission page lists exact file paths, line numbers, and message IDs — keep those in sync.
- **Mission index** (`docs/wiki/player/missions/index.html`) — if missions are added, reordered, or their objectives change, update the corresponding table row.
- **Game messages** (`src/localization/game_messages_en.loc`) — message IDs referenced in mission pages are listed in the Developer Reference spoiler on each mission page; update them if IDs or line numbers shift.

## Project Rules (from CONTRIBUTING.md)

- Goal: exact reimplementation of original Pharaoh logic with savegame compatibility
- PRs that change game logic or major UI are declined for now
- "Enhanced edition" features planned for later — don't implement them now
- Discuss changes via GitHub Issues or Discord before opening a PR

## Source Layout

See `src/CLAUDE.md` for architecture details.

```
src/
├── building/     buildings, construction, static params
├── city/         city simulation aggregate (population, labor, finance, religion)
├── figure/       figure framework (movement, AI base, routing)
├── figuretype/   concrete figure types (cartpusher, soldier, enemy, etc.)
├── graphics/     rendering, painter (SDL2 wrapper), fonts, image atlas
├── grid/         tile map data, pathfinding, terrain, floodplain
├── window/       modal UI windows (dialogs, building info, empire)
├── widget/       persistent HUD (sidebar, top menu, minimap)
├── scenario/     mission config, events, requests, win criteria
├── editor/       scenario editor
├── io/           save/load (chunk schema), localization
├── game/         game state, main loop, resource enums
├── config/       game settings and config-archive readers
├── content/      content/asset registration and loading
├── resource/     resource type metadata
├── empire/       trade routes, empire cities
├── overlays/     city overlay rendering
├── input/        mouse, keyboard, touch, hotkeys
├── sound/        music, speech, effects, city sounds
├── net/          networking / remote services
├── events/       typed event bus infrastructure
├── app/          application shell (SDL event loop, input/HUD modules)
├── core/         utilities (CRC32, ZIP, threading, math, logging)
├── debug/        tile overlay / ImGui debug registration
├── dev/          dev tooling (console commands, event history)
├── js/           MuJS JavaScript VM integration
├── das/          daScript runtime: the game VM (das_vm.h), bindings, --das-run
├── scripts/      embedded game das (das/: figures, buildings, missions, overlays, windows) and JS (building/, city/)
├── localization/ texts of every language (*.loc: tables read as data, never run)
└── platform/     platform-specific code (Android, Vita, Switch)
```
(`bzip/`, `lame/`, `lzma/` are vendored third-party sources — don't edit them.
`mujs/` is vendored too, but it is a fork we actively modify — see `src/mujs/CLAUDE.md`.
`das/dascript/` is our modified daScript (v0.6.5), kept in sync with its own repository — see
`src/das/dascript/CLAUDE.md`.)
