#include "app/app.h"
#include "core/main_thread.h"

#include "core/encoding.h"
#include "core/stacktrace.h"
#include "core/crash_hooks.h"
#include "core/log.h"
#include "figure/figure.h"
#include "core/profiler.h"
#include "app/game.h"
#include "core/frame_hooks.h"
#include "input/scroll.h"
#include "graphics/screen.h"
#include "core/vfs/dir.h"
#include "core/vfs/script_files.h"
#include "core/vfs/vfs.h"
#include "io/gamefiles/lang.h"
#include "core/calc.h"
#include "game/game_config.h"
#include "game/localization.h"
#include "net/http_client.h"
#include "platform/app_updater.h"
#include "platform/arguments.h"
#include "platform/integral_tests.h"
#include "core/vfs/file_manager.h"
#include "platform/platform.h"
#include "platform/prefs.h"
#include "platform/screen.h"
#include "platform/script_watcher.h"
#include "platform/version.hpp"
#include "platform/options_window.h"
#include "platform/innoextract_util.h"
#include "core/xvalue.h"
#include "widget/debug_console.h"
#include "graphics/imagepak_holder.h"
#include "graphics/image.h"
#include "graphics/font.h"
#include "graphics/screenshot.h"
#include "graphics/render_stats.h"
#include "graphics/residency_atlas.h"
#include "sound/sound.h"
#include "scenario/scenario.h"
#include "core/cstring.h"
#include "core/bstring.h"
#include "renderer.h"

#include <SDL.h>

#include "platform/android/android.h"

#include <filesystem>
#include <set>

#include "imgui.h"
#include "imgui_impl_sdl2.h"
#include "imgui_impl_sdlrenderer2.h"
#include "dev/governor_report.h"
#include "dev/text_check.h"
#include "dev/imguifiledialog.h"
#include "misc/cpp/imgui_stdlib.h"

#include "dev/perfmon_nanoprofiler.h"
#include "graphics/elements/lang_text.h"
#include "graphics/elements/ui_imgui.h"

#include "das/das_vm.h"
#include "das/script_refresh.h"
#include "building/building_das.h"

static_assert(SDL_VERSION_ATLEAST(2, 0, 17));

// Soft gate: allow Pharaoh-only installs after a one-time warning.
static bool confirm_continue_without_cleopatra(pcstr data_dir) {
    auto& ix = xvalue<innoextract::settings_t>::ref();
    if (ix.missing_cleopatra_warning_accepted) {
        return true;
    }

    logs::warn("Cleopatra packs missing under %s — prompting to continue with Pharaoh-only", data_dir);

    const SDL_MessageBoxButtonData buttons[] = {
      {SDL_MESSAGEBOX_BUTTON_RETURNKEY_DEFAULT, 1, "Continue"},
      {SDL_MESSAGEBOX_BUTTON_ESCAPEKEY_DEFAULT, 0, "Quit"},
    };
    const SDL_MessageBoxData messageboxdata = {
      SDL_MESSAGEBOX_WARNING,
      nullptr,
      "Cleopatra data missing",
      ix.cleopatra_packs_warning(),
      SDL_arraysize(buttons),
      buttons,
      nullptr,
    };
    int result = 1;
    SDL_ShowMessageBox(&messageboxdata, &result);
    if (result != 1) {
        return false;
    }
    ix.missing_cleopatra_warning_accepted = true;
    return true;
}

// Engine assets shipped with Akhenaten (not from the original Pharaoh install).
static const char *const ENGINE_DATA_FILES[] = {
    "neucha.ttf",
    "pharaoh_fonts_pack.sgx",
    "pharaoh_custom_pack.sgx",
    "pharaoh_houses_pack.sgx",
};

// Abort when engine packs are missing from Data/ (or data/ on case-sensitive FS).
static void apply_arguments() {
    images().set_options({g_args.no_resource(), g_args.is_log_resources(), g_args.is_save_debug_texture()});

    fonts().internal_only = g_args.no_resource();
    fonts().custom_font = g_args.get_custom_font();

    graphics_set_screenshot_dir(g_args.get_screenshot_dir().c_str());

    auto& sound = sound_manager().options;
    sound.enabled = g_args.use_sound();
    sound.data_available = !g_args.no_resource();
    sound.log = g_args.is_log_sound();
    sound.log_event_sources = g_args.is_log_sound_events();
    sound.log_events = g_args.is_integral_tests() || sound.log || sound.log_event_sources;

    game_features::settings().set_file_backed(!g_args.is_integral_tests());
}

static bool check_engine_data_files() {
    bstring512 missing;
    int missing_count = 0;
    for (pcstr file : ENGINE_DATA_FILES) {
        const bool ok = vfs::file_exists(vfs::path("Data/", file)) || vfs::file_exists(vfs::path("data/", file));
        if (!ok) {
            if (missing_count > 0) {
                missing.append("\n");
            }
            missing.append("- Data/");
            missing.append(file);
            ++missing_count;
            logs::error("engine data missing: Data/%s", file);
        }
    }

    if (missing_count == 0) {
        return true;
    }

    bstring2048 message;
    message.printf("Akhenaten engine data files are missing (%d):\n\n%s\n\n"
                   "Akhenaten looks for them in a data/ folder next to its executable and in the "
                   "Pharaoh Data/ folder (data/ is also accepted on Linux); copy them from the "
                   "Akhenaten build \"data\" folder into one of these.",
      missing_count, missing.c_str());

    SDL_ShowSimpleMessageBox(SDL_MESSAGEBOX_ERROR, "Akhenaten data missing", message.c_str(), nullptr);
    return false;
}

class akhenaten_launcher_t {
public:
    int run(int argc, char** argv);

private:
    bool aborted = false;
    int abort_code = 0;

    static bool crash_dialog_allowed();
    static void show_crash_message(const char* title, const char* message);
    bool abort_startup(int code);
    bool init_sdl();
    bool pre_init_dir_attempt(const xstring& data_dir, pcstr lmsg);
    bool pre_init(const xstring& custom_data_dir);
    bool setup();
    bool extract_installer(bool skip_data_bootstrap);
    void prefer_complete_data_directory(bool skip_data_bootstrap);
    bool validate_data_directory(bool support_window_options, bool& options_window_shown);
    static bool load_settings(bool options_window_shown);
    bool create_window(bool options_window_shown);
    void add_scripts_folders();
    static bool startup_dialog_allowed();
    static int run_report();
    bool init_das();
    bool init_game();
    void teardown();
    void run_and_draw();
    int handle_unpack_scripts();
};

bool akhenaten_launcher_t::crash_dialog_allowed() {
    return g_args.use_crashdlg() && !g_args.is_integral_tests();
}

void akhenaten_launcher_t::show_crash_message(const char* title, const char* message) {
    platform_screen().show_error_message_box(title, message);
}

bool akhenaten_launcher_t::abort_startup(int code) {
    aborted = true;
    abort_code = code;
    return false;
}

bool akhenaten_launcher_t::init_sdl() {
    logs::info("Initializing SDL");
    Uint32 SDL_flags = SDL_INIT_VIDEO;
    SDL_flags |= platform.sdl_init_flags();

    SDL_SetHint(SDL_HINT_WINDOWS_DPI_AWARENESS, "permonitorv2");

    if (SDL_Init(SDL_flags) != 0) {
        logs::error("Could not initialize SDL: %s", SDL_GetError());
        return false;
    }

    static_assert(SDL_VERSION_ATLEAST(2, 0, 10), "SDL version too old");
    SDL_SetHint(SDL_HINT_MOUSE_TOUCH_EVENTS, "0");
    SDL_SetHint(SDL_HINT_TOUCH_MOUSE_EVENTS, "0");
    platform.post_hint_init();
    logs::info("SDL initialized");
    return true;
}

bool akhenaten_launcher_t::pre_init_dir_attempt(const xstring& data_dir, pcstr lmsg) {
    logs::info(lmsg, data_dir.c_str());
    const bool ok = vfs::platform_file_manager_set_base_path(data_dir.c_str());
    if (!ok) {
        logs::info("%s: directory not found", data_dir.c_str());
        return false;
    }

    if (!g_args.no_resource() && !g_args.no_data_check()) {
        if constexpr (platform.is_android()) {
            if (!vfs::file_exists("campaign.txt")) {
                logs::info("%s: no Pharaoh data (campaign.txt via VFS)", data_dir.c_str());
                return false;
            }
            const bool has_cleo = vfs::file_exists("Data/Expansion.sg3") || vfs::file_exists("Data/SprMain2.sg3")
                                  || vfs::file_exists("data/Expansion.sg3") || vfs::file_exists("data/SprMain2.sg3");
            if (!has_cleo && !confirm_continue_without_cleopatra(data_dir.c_str())) {
                logs::info("User declined Pharaoh-only startup");
                return abort_startup(0);
            }
        } else if (!innoextract::has_pharaoh_data(data_dir.c_str())) {
            logs::info("%s: no Pharaoh data (campaign.txt)", data_dir.c_str());
            return false;
        } else if (!innoextract::has_required_game_files(data_dir.c_str())) {
            if (!confirm_continue_without_cleopatra(data_dir.c_str())) {
                logs::info("User declined Pharaoh-only startup");
                return abort_startup(0);
            }
        }
    } else if (g_args.no_data_check()) {
        logs::info("Skipping Pharaoh/Cleopatra data checks (--nodatacheck) for %s", data_dir.c_str());
    }

    return game.check_valid();
}

bool akhenaten_launcher_t::pre_init(const xstring& custom_data_dir) {
    if (pre_init_dir_attempt(custom_data_dir, "Attempting to load game from %s") || aborted) {
        return !aborted;
    }

    // Hermetic: no fallback to the exe dir or the user pref, and no message box a headless runner would hang on.
    if (g_args.is_integral_tests()) {
        logs::error("[integraltests] data directory %s is not usable", custom_data_dir.c_str());
        return abort_startup(2);
    }

    if (pre_init_dir_attempt(".", "Attempting to load game from working directory %s") || aborted) {
        return !aborted;
    }

    if constexpr (!platform.is_android()) {
        pstr tmp_path = platform.is_macos() ? SDL_GetPrefPath("", "Akhenaten") : SDL_GetBasePath();
        xstring base_path(tmp_path);
        SDL_free(tmp_path);
        if (pre_init_dir_attempt(base_path, "Attempting to load game from base path %s") || aborted) {
            return !aborted;
        }
    }

    const char* user_dir = pref_get_gamepath();
    if (user_dir && (pre_init_dir_attempt(user_dir, "Attempting to load game from user pref %s") || aborted)) {
        return !aborted;
    }

    logs::error("Pharaoh data not found (need campaign.txt under data_directory).");
    return false;
}

bool akhenaten_launcher_t::extract_installer(bool skip_data_bootstrap) {
    if (skip_data_bootstrap || g_args.get_extract_installer().empty()) {
        return true;
    }

    xstring out_dir = g_args.get_extract_dir();
    if (out_dir.empty()) {
        out_dir = innoextract::default_extract_directory();
    }
    xstring err;
    if (!innoextract::extract_installer(g_args.get_extract_installer().c_str(), out_dir.c_str(), &err)) {
        logs::error("Installer extract failed: %s", err.empty() ? "unknown error" : err.c_str());
        SDL_ShowSimpleMessageBox(SDL_MESSAGEBOX_ERROR, "Extract failed",
          err.empty() ? "Failed to extract installer with innoextract." : err.c_str(), nullptr);
        return abort_startup(2);
    }
    xstring game_root = innoextract::find_extracted_game_path(out_dir.c_str());
    if (game_root.empty()) {
        logs::error("Extract finished but campaign.txt was not found under %s", out_dir.c_str());
        SDL_ShowSimpleMessageBox(SDL_MESSAGEBOX_ERROR, "Extract failed",
          "Extraction finished but Pharaoh data (campaign.txt) was not found.", nullptr);
        return abort_startup(2);
    }
    if (!g_args.no_data_check() && !innoextract::has_required_game_files(game_root.c_str())) {
        // game_root already has campaign.txt (from find_extracted_game_path).
        if (!confirm_continue_without_cleopatra(game_root.c_str())) {
            logs::info("User declined Pharaoh-only extracted data");
            return abort_startup(0);
        }
    }
    g_args.set_data_directory(game_root.c_str());
    arguments::store(g_args);
    logs::info("Using extracted Pharaoh data at %s", game_root.c_str());
    return true;
}

// Prefer a usable data directory: cfg may still point at an old/demo extract.
// 1) keep current if complete
// 2) else Steam Pharaoh + Cleopatra
// 3) else use existing PharaohData, or ask to unpack Installer/ (cwd / next to exe)
void akhenaten_launcher_t::prefer_complete_data_directory(bool skip_data_bootstrap) {
    if (skip_data_bootstrap || g_args.no_data_check() || !g_args.get_extract_installer().empty()) {
        return;
    }

    if (!innoextract::has_required_game_files(g_args.get_data_directory().c_str())) {
        // Prefer Steam Cleopatra only when the configured path has no usable Pharaoh data.
        if (!innoextract::has_pharaoh_data(g_args.get_data_directory().c_str())) {
            const xstring steam_data = innoextract::find_steam_pharaoh_dir();
            if (!steam_data.empty() && innoextract::has_required_game_files(steam_data.c_str())) {
                g_args.set_data_directory(steam_data.c_str());
                arguments::store(g_args);
                logs::info("Using Steam Pharaoh data at %s", steam_data.c_str());
            }
        }
    }

    if (!innoextract::has_required_game_files(g_args.get_data_directory().c_str())) {
        // Prefer a local/extracted tree only when the configured path has no Pharaoh data.
        // Do not replace a working Pharaoh-only install with another folder.
        if (!innoextract::has_pharaoh_data(g_args.get_data_directory().c_str())
            && innoextract::installer_pending_bootstrap().empty()) {
            xstring err;
            xstring local_root = innoextract::try_bootstrap_pharaoh_data(&err);
            if (!local_root.empty()) {
                g_args.set_data_directory(local_root.c_str());
                arguments::store(g_args);
                logs::info("Using local PharaohData at %s", local_root.c_str());
            } else if (!err.empty()) {
                logs::warn("Local PharaohData bootstrap: %s", err.c_str());
            }
        }
    }
}

bool akhenaten_launcher_t::validate_data_directory(bool support_window_options, bool& options_window_shown) {
    if (pcstr initial_user_dir = platform.request_initial_data_directory()) {
        g_args.set_data_directory(initial_user_dir);
    }
    bool again = platform.is_android();

    while (!pre_init(g_args.get_data_directory())) {
        if (aborted) {
            return false;
        }
        platform.append_startup_log("Startup: folder validation failed");
        if constexpr (platform.is_ios()) {
            SDL_ShowSimpleMessageBox(SDL_MESSAGEBOX_ERROR, "Pharaoh data required",
              "Akhenaten needs the original Pharaoh game files (campaign.txt).\n\n"
              "A full Pharaoh + Cleopatra install is recommended.\n"
              "Copy the Pharaoh game folder into Akhenaten's folder in the Files app "
              "(On My iPhone / On My iPad), then press OK.",
              nullptr);
            if (pcstr documents_dir = platform.request_initial_data_directory()) {
                g_args.set_data_directory(documents_dir);
            }
        } else {
            SDL_ShowSimpleMessageBox(SDL_MESSAGEBOX_ERROR, "Pharaoh data required",
              "Akhenaten needs the original Pharaoh game files (campaign.txt).\n\n"
              "A full Pharaoh + Cleopatra install is recommended.\n"
              "Point data_directory to a Pharaoh install, or place a GOG/Inno "
              "Setup.exe under Installer/ in the launch directory (or next to akhenaten.exe).",
              nullptr);
        }

        if constexpr (platform.is_android()) {
            if (again) {
                const SDL_MessageBoxButtonData buttons[] = {{SDL_MESSAGEBOX_BUTTON_RETURNKEY_DEFAULT, 1, "OK"},
                  {SDL_MESSAGEBOX_BUTTON_ESCAPEKEY_DEFAULT, 0, "Cancel"}};
                const SDL_MessageBoxData messageboxdata = {SDL_MESSAGEBOX_WARNING, NULL, "Wrong folder selected",
                  "The selected folder is not a proper Pharaoh folder.\n\n"
                  "Please select a path directly from either the internal storage "
                  "or the SD card, otherwise the path may not be recognised.\n\n"
                  "Press OK to select another folder or Cancel to exit.",
                  SDL_arraysize(buttons), buttons, NULL};
                int result;
                SDL_ShowMessageBox(&messageboxdata, &result);
                if (!result) {
                    return abort_startup(-2);
                }
            }
            again = true;
            pcstr user_dir = android_show_pharaoh_path_dialog(again);
            if (!user_dir || !*user_dir) {
                platform.append_startup_log("Startup: no folder selected after retry");
                return abort_startup(-2);
            }
            platform.append_startup_log("Startup: retry folder selected");
            g_args.set_data_directory(user_dir);
        }

        if (support_window_options) {
            show_options_window(g_args);
            options_window_shown = true;
        }
    }
    return !aborted;
}

bool akhenaten_launcher_t::load_settings(bool options_window_shown) {
    const bool loaded = !options_window_shown && try_load_game_features(g_args.get_data_directory().c_str());
    game_features::apply_cli(g_args.features_profile(), g_args.get_game_config_cli_overrides());

    const int game_speed = game_features::gameopt_game_speed.to_int();
    game_features::gameopt_game_speed.set((int)calc_bound(game_speed, 10, 1000));
    return loaded;
}

bool akhenaten_launcher_t::create_window(bool options_window_shown) {
    vec2i conf_size = {0, 0};
    if (load_settings(options_window_shown)) {
        conf_size = game_features::gameopt_display_size.to_vec2i();
        if (conf_size.x > 0 && conf_size.y > 0 && !g_args.window_size_from_cli()) {
            g_args.set_window_size(conf_size);
        }
    } else if (options_window_shown || g_args.config_file_exists()) {
        game_features::gameopt_display_size.set(g_args.get_window_size());
    }

    if (!platform_screen().create("Akhenaten", g_args.get_renderer(), g_args.is_fullscreen(),
          g_args.get_display_scale_percentage(), g_args.get_window_size())) {
        logs::info("Exiting: SDL create window failed");
        return abort_startup(-2);
    }
    if (conf_size.x > 0 && conf_size.y > 0) {
        game_features::gameopt_display_size.set(conf_size);
    }

    // The window was created from the cfg/CLI mode; keep the in-game flag in step with it.
    game_features::gameopt_fullscreen.set(g_args.is_fullscreen());
    if (g_args.has_window_pos()) {
        const auto& pos = g_args.get_window_pos();
        platform_screen().move(pos.x, pos.y);
    }
    return true;
}

// Script folders, first match wins: --mixed, then Scripts/ in the data dir and in the working dir,
// then the embedded scripts. A Scripts/ folder counts only when --unpack_scripts wrote it for this
// very build: an old unpack would otherwise shadow newer embedded scripts forever.
// Integral tests use only --mixed and the embedded scripts.
void akhenaten_launcher_t::add_scripts_folders() {
    const vfs::path mixed(g_args.get_scripts_directory().c_str());
    vfs::script_files().add_folder(mixed);
    const vfs::path beside(mixed, "/..");
    if (!mixed.empty() && vfs::is_directory(vfs::path(beside, "/", localization_t::text_folder.data()))) {
        vfs::script_files().add_folder(beside);
    }

    auto add_unpacked_scripts_folder = [](const vfs::path& folder) {
        if (g_args.is_integral_tests()) {
            return;
        }
        if (!platform.is_android() && !vfs::is_directory(folder.c_str())) {
            return;
        }
        xstring version;
        if (vfs::scripts_folder_matches_build(folder.c_str(), version)) {
            vfs::script_files().add_folder(folder);
            logs::info("[scripts] using unpacked scripts in %s", folder.c_str());
            return;
        }
        if (platform.is_android() && version.empty()) {
            return;
        }
        logs::warn("[scripts] ignoring %s: unpacked by %s, this is %s; run --unpack_scripts again or use --mixed",
          folder.c_str(), version.empty() ? "an unknown version" : version.c_str(), get_version().c_str());
    };

    vfs::path scripts_base_path(vfs::SCRIPTS_FOLDER);
    if constexpr (!platform.is_android()) {
        pcstr base_path = vfs::platform_file_manager_get_base_path();
        scripts_base_path = vfs::path(base_path, "/", vfs::SCRIPTS_FOLDER);
    }
    add_unpacked_scripts_folder(scripts_base_path);
    if constexpr (!platform.is_android()) {
        add_unpacked_scripts_folder(vfs::SCRIPTS_FOLDER);
    }
}

int akhenaten_launcher_t::run_report() {
    if (!g_args.get_das_run().empty()) {
        return das_vm().run_file(g_args.get_das_run().c_str());
    }
    return text_check_t().run(g_args.get_check_texts().c_str());
}

bool akhenaten_launcher_t::startup_dialog_allowed() {
    return crash_dialog_allowed() && !g_args.is_report_run();
}

bool akhenaten_launcher_t::init_das() {
    constexpr size_t shown_error_length = 700;

    const xstring& folder = g_args.get_scripts_directory();
    const e_das_load result = das_vm().init(folder.c_str());
    if (result == DAS_LOAD_OK) {
        return true;
    }

    const std::string error = das_vm().load_error().substr(0, shown_error_length);
    bstring2048 message;
    if (result == DAS_LOAD_BUILTIN && startup_dialog_allowed()) {
        message.printf("The das scripts in %s have an error, the game uses the built-in ones instead.\n\n%s\n\n"
                       "The log has the full text.",
          folder.c_str(), error.c_str());
        show_crash_message("Script error", message.c_str());
        return true;
    }
    if (result == DAS_LOAD_BUILTIN && !g_args.is_integral_tests()) {
        return true;
    }

    logs::error("Exiting: das scripts failed to load");
    das_vm().shutdown();
    if (startup_dialog_allowed()) {
        message.printf("The built-in das scripts of this build are broken, the game cannot start.\n\n%s\n\n"
                       "The log has the full text.",
          error.c_str());
        show_crash_message("Script error", message.c_str());
    }
    return false;
}

bool akhenaten_launcher_t::init_game() {
    platform.append_startup_log("Startup: das_vm init");
    if (!init_das()) {
        return abort_startup(2);
    }
    building_das_register_models();

    platform.append_startup_log("Startup: scripts");
    script_refresh().sync();
#if !defined(GAME_PLATFORM_ANDROID)
    const xstring& folder = g_args.get_scripts_directory();
    if (vfs::file_exists(vfs::path(folder.c_str(), "/main.das"))) {
        script_watcher_start(folder.c_str());
    }
#endif

    time_set_millis(SDL_GetTicks());
    game_opts opts = g_args.use_sound() ? game_opt_sound : game_opt_none;
    platform.append_startup_log("Startup: game_init");

    if (g_args.is_integral_tests()) {
        std::error_code ec;
        const auto user_data = std::filesystem::absolute(std::filesystem::path(platform.user_directory()), ec);
        vfs::set_user_data_folder(user_data.generic_string().c_str());
        logs::info("[integraltests] saves go to %s, editor maps to %s", vfs::save_folder().c_str(),
          vfs::user_maps_folder().c_str());
    }

    if (!game_init(opts)) {
        platform.append_startup_log("Startup: game_init failed");
        logs::info("Exiting: game init failed");
        return abort_startup(2);
    }

    platform.append_startup_log("Startup: config refresh");
    if (!script_refresh().sync()) {
        script_refresh().load_configs();
    }
    scenario().init_starting_kingdom();

    if (!!game_features::graphics_atlas_render) {
        res_atlas::set_render(true);
    }

    if constexpr (platform.is_emscripten()) {
        game_features::gameopt_language = "en";
    } else if (!g_args.get_language().empty()) {
        logs::info("Language set from command line: %s", g_args.get_language().c_str());
        game_features::gameopt_language = g_args.get_language();
        game.reload_language();
    }
    return true;
}

bool akhenaten_launcher_t::setup() {
    platform.setup_begin();
    platform.init_timers();

    logs::info("Akhenaten version %s", get_version().c_str());

    if (!init_sdl()) {
        logs::error("Exiting: SDL init failed");
        return abort_startup(-1);
    }

    initialize_frame_string_allocator();

    platform.init_callback();

    if constexpr (platform.is_android()) {
        g_args.set_data_directory("");
    }

    const bool skip_data_bootstrap = g_args.is_integral_tests() || g_args.no_resource() || platform.is_android()
                                     || platform.is_emscripten() || platform.is_ios();

    // Optional: extract Pharaoh data from an Inno/GOG installer before path validation.
    if (!extract_installer(skip_data_bootstrap)) {
        return false;
    }
    prefer_complete_data_directory(skip_data_bootstrap);

    // Show configuration window if --config is set or akhenaten.cfg is missing (--noconfig-window skips).
    // Also open it when a local Installer/*.exe is waiting so the user can confirm unpack there.
    // Skip in integral-tests mode: the dialog would block forever in a headless CI runner,
    // and SDL_CreateRenderer there fails because the dummy video driver doesn't support
    // SDL_RENDERER_ACCELERATED, which is what options_window.cpp requests.
    const bool support_window_options
      = !(platform.is_android() || platform.is_emscripten() || platform.is_ios() || g_args.is_integral_tests());
    const bool pending_installer = !skip_data_bootstrap && !g_args.no_data_check()
                                   && g_args.get_extract_installer().empty()
                                   && !innoextract::installer_pending_bootstrap().empty()
                                   && !innoextract::has_pharaoh_data(g_args.get_data_directory().c_str());
    bool options_window_shown = false;
    if (support_window_options && (g_args.should_show_startup_config_window() || pending_installer)) {
        show_options_window(g_args);
        options_window_shown = true;
    }

    // pre-init engine: assert game directory, pref files, etc.
    g_app.setup();
    if (!validate_data_directory(support_window_options, options_window_shown)) {
        return false;
    }

    // Options window may enable --integraltests / --no-resource after skip_data_bootstrap
    // was computed — re-check live args here.
    const bool skip_engine_data
      = g_args.is_integral_tests() || g_args.no_resource() || platform.is_android() || platform.is_emscripten();
    if (!skip_engine_data && !check_engine_data_files()) {
        logs::error("Exiting: Akhenaten engine data files missing");
        return abort_startup(2);
    }

    apply_arguments();

    if (!create_window(options_window_shown)) {
        return false;
    }

    // After the window exists (required for cursor init on Nintendo Switch).
    g_app.register_modules();

    add_scripts_folders();
    return init_game();
}

void akhenaten_launcher_t::teardown() {
    logs::info("Exiting game");
    http_close();
    game.exit();
    das_vm().shutdown();
    platform_screen().destroy();
    SDL_Quit();
}

void akhenaten_launcher_t::run_and_draw() {
    {
        NANO_PROFILE_SCOPE("_Frame");

        OZZY_PROFILER_BEGIN_FRAME();
        render_stats::frame_begin();
        reset_frame_string_allocator();

        time_millis time_before_run = SDL_GetTicks();
        time_set_millis(time_before_run);

        game_imgui_overlay_begin_frame();

        {
            NANO_PROFILE_SCOPE("_GameUpdate");
            render_stats::phase_scope phase(render_stats::phase_update);
            game.update();
        }

        {
            render_stats::phase_scope phase(render_stats::phase_assets);
            images().pump();
        }

        Uint32 time_between_run_and_draw = SDL_GetTicks();

        {
            NANO_PROFILE_SCOPE("_SoundUpdate");
            render_stats::phase_scope phase(render_stats::phase_sound);
            sound_manager().begin_frame();
        }

        {
            NANO_PROFILE_SCOPE("_GameDraw");
            {
                render_stats::phase_scope phase(render_stats::phase_window);
                game.frame_begin();
            }
            {
                render_stats::phase_scope phase(render_stats::phase_sound);
                game.city_sounds_frame_begin();
            }
            render_stats::phase_scope phase(render_stats::phase_input);
            game.handle_input_frame();
        }
        render_stats::frame_draw_done();
        Uint32 time_after_draw = SDL_GetTicks();

        frame_events().on_frame_phase_ms.run((double)(time_between_run_and_draw - time_before_run),
          (double)(time_after_draw - time_between_run_and_draw));

        {
            NANO_PROFILE_SCOPE("_HUD");
            render_stats::phase_scope phase(render_stats::phase_hud);
            hud_end_context_t hud_ctx = {
              time_before_run,
              time_between_run_and_draw,
              time_after_draw,
            };
            g_app.handle_hud_end(&hud_ctx);
        }

        {
            NANO_PROFILE_SCOPE("_DebugUI");
            render_stats::phase_scope phase(render_stats::phase_debug);
            game_debug_cli_draw();
            frame_events().on_debug_ui_draw.run();
            game_debug_terrain_paint_draw();
        }

        {
            NANO_PROFILE_SCOPE("_ImGuiRender");
            render_stats::phase_scope phase(render_stats::phase_imgui);
            game_imgui_overlay_draw();
        }

        {
            NANO_PROFILE_SCOPE("_Present");
            {
                render_stats::phase_scope phase(render_stats::phase_atlas);
                frame_events().on_pre_present.run();
            }
            render_stats::phase_scope phase(render_stats::phase_present);
            platform_renderer_render();
        }
        render_stats::frame_end();

        game.frame_end();
    }

    logs::tick();
    script_refresh().frame_end();
    frame_events().on_serial_part.run();
}

int akhenaten_launcher_t::handle_unpack_scripts() {
    xstring scripts_path = vfs::platform_unpack_scripts();
    if (!scripts_path.empty()) {
        logs::info("Scripts unpacked successfully to: %s", scripts_path.c_str());
        return 0;
    }
    logs::error("Failed to unpack scripts");
    return 1;
}

int akhenaten_launcher_t::run(int argc, char** argv) {
    main_thread::set();
    g_args.parse(argc, argv);

    if (g_args.no_mouse() || g_args.is_integral_tests()) {
        scroll_state().set_edge_input(false);
    }

    crash_hooks().dialog_allowed = crash_dialog_allowed;
    crash_hooks().show_message = show_crash_message;
    crashhandler_install();

    logs::initialize();
    game_debug_cli_attach_log_sink();

    if (const xstring report = g_args.get_str("governor_report"); !report.empty()) {
        const std::string files = report.c_str();
        const size_t bar = files.find('|');
        const std::string second = bar == std::string::npos ? std::string() : files.substr(bar + 1);
        return governor_report_t().run(files.substr(0, bar).c_str(), second.c_str());
    }

    if (const int jobs = integral_tests_parallel_jobs()) {
        return run_integral_tests_parallel(argc, argv, jobs);
    }

    if (!setup()) {
        return abort_code;
    }

    if (g_args.should_unpack_scripts()) {
        const int unpack_rc = handle_unpack_scripts();
        teardown();
        return unpack_rc;
    }

    g_app.run_frame = [this] { run_and_draw(); };

    touch_input().clear_all();

    game_imgui_overlay_init();
    g_app.subscribe_events();
    platform.append_startup_log("Startup: language reload");

    localization().set_language(game_features::gameopt_language.to_string());

    platform.append_startup_log("Startup: first frame");
    run_and_draw();
    platform.append_startup_log("Startup: first frame done");
    platform.hide_startup_log();

    if (g_args.is_report_run()) {
        const int report_rc = run_report();
        ui::imgui_shutdown();
        game_imgui_overlay_destroy();
        teardown();
        return report_rc;
    }

    int integral_rc = EXIT_SUCCESS;
    if (g_args.is_integral_tests()) {
        integral_rc = run_integral_tests();
        if (!g_args.integraltest_keep()) {
            ui::imgui_shutdown();
            game_imgui_overlay_destroy();
            teardown();
            return integral_rc;
        }
        logs::info("[integraltests] keep: suite finished (rc=%d), leaving window open", integral_rc);
    }

    app_updater_start(argc, argv);

    platform.run_main_loop([]() { g_app.pump_one_frame(); }, []() { return !g_app.quit; });

    ui::imgui_shutdown();
    game_imgui_overlay_destroy();

    teardown();
    app_updater_finish();

    return g_args.is_integral_tests() ? integral_rc : EXIT_SUCCESS;
}

int main(int argc, char** argv) {
    akhenaten_launcher_t launcher;
    return launcher.run(argc, argv);
}
