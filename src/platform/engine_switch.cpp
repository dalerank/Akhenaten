#include "platform/engine_switch.h"

#include "core/app_events.h"
#include "core/bstring.h"
#include "core/log.h"
#include "game/game_events.h"
#include "game/localization.h"
#include "core/script_native.h"
#include "platform/arguments.h"
#include "platform/child_process.h"
#include "platform/platform.h"
#include "platform/screen.h"
#include "window/popup_dialog.h"

#include <SDL.h>

#include <filesystem>
#include <string>
#include <vector>

#if defined(GAME_PLATFORM_LINUX)
#include <unistd.h>
#endif

#if defined(GAME_PLATFORM_WIN) || defined(GAME_PLATFORM_LINUX)      \
  || (defined(GAME_PLATFORM_MACOSX) && !defined(GAME_PLATFORM_IOS))
#define ENGINE_SWITCH_DESKTOP
#endif

namespace fs = std::filesystem;

namespace {

    constexpr pcstr DOWNLOAD_URL = "https://github.com/dalerank/tutankhamun/releases";

#if defined(ENGINE_SWITCH_DESKTOP)
    fs::path other_engine_path() {
        char* base = SDL_GetBasePath();
        if (!base) {
            return {};
        }
        const fs::path dir = fs::u8path(base);
        SDL_free(base);

        std::error_code ec;
#if defined(GAME_PLATFORM_WIN)
        const fs::path program = dir / "tutankhamun.exe";
        return fs::is_regular_file(program, ec) ? program : fs::path();
#elif defined(GAME_PLATFORM_LINUX)
        const fs::path program = dir / "tutankhamun";
        return (fs::is_regular_file(program, ec) && access(program.c_str(), X_OK) == 0) ? program : fs::path();
#else
        const fs::path bundle = (dir / ".." / "Helpers" / "Tutankhamun.app").lexically_normal();
        return fs::is_directory(bundle, ec) ? bundle : fs::path();
#endif
    }

    std::string pharaoh_folder() {
        std::error_code ec;
        fs::path folder = fs::absolute(fs::u8path(g_args.get_data_directory().c_str()), ec).lexically_normal();
        if (!folder.has_filename() && folder.has_relative_path()) {
            folder = folder.parent_path();
        }
        return folder.u8string();
    }

    std::vector<std::string> other_engine_command(const fs::path& program) {
        std::vector<std::string> argv;
#if defined(GAME_PLATFORM_MACOSX)
        argv = {"/usr/bin/open", "-n", program.u8string(), "--args"};
#else
        argv = {program.u8string()};
#endif
        argv.push_back(pharaoh_folder());
        if (platform_screen().is_window_fullscreen()) {
            argv.push_back("--fullscreen");
        } else {
            const vec2i size = platform_screen().get_window_size();
            bstring32 size_arg;
            size_arg.printf("%dx%d", size.x, size.y);
            argv.push_back("--window");
            argv.push_back("--size");
            argv.push_back(size_arg.c_str());
        }
        return argv;
    }
#endif

    bool start_other_engine() {
#if defined(ENGINE_SWITCH_DESKTOP)
        const fs::path program = other_engine_path();
        if (program.empty()) {
            return false;
        }
        const std::vector<std::string> argv = other_engine_command(program);
        std::string line;
        for (const std::string& arg : argv) {
            line += " \"" + arg + "\"";
        }
        child_process process;
        const bool started = child_process_start(argv, process);
        logs::info("[engine-switch] %s:%s", started ? "started" : "cannot start", line.c_str());
        return started;
#else
        return false;
#endif
    }

} // namespace

bool engine_switch_available() {
#if defined(ENGINE_SWITCH_DESKTOP)
    return true;
#else
    return false;
#endif
}

bool engine_switch_found() {
#if defined(ENGINE_SWITCH_DESKTOP)
    return !other_engine_path().empty();
#else
    return false;
#endif
}

void engine_switch_show_dialog() {
    const bool found = engine_switch_found();
    const localization_t& loc = localization();
    popup_dialog::show_choice(loc.xtext_from_key("#engine_switch_text"),
      loc.xtext_from_key(found ? "#engine_switch_switch" : "#engine_switch_download"),
      loc.xtext_from_key("#engine_switch_cancel"), [found](bool accepted) {
          if (!accepted) {
              return;
          }
          if (!found) {
              platform.open_url(DOWNLOAD_URL);
              return;
          }
          if (!start_other_engine()) {
              popup_dialog::show_ok(xstring(), localization().xtext_from_key("#engine_switch_failed"));
              return;
          }
          events::emit(event_request_exit{1});
      });
}

bool __engine_switch_available() {
    return engine_switch_available();
}
ANK_FUNCTION(__engine_switch_available)

bool __engine_switch_found() {
    return engine_switch_found();
}
ANK_FUNCTION(__engine_switch_found)

void __engine_switch_show() {
    engine_switch_show_dialog();
}
ANK_FUNCTION(__engine_switch_show)
