#include "platform/options_window.h"

#include "platform/arguments.h"
#include "platform/innoextract_util.h"
#include "platform/integral_tests.h"
#include "platform/platform.h"
#include "platform/prefs.h"
#include "core/xvalue.h"
#include "platform/renderer.h"
#include "platform/version.hpp"
#include "core/archive.h"
#include "core/bstring.h"
#include "core/log.h"
#include "core/settings_vars.h"
#include "game/game_config.h"
#include "js/js_defines.h"
#include "core/vfs/vfs.h"

#include <SDL.h>
#include "imgui.h"
#include "imgui_impl_sdl2.h"
#include "imgui_impl_sdlrenderer2.h"
#include "dev/imguifiledialog.h"
#include "misc/cpp/imgui_stdlib.h"
#include "mujs/mujs.h"
#include "mujs/jsi.h"
#include "js/js.h"

#include <algorithm>
#include <cctype>
#include <cmath>
#include <cstdlib>
#include <cstring>
#include <string>
#include <unordered_map>
#include <variant>

namespace {

constexpr int BASE_CONFIG_WINDOW_W = 1280;
constexpr int BASE_CONFIG_WINDOW_H = 720;
constexpr pcstr CONF_FILENAME = "akhenaten.conf";

void js_conf_panic(js_State *J) {
    logs::error("MuJS panic in settings conf: %s", js_toxstring(J, -1).c_str());
}

void js_conf_log_info(js_State *J) {
    if (!J->isundefined(1)) {
        logs::info("%s", js_toxstring(J, 1).c_str());
    }
    J->pushundefined();
}

js_State *create_conf_vm() {
    js_State *J = js_newstate(nullptr, nullptr, JS_STRICT);
    js_atpanic(J, js_conf_panic);
    REGISTER_GLOBAL_FUNCTION(J, js_conf_log_info, "log_info", 1);
    return J;
}

struct conf_vm_scope {
    js_State *J = nullptr;
    void *prev_arch = nullptr;

    explicit conf_vm_scope(js_State *state) : J(state), prev_arch(g_config_arch.state) {
        g_config_arch = {J};
    }

    ~conf_vm_scope() {
        g_config_arch = {prev_arch};
        if (J) {
            js_freestate(J);
            J = nullptr;
        }
    }

    conf_vm_scope(const conf_vm_scope &) = delete;
    conf_vm_scope &operator=(const conf_vm_scope &) = delete;
};

void push_setting_to_js(const xstring &key, const setting_variant &value) {
    switch (value.index()) {
    case setting_bool:
        g_config_arch.w_property("game_settings", key.c_str(), std::get<bool>(value));
        break;
    case setting_float:
        g_config_arch.w_property("game_settings", key.c_str(), std::get<float>(value));
        break;
    case setting_vec2i:
        g_config_arch.w_property("game_settings", key.c_str(), std::get<vec2i>(value));
        break;
    case setting_string:
        g_config_arch.w_property("game_settings", key.c_str(), std::get<xstring>(value));
        break;
    default:
        break;
    }
}

bool load_settings_file(pcstr path) {
    if (!path || !*path) {
        return false;
    }

    vfs::reader fp = vfs::file_open(path, "rb");
    if (!fp) {
        return false;
    }

    js_State *J = create_conf_vm();
    conf_vm_scope scope(J);

    std::string content((const char*)fp->data(), fp->size());
    if (js_dostring(J, content.c_str()) != 0) {
        logs::warn("Failed to evaluate settings file %s", path);
        return false;
    }

    game_features::settings().load_global("game_settings");
    logs::info("Loaded settings from %s", path);
    return true;
}

bool save_settings_file(pcstr path) {
    if (!path || !*path) {
        return false;
    }

    js_State *J = create_conf_vm();
    conf_vm_scope scope(J);

    if (js_dostring(J, "var game_settings = {}") != 0) {
        logs::error("Unable to create game_settings object for %s", path);
        return false;
    }

    auto &settings = game_features::settings();
    settings.foreach_vars([] (xstring key, const setting_variant &value) {
        push_setting_to_js(key, value);
    });
    settings.mark_dirty();
    settings.sync_global(path, "game_settings");
    logs::info("Saved settings to %s", path);
    return true;
}

void sync_display_options_from_args(const Arguments &args) {
    const vec2i size = args.get_window_size();
    if (size.x > 0 && size.y > 0) {
        game_features::gameopt_display_size.set(size);
    }
    game_features::gameopt_fullscreen.set(args.is_fullscreen());
}

float parse_positive_float_env(pcstr name) {
    pcstr value = SDL_getenv(name);
    if (!value || !*value) {
        return 0.0f;
    }

    char *end = nullptr;
    const float parsed = std::strtof(value, &end);
    if (end == value || !std::isfinite(parsed) || parsed <= 0.0f) {
        return 0.0f;
    }
    return parsed;
}

float get_ui_scale_for_display(int display_index) {
    float scale = 1.0f;

    // ImGui helper: uses SDL DPI on most platforms, but always returns 1.0 on macOS.
    const float imgui_scale = ImGui_ImplSDL2_GetContentScaleForDisplay(display_index);
    if (imgui_scale > 0.0f && std::isfinite(imgui_scale)) {
        scale = std::max(scale, imgui_scale);
    }

    // Query SDL DPI on all platforms (including macOS, which ImGui skips on purpose).
    float dpi = 0.0f;
    if (SDL_GetDisplayDPI(display_index, &dpi, nullptr, nullptr) == 0 && dpi > 0.0f) {
        scale = std::max(scale, dpi / 96.0f);
    }

    if constexpr (platform.is_linux()) {
        // Wayland/XWayland/Flatpak often report 96 DPI while the DE scale is >100%.
        for (pcstr key : {"GDK_SCALE", "QT_SCALE_FACTOR", "ELM_SCALE"}) {
            const float env_scale = parse_positive_float_env(key);
            if (env_scale > 0.0f) {
                scale = std::max(scale, env_scale);
            }
        }
        if (const float gdk_dpi_scale = parse_positive_float_env("GDK_DPI_SCALE"); gdk_dpi_scale > 1.0f) {
            scale = std::max(scale, gdk_dpi_scale);
        }
    }

    if constexpr (platform.is_steamdeck()) {
        scale = std::max(scale, 1.5f);
    }

    SDL_DisplayMode desktop{};
    if (SDL_GetDesktopDisplayMode(display_index, &desktop) == 0 && desktop.w > 0 && desktop.h > 0) {
        const int max_dim = std::max(desktop.w, desktop.h);
        if (desktop.h >= 2160 || max_dim >= 3840) {
            scale = std::max(scale, 2.0f);
        } else if (desktop.h >= 1440 || max_dim >= 2560) {
            scale = std::max(scale, 1.5f);
        }
    }

    return std::clamp(scale, 1.0f, 3.0f);
}

float fit_ui_scale_to_display(int display_index, float ui_scale) {
    SDL_DisplayMode desktop{};
    if (SDL_GetDesktopDisplayMode(display_index, &desktop) != 0 || desktop.w <= 0 || desktop.h <= 0) {
        return ui_scale;
    }

    const float fit_w = desktop.w * 0.9f / BASE_CONFIG_WINDOW_W;
    const float fit_h = desktop.h * 0.9f / BASE_CONFIG_WINDOW_H;
    return std::clamp(std::min({ui_scale, fit_w, fit_h}), 1.0f, 3.0f);
}

float refine_ui_scale_from_renderer(SDL_Window *window, SDL_Renderer *renderer, float current_scale) {
    int window_w = 0;
    int window_h = 0;
    int output_w = 0;
    int output_h = 0;
    SDL_GetWindowSize(window, &window_w, &window_h);
    if (window_w <= 0 || window_h <= 0) {
        return current_scale;
    }
    if (SDL_GetRendererOutputSize(renderer, &output_w, &output_h) != 0 || output_w <= 0 || output_h <= 0) {
        return current_scale;
    }

    const float fb_scale = std::max(static_cast<float>(output_w) / static_cast<float>(window_w),
      static_cast<float>(output_h) / static_cast<float>(window_h));
    if (!std::isfinite(fb_scale) || fb_scale <= 1.01f) {
        return current_scale;
    }

    return std::clamp(std::max(current_scale, fb_scale), 1.0f, 3.0f);
}

void compute_config_window_size(int display_index, float ui_scale, int *out_w, int *out_h) {
    int window_w = static_cast<int>(BASE_CONFIG_WINDOW_W * ui_scale);
    int window_h = static_cast<int>(BASE_CONFIG_WINDOW_H * ui_scale);

    SDL_DisplayMode desktop{};
    if (SDL_GetDesktopDisplayMode(display_index, &desktop) == 0) {
        window_w = std::min(window_w, static_cast<int>(desktop.w * 0.9f));
        window_h = std::min(window_h, static_cast<int>(desktop.h * 0.9f));
    }

    *out_w = std::max(window_w, 640);
    *out_h = std::max(window_h, 480);
}

void apply_imgui_ui_scale(float ui_scale) {
    // ScaleAllSizes is cumulative — reset to defaults before re-applying.
    ImGui::GetStyle() = ImGuiStyle();
    ImGui::StyleColorsDark();
    ImGui::GetStyle().ScaleAllSizes(ui_scale);
    ImGui::GetIO().FontGlobalScale = ui_scale;
}

bool feature_matches_filter(const game_features::game_feature *feature, const std::string &filter) {
    if (filter.empty()) {
        return true;
    }

    auto contains_ci = [] (pcstr haystack, const std::string &needle) {
        if (!haystack || !*haystack) {
            return false;
        }
        std::string lower_hay = haystack;
        std::string lower_needle = needle;
        std::transform(lower_hay.begin(), lower_hay.end(), lower_hay.begin(),
          [] (unsigned char c) { return static_cast<char>(std::tolower(c)); });
        std::transform(lower_needle.begin(), lower_needle.end(), lower_needle.begin(),
          [] (unsigned char c) { return static_cast<char>(std::tolower(c)); });
        return lower_hay.find(lower_needle) != std::string::npos;
    };

    if (contains_ci(feature->name.c_str(), filter)) {
        return true;
    }
    return contains_ci(feature->text.c_str(), filter);
}

void draw_game_features_section(std::string &filter) {
    ImGui::Text("Game features:");
    ImGui::SameLine();
    ImGui::SetNextItemWidth(ImGui::GetContentRegionAvail().x - 80.0f);
    ImGui::InputTextWithHint("##features_filter", "Filter...", &filter);
    ImGui::SameLine();
    if (ImGui::Button("Clear##features")) {
        filter.clear();
    }

    ImGui::BeginChild("FeaturesList", ImVec2(0, 0), ImGuiChildFlags_Borders);
    for (auto *feature : game_features::all()) {
        if (feature->type() != setting_bool) {
            continue;
        }
        // Skip internal options without localization text (gameopt_* runtime state).
        if (feature->text.empty()) {
            continue;
        }
        if (!feature_matches_filter(feature, filter)) {
            continue;
        }

        bool value = feature->to_bool();
        if (ImGui::Checkbox(feature->name.c_str(), &value)) {
            feature->set(value);
        }
        if (ImGui::IsItemHovered() && !feature->text.empty()) {
            ImGui::SetTooltip("%s", feature->text.c_str());
        }
    }
    ImGui::EndChild();
}

pcstr test_file_basename(pcstr path) {
    if (!path || !*path) {
        return "";
    }
    pcstr basename = path;
    for (pcstr p = path; *p; ++p) {
        if (*p == '/' || *p == '\\') {
            basename = p + 1;
        }
    }
    return basename;
}

std::string test_file_stem(pcstr path) {
    std::string name = test_file_basename(path);
    const auto dot = name.find_last_of('.');
    if (dot != std::string::npos) {
        name.resize(dot);
    }
    return name;
}

bool test_matches_filter(pcstr path, const std::string &filter) {
    if (filter.empty()) {
        return true;
    }
    std::string hay = test_file_basename(path);
    std::string needle = filter;
    std::transform(hay.begin(), hay.end(), hay.begin(),
      [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
    std::transform(needle.begin(), needle.end(), needle.begin(),
      [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
    return hay.find(needle) != std::string::npos;
}

void apply_integral_test_launch_args(Arguments &args, pcstr only_filter, bool keep_open) {
    args.set_integral_tests(true);
    args.set_integraltest_only(only_filter ? only_filter : "");
    args.set_integraltest_keep(keep_open);
    args.set_no_resource(true);
    args.set_no_logo(true);
    args.set_use_sound(false);
    args.set_window_mode(true);
    args.set_window_size({800, 600});
}

// Returns true when the caller should close the options window and start the game/tests.
bool draw_integral_tests_section(Arguments &args, std::string &filter, int &selected_idx,
  const hvector<xstring, 16> &tests, bool &keep_open) {
    ImGui::Text("Integral tests (%d):", (int)tests.size());
    ImGui::SameLine();
    ImGui::SetNextItemWidth(ImGui::GetContentRegionAvail().x - 80.0f);
    ImGui::InputTextWithHint("##tests_filter", "Filter...", &filter);
    ImGui::SameLine();
    if (ImGui::Button("Clear##tests")) {
        filter.clear();
    }
    ImGui::Checkbox("Keep open after tests", &keep_open);

    ImGui::BeginChild("TestsList", ImVec2(0, -36.0f), ImGuiChildFlags_Borders);
    if (tests.empty()) {
        ImGui::TextDisabled("No tests/*.das or tests/*.js found (run from repo root or build/).");
    } else {
        int visible_i = 0;
        for (int i = 0; i < (int)tests.size(); ++i) {
            if (!test_matches_filter(tests[i].c_str(), filter)) {
                continue;
            }
            const bool selected = (selected_idx == i);
            if (ImGui::Selectable(test_file_basename(tests[i].c_str()), selected)) {
                selected_idx = i;
            }
            if (selected) {
                ImGui::SetItemDefaultFocus();
            }
            ++visible_i;
        }
        if (visible_i == 0) {
            ImGui::TextDisabled("No tests match filter.");
        }
    }
    ImGui::EndChild();

    const bool have_selection = selected_idx >= 0 && selected_idx < (int)tests.size();
    if (!have_selection) {
        ImGui::BeginDisabled();
    }
    if (ImGui::Button("Run selected test")) {
        apply_integral_test_launch_args(args, test_file_stem(tests[selected_idx].c_str()).c_str(), keep_open);
        return true;
    }
    if (!have_selection) {
        ImGui::EndDisabled();
    }
    ImGui::SameLine();
    if (ImGui::Button("Run all tests")) {
        apply_integral_test_launch_args(args, "", keep_open);
        return true;
    }
    return false;
}

void push_changed_feature_overrides(Arguments &args,
  const std::unordered_map<std::string, bool> &snapshot) {
    for (auto *feature : game_features::all()) {
        if (feature->type() != setting_bool) {
            continue;
        }
        if (feature->text.empty()) {
            continue;
        }

        const bool current = feature->to_bool();
        const auto it = snapshot.find(feature->name.c_str());
        if (it != snapshot.end() && it->second == current) {
            continue;
        }

        args.add_game_config_cli_override(feature->name, current ? "true" : "false");
    }
}

} // namespace

bool try_load_game_features(pcstr data_directory) {
    bstring512 path;
    if (data_directory && *data_directory) {
        path.printf("%s/%s", data_directory, CONF_FILENAME);
        if (load_settings_file(path.c_str())) {
            return true;
        }
    }

    path.printf("%s/%s", platform.user_directory(), CONF_FILENAME);
    if (load_settings_file(path.c_str())) {
        return true;
    }

    return load_settings_file(CONF_FILENAME);
}

void try_save_game_features(pcstr data_directory) {
    bstring512 path;
    if (data_directory && *data_directory) {
        path.printf("%s/%s", data_directory, CONF_FILENAME);
        if (save_settings_file(path.c_str())) {
            return;
        }
    }

    path.printf("%s/%s", platform.user_directory(), CONF_FILENAME);
    if (save_settings_file(path.c_str())) {
        return;
    }

    save_settings_file(CONF_FILENAME);
}

void show_options_window(Arguments& args) {
#if defined(_WIN32)
    auto const window_flags = SDL_WINDOW_RESIZABLE | SDL_WINDOW_ALLOW_HIGHDPI;
#else
    // SDL_WINDOW_ALLOW_HIGHDPI breaks mouse coordinates on macOS and Linux/Wayland compositors.
    auto const window_flags = SDL_WINDOW_RESIZABLE;
#endif

    const bool touch_mouse_events = SDL_GetHintBoolean(SDL_HINT_TOUCH_MOUSE_EVENTS, SDL_TRUE);
    const bool text_input = SDL_IsTextInputActive() == SDL_TRUE;
    SDL_SetHint(SDL_HINT_TOUCH_MOUSE_EVENTS, "1");

    const int display_index = 0;
    const float display_scale = get_ui_scale_for_display(display_index);
    float ui_scale = fit_ui_scale_to_display(display_index, display_scale);

    int window_w = 0;
    int window_h = 0;
    compute_config_window_size(display_index, ui_scale, &window_w, &window_h);

    SDL_Window* platform_window = SDL_CreateWindow("Akhenaten: configuration", SDL_WINDOWPOS_CENTERED,
      SDL_WINDOWPOS_CENTERED, window_w, window_h, window_flags);

    SDL_Renderer* renderer = SDL_CreateRenderer(platform_window, -1, SDL_RENDERER_PRESENTVSYNC | SDL_RENDERER_ACCELERATED);
    if (renderer == nullptr) {
        logs::info("Error creating SDL_Renderer!");
        exit(-1);
    }

    // On Windows HiDPI, drawable/window ratio is the reliable scale signal.
    const float refined_scale = refine_ui_scale_from_renderer(platform_window, renderer, ui_scale);
    if (refined_scale > ui_scale + 0.01f) {
        ui_scale = refined_scale;
        compute_config_window_size(display_index, ui_scale, &window_w, &window_h);
        SDL_SetWindowSize(platform_window, window_w, window_h);
    }

    const float game_scale = std::max(display_scale, ui_scale);
    if (args.get_display_scale_percentage() == 100 && game_scale > 1.0f) {
        args.set_display_scale_percentage(static_cast<int>(game_scale * 100.0f + 0.5f));
    }
    logs::info("Config UI scale: %.2f", ui_scale);

    IMGUI_CHECKVERSION();
    ImGui::CreateContext();

    // Setup Platform/Renderer backends
    ImGui_ImplSDL2_InitForSDLRenderer(platform_window, renderer);
    ImGui_ImplSDLRenderer2_Init(renderer);
    apply_imgui_ui_scale(ui_scale);

    ImVec4 clear_color = ImVec4(0.45f, 0.55f, 0.60f, 1.00f);

    std::string features_filter;
    std::string tests_filter;
    int selected_test_idx = -1;
    bool tests_keep_open = false;
    const hvector<xstring, 16> integral_tests = list_integral_test_files();

    try_load_game_features(args.get_data_directory().c_str());
    game_features::apply_cli_profiles(args.features_profile());

    std::unordered_map<std::string, bool> features_snapshot;
    for (auto *feature : game_features::all()) {
        if (feature->type() == setting_bool && !feature->text.empty()) {
            features_snapshot.emplace(feature->name.c_str(), feature->to_bool());
        }
    }

    auto video_drivers = get_video_drivers(false);
    bool extracting = false;
    bool extract_is_bootstrap = false;
    bool close_bootstrap_popup = false;
    xstring extract_out_dir;
    bstring256 extract_status;
    bool installer_prompt_checked = false;
    bool installer_prompt_open = false;
    xstring pending_installer;

    for (bool done = false; !done;) {
        SDL_Event event;
        while (SDL_PollEvent(&event)) {
            ImGui_ImplSDL2_ProcessEvent(&event);
            if (event.type == SDL_QUIT) {
                exit(1);
            }

            if (event.type == SDL_WINDOWEVENT && event.window.event == SDL_WINDOWEVENT_CLOSE
                && event.window.windowID == SDL_GetWindowID(platform_window)) {
                exit(1);
            }
        }

        // Start the Dear ImGui frame
        ImGui_ImplSDLRenderer2_NewFrame();
        ImGui_ImplSDL2_NewFrame();
        ImGui::NewFrame();

        // Use ImGui display size (matches mouse coordinates after NewFrame).
        {
            bstring512 data_directory = args.get_data_directory().c_str();
            ImVec2 window_size = ImGui::GetIO().DisplaySize;

            ImVec2 window_pos(0, 0);
            ImGui::SetNextWindowPos(window_pos);
            ImGui::SetNextWindowSize(window_size);

            ImGui::Begin("Configuration", nullptr, ImGuiWindowFlags_NoMove | ImGuiWindowFlags_NoResize | ImGuiWindowFlags_NoCollapse | ImGuiWindowFlags_NoBringToFrontOnFocus);
            ImGui::Text("Folder with original game data:");
            ImGui::InputText("default", data_directory.data(), data_directory.capacity);
            if (ImGui::IsItemDeactivatedAfterEdit()) {
                args.set_data_directory(data_directory.c_str());
            }
            ImGui::SameLine();
            if (ImGui::Button("...")) {
                IGFD::FileDialogConfig config;
                config.path = ".";
                config.countSelectionMax = 1;
                config.flags = ImGuiFileDialogFlags_Modal;
                ImGuiFileDialog::Instance()->OpenDialog("ChooseFolderDlgKey", "Choose Folder", nullptr, config);
            }

            if constexpr (!platform.is_android() && !platform.is_emscripten()) {
                ImGui::SameLine();
                if (!installer_prompt_checked) {
                    installer_prompt_checked = true;
                    pending_installer = innoextract::installer_pending_bootstrap();
                    if (!pending_installer.empty()
                        && !innoextract::has_pharaoh_data(args.get_data_directory().c_str())) {
                        installer_prompt_open = true;
                    }
                }

                if (extracting && !innoextract::extract_job_running()) {
                    xstring err;
                    const bool ok = innoextract::extract_job_take_result(&err);
                    extracting = false;
                    if (ok) {
                        xstring game_root = innoextract::find_extracted_game_path(extract_out_dir.c_str());
                        if (!game_root.empty() && innoextract::has_required_game_files(game_root.c_str())) {
                            args.set_data_directory(game_root.c_str());
                            data_directory = args.get_data_directory().c_str();
                            arguments::store(args);
                            extract_status = "Extract OK";
                            logs::info("Using extracted game data at %s", game_root.c_str());
                        } else if (!game_root.empty() && innoextract::has_pharaoh_data(game_root.c_str())) {
                            args.set_data_directory(game_root.c_str());
                            data_directory = args.get_data_directory().c_str();
                            arguments::store(args);
                            extract_status = "Pharaoh-only (Cleopatra packs missing)";
                            logs::warn("Using Pharaoh-only extracted data at %s", game_root.c_str());
                            auto &ix = xvalue<innoextract::settings_t>::ref();
                            SDL_ShowSimpleMessageBox(SDL_MESSAGEBOX_WARNING, "Cleopatra data missing",
                              ix.cleopatra_packs_warning(), platform_window);
                            ix.missing_cleopatra_warning_accepted = true;
                        } else if (!game_root.empty()) {
                            extract_status = "Incomplete install (no campaign.txt)";
                            SDL_ShowSimpleMessageBox(SDL_MESSAGEBOX_ERROR, "Incomplete game data",
                              xvalue<innoextract::settings_t>::ref().required_game_files_help(), platform_window);
                        } else {
                            extract_status = "Extract finished but campaign.txt not found";
                            SDL_ShowSimpleMessageBox(SDL_MESSAGEBOX_ERROR, "Extract failed",
                              "Extraction finished but Pharaoh data (campaign.txt) was not found.", platform_window);
                        }
                    } else {
                        extract_status = err.empty() ? "Extract failed" : err.c_str();
                        SDL_ShowSimpleMessageBox(SDL_MESSAGEBOX_ERROR, "Extract failed",
                          err.empty() ? "Failed to extract installer." : err.c_str(), platform_window);
                    }
                    if (extract_is_bootstrap) {
                        installer_prompt_open = false;
                        close_bootstrap_popup = true;
                    }
                    extract_is_bootstrap = false;
                }

                if (extracting) {
                    ImGui::BeginDisabled();
                }
                if (ImGui::Button("Extract from installer…")) {
                    IGFD::FileDialogConfig config;
                    config.path = ".";
                    config.countSelectionMax = 1;
                    config.flags = ImGuiFileDialogFlags_Modal;
                    ImGuiFileDialog::Instance()->OpenDialog("ChooseInstallerDlgKey", "Choose Installer", ".exe,.EXE",
                      config);
                }
                if (extracting) {
                    ImGui::EndDisabled();
                }
                if (extracting && !extract_is_bootstrap) {
                    ImGui::ProgressBar(innoextract::extract_job_progress(), ImVec2(-1.f, 0));
                }
                if (extract_status.len() > 0) {
                    ImGui::TextUnformatted(extract_status.c_str());
                }

                if (installer_prompt_open) {
                    ImGui::OpenPopup("UnpackInstallerPopup");
                }
                if (ImGui::BeginPopupModal("UnpackInstallerPopup", nullptr, ImGuiWindowFlags_AlwaysAutoResize)) {
                    if (close_bootstrap_popup) {
                        close_bootstrap_popup = false;
                        ImGui::CloseCurrentPopup();
                    } else {
                        const char *slash = std::strrchr(pending_installer.c_str(), '\\');
                        const char *slash2 = std::strrchr(pending_installer.c_str(), '/');
                        if (slash2 && (!slash || slash2 > slash)) {
                            slash = slash2;
                        }
                        const char *name = slash ? slash + 1 : pending_installer.c_str();

                        ImGui::TextUnformatted("We found a Pharaoh installer in the launch directory");
                        ImGui::TextUnformatted("(or next to akhenaten.exe):");
                        ImGui::Spacing();
                        ImGui::TextWrapped("%s", name);
                        ImGui::Spacing();
                        ImGui::TextWrapped("Unpack it into the PharaohData folder now?\n(This can take several minutes.)");
                        ImGui::Spacing();

                        if (extracting) {
                            ImGui::ProgressBar(innoextract::extract_job_progress(), ImVec2(280, 0));
                            ImGui::TextUnformatted(extract_status.c_str());
                        } else {
                            if (ImGui::Button("Yes", ImVec2(120, 0))) {
                                extract_out_dir = innoextract::pharaoh_data_directory();
                                xstring err;
                                if (extract_out_dir.empty()) {
                                    extract_status = "Cannot resolve PharaohData path";
                                    SDL_ShowSimpleMessageBox(SDL_MESSAGEBOX_ERROR, "Extract failed",
                                      extract_status.c_str(), platform_window);
                                } else if (!innoextract::extract_job_start(pending_installer.c_str(),
                                             extract_out_dir.c_str(), &err)) {
                                    extract_status = err.empty() ? "Failed to start extract" : err.c_str();
                                    SDL_ShowSimpleMessageBox(SDL_MESSAGEBOX_ERROR, "Extract failed",
                                      extract_status.c_str(), platform_window);
                                } else {
                                    extracting = true;
                                    extract_is_bootstrap = true;
                                    extract_status = "Extracting…";
                                }
                            }
                            ImGui::SameLine();
                            if (ImGui::Button("No", ImVec2(120, 0))) {
                                logs::info("User declined unpacking installer %s", pending_installer.c_str());
                                installer_prompt_open = false;
                                ImGui::CloseCurrentPopup();
                            }
                        }
                    }
                    ImGui::EndPopup();
                }

                ImVec2 installer_dialog_size(window_size.x * 0.5f, window_size.y * 0.5f);
                if (ImGuiFileDialog::Instance()->Display("ChooseInstallerDlgKey", ImGuiWindowFlags_NoCollapse | ImGuiWindowFlags_NoMove | ImGuiWindowFlags_NoResize, installer_dialog_size)) {
                    ImGui::SetWindowFocus();
                    if (ImGuiFileDialog::Instance()->IsOk() && !extracting) {
                        const std::string setup_path = ImGuiFileDialog::Instance()->GetFilePathName();
                        extract_out_dir = innoextract::default_extract_directory();
                        xstring err;
                        if (!innoextract::extract_job_start(setup_path.c_str(), extract_out_dir.c_str(), &err)) {
                            extract_status = err.empty() ? "Failed to start extract" : err.c_str();
                            SDL_ShowSimpleMessageBox(SDL_MESSAGEBOX_ERROR, "Extract failed", extract_status.c_str(),
                              platform_window);
                        } else {
                            extracting = true;
                            extract_is_bootstrap = false;
                            extract_status = "Extracting…";
                        }
                    }
                    ImGuiFileDialog::Instance()->Close();
                }
            }

            ImVec2 filedialog_size(window_size.x * 0.5f, window_size.y * 0.5f);
            if (ImGuiFileDialog::Instance()->Display("ChooseFolderDlgKey", ImGuiWindowFlags_NoCollapse | ImGuiWindowFlags_NoMove | ImGuiWindowFlags_NoResize, filedialog_size)) {
                ImGui::SetWindowFocus();
                if (ImGuiFileDialog::Instance()->IsOk()) {
                    args.set_data_directory(ImGuiFileDialog::Instance()->GetCurrentPath().c_str());
                    data_directory = args.get_data_directory().c_str();
                }
                ImGuiFileDialog::Instance()->Close();
            }

            const float bottom_bar_h = 36.0f * ui_scale;
            const float render_section_h = window_size.y * 0.28f;

            ImGui::BeginChild("RenderSection", ImVec2(0, render_section_h), ImGuiChildFlags_Borders);
            ImVec2 size_window = ImGui::GetWindowSize();
            { ImGui::BeginChild("ResolitionSection", ImVec2(size_window.x / 2, 0));
            ImGui::Text("Resolution:");
            static int item_mode_current_idx = 0;
            static bool resolution_idx_initialized = false;
            auto video_modes = get_video_modes();
            if (!resolution_idx_initialized) {
                resolution_idx_initialized = true;
                const vec2i cur = args.get_window_size();
                int index = 0;
                for (auto it = video_modes.begin(); it != video_modes.end(); ++it, ++index) {
                    if (it->x == cur.x && it->y == cur.y) {
                        item_mode_current_idx = index;
                        break;
                    }
                }
            }
            if (ImGui::BeginListBox("##resolution", ImVec2(-FLT_MIN, ImGui::GetTextLineHeightWithSpacing() * 5.5f))) {
                int index = 0;
                for (auto it = video_modes.begin(); it != video_modes.end(); ++it, ++index) {
                    const bool is_selected = (item_mode_current_idx == index);
                    if (ImGui::Selectable(it->str.c_str(), is_selected)) {
                        item_mode_current_idx = index;
                        args.set_window_size({it->x, it->y});
                        game_features::gameopt_display_size.set({it->x, it->y});
                    }

                    if (is_selected) {
                        ImGui::SetItemDefaultFocus();
                    }
                }
                ImGui::EndListBox();
            }

            bool is_window_mode = args.is_window_mode();
            if (ImGui::Checkbox("Window mode", &is_window_mode)) {
                args.set_window_mode(is_window_mode);
                game_features::gameopt_fullscreen.set(!is_window_mode);
            }

            int display_scale = args.get_display_scale_percentage();
            if (ImGui::SliderInt("Display scale %", &display_scale, 50, 300)) {
                args.set_display_scale_percentage(display_scale);
            }
            ImGui::SameLine();
            ImGui::TextDisabled("(?)");
            if (ImGui::IsItemHovered()) {
                ImGui::SetTooltip("UI scale in game. Use 150-200%% on 4K monitors.");
            }

            float ui_scale_slider = ui_scale;
            if (ImGui::SliderFloat("Config UI scale", &ui_scale_slider, 1.0f, 3.0f, "%.2f")) {
                ui_scale = std::clamp(ui_scale_slider, 1.0f, 3.0f);
                apply_imgui_ui_scale(ui_scale);
                compute_config_window_size(display_index, ui_scale, &window_w, &window_h);
                SDL_SetWindowSize(platform_window, window_w, window_h);
            }
            ImGui::SameLine();
            ImGui::TextDisabled("(?)");
            if (ImGui::IsItemHovered()) {
                ImGui::SetTooltip("Scale of this configuration dialog. Auto-detected from DPI/resolution.");
            }

            ImGui::EndChild();} // ResolitionSection
            ImGui::SameLine();
            {ImGui::BeginChild("DriverSection");
            ImGui::Text("Driver:");
            static int item_driver_current_idx = -1;
            if (item_driver_current_idx < 0) {
                const auto chosen = std::find(video_drivers.begin(), video_drivers.end(), args.get_renderer());
                item_driver_current_idx
                  = chosen != video_drivers.end() ? (int)std::distance(video_drivers.begin(), chosen) + 1 : 0;
            }
            if (ImGui::BeginListBox("##drivers", ImVec2(-FLT_MIN, ImGui::GetTextLineHeightWithSpacing() * 6.5f))) {
                if (ImGui::Selectable("auto", item_driver_current_idx == 0)) {
                    item_driver_current_idx = 0;
                    args.set_renderer("");
                }
                int index = 1;
                for (auto it = video_drivers.begin(); it != video_drivers.end(); ++it, ++index) {
                    const bool is_selected = (item_driver_current_idx == index);
                    if (ImGui::Selectable(it->c_str(), is_selected)) {
                        item_driver_current_idx = index;
                        args.set_renderer(it->c_str());
                    }

                    if (is_selected) {
                        ImGui::SetItemDefaultFocus();
                    }
                }
                ImGui::EndListBox();
            }
            ImGui::EndChild();} // DriverSection

            ImGui::EndChild(); // RenderSection

            ImGui::BeginChild("FeaturesAndTests", ImVec2(0, -bottom_bar_h), ImGuiChildFlags_Borders);
            {
                const float half = ImGui::GetContentRegionAvail().x * 0.5f - 4.0f;
                ImGui::BeginChild("FeaturesSection", ImVec2(half, 0), ImGuiChildFlags_Borders);
                draw_game_features_section(features_filter);
                ImGui::EndChild();
                ImGui::SameLine();
                ImGui::BeginChild("TestsSection", ImVec2(0, 0), ImGuiChildFlags_Borders);
                if (draw_integral_tests_section(args, tests_filter, selected_test_idx, integral_tests, tests_keep_open)) {
                    args.set_data_directory(data_directory.c_str());
                    sync_display_options_from_args(args);
                    // Do not persist integral-test launch flags into akhenaten.cfg.
                    done = true;
                }
                ImGui::EndChild();
            }
            ImGui::EndChild();

            {ImGui::BeginChild("StartSection", ImVec2(0, 0));
                if (ImGui::Button("RUN GAME")) {
                    args.set_data_directory(data_directory.c_str());
                    sync_display_options_from_args(args);
                    arguments::store(args);
                    pref_save_gamepath(args.get_data_directory().c_str());
                    try_save_game_features(args.get_data_directory().c_str());
                    push_changed_feature_overrides(args, features_snapshot);
                    done = true;
                }
                ImGui::SameLine();
                if (ImGui::Button("Quit")) {
                    exit(EXIT_SUCCESS);
                }
                ImGui::SameLine();
                ImGui::Text("%s", get_version().c_str());
            ImGui::EndChild();}
            ImGui::End();
        }

        // Rendering
        ImGui::Render();
        SDL_SetRenderDrawColor(renderer,
                               (Uint8)(clear_color.x * 255),
                               (Uint8)(clear_color.y * 255),
                               (Uint8)(clear_color.z * 255),
                               (Uint8)(clear_color.w * 255));
        SDL_RenderClear(renderer);
        ImGui_ImplSDLRenderer2_RenderDrawData(ImGui::GetDrawData(), renderer);
        SDL_RenderPresent(renderer);

        const bool want_text_input = ImGui::GetIO().WantTextInput;
        if (want_text_input != (SDL_IsTextInputActive() == SDL_TRUE)) {
            if (want_text_input) {
                SDL_StartTextInput();
            } else {
                SDL_StopTextInput();
            }
        }
    }

    // Cleanup
    ImGui_ImplSDLRenderer2_Shutdown();
    ImGui_ImplSDL2_Shutdown();
    ImGui::DestroyContext();

    SDL_DestroyRenderer(renderer);
    SDL_DestroyWindow(platform_window);
    SDL_SetHint(SDL_HINT_TOUCH_MOUSE_EVENTS, touch_mouse_events ? "1" : "0");
    if (text_input) {
        SDL_StartTextInput();
    } else {
        SDL_StopTextInput();
    }
}
