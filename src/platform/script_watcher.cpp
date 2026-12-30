#include "platform/script_watcher.h"

#include "core/log.h"
#include "core/vfs/vfs.h"
#include "das/das_vm.h"
#include "platform/platform.h"

#include <SDL.h>
#include <SDL_thread.h>

#include <filesystem>
#include <string>
#include <vector>

namespace fs = std::filesystem;

// Platform-specific implementations are in script_watcher_win.cpp, script_watcher_macos.cpp and
// script_watcher_linux.cpp (Linux/Android); this one is for the other platforms.
#if !defined(GAME_PLATFORM_WIN) && !defined(GAME_PLATFORM_MACOSX) && !defined(__APPLE__) && !defined(__linux__) \
  && !defined(__android__)
int script_watcher_wait(pcstr folder) {
    return 1;
}
#endif

namespace {

    struct script_watcher_t {
        struct file_t {
            fs::path path;
            fs::file_time_type time;
        };

        std::vector<file_t> files;
        std::string watched;

        static bool is_script(const fs::path& file) { return file.extension() == ".das"; }
        static bool is_text(const fs::path& file) { return file.extension() == ".loc"; }

        void track(const fs::path& folder) {
            std::error_code ec;
            for (fs::recursive_directory_iterator it(folder, ec), end; it != end; it.increment(ec)) {
                if (ec) {
                    logs::info("[scripts] watcher skips an entry (%s)", ec.message().c_str());
                    ec.clear();
                    continue;
                }
                if (it->is_regular_file(ec) && (is_script(it->path()) || is_text(it->path()))) {
                    files.push_back({it->path(), fs::last_write_time(it->path(), ec)});
                }
                ec.clear();
            }
        }

        void check() {
            for (file_t& file : files) {
                std::error_code ec;
                const fs::file_time_type time = fs::last_write_time(file.path, ec);
                if (ec || time == file.time) {
                    continue;
                }
                file.time = time;
                logs::info("[scripts] %s changed", file.path.generic_string().c_str());
                if (is_script(file.path)) {
                    das_vm().request_reload();
                } else {
                    das_vm().request_refresh();
                }
            }
        }

        static int run(void* self) {
            constexpr int stop = 0;
            constexpr int changed = 2;
            constexpr Uint32 pause_ms = 500;

            script_watcher_t& watcher = *(script_watcher_t*)self;
            for (int result = changed; result != stop;) {
                result = script_watcher_wait(watcher.watched.c_str());
                if (result >= changed) {
                    watcher.check();
                }
                SDL_Delay(pause_ms);
            }
            return 0;
        }
    };

} // namespace

void script_watcher_start(pcstr folder) {
    static script_watcher_t watcher;

    const fs::path root(folder);
    const fs::path texts = root / ".." / "localization";
    std::error_code ec;
    const bool texts_beside = fs::is_directory(texts, ec);

    watcher.watched = folder;
    if (platform.is_windows() && texts_beside) {
        watcher.watched = (root / "..").generic_string();
    }
    watcher.track(root);
    if (texts_beside) {
        watcher.track(texts);
    }
    logs::info("[scripts] watching %d file(s) under %s", (int)watcher.files.size(), folder);
    SDL_DetachThread(SDL_CreateThread(&script_watcher_t::run, "script_watcher", &watcher));
}
