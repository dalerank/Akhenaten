#include "app/capture_file.h"

#include "city/city_warnings.h"
#include "core/bstring.h"
#include "core/log.h"
#include "core/vfs/vfs.h"
#include "game/game_events.h"
#include "game/localization.h"
#include "graphics/screenshot.h"
#include "platform/platform.h"

#include <ctime>
#include <filesystem>
#include <system_error>

capture_file capture_file::create(pcstr name_format) {
    const time_t now = time(nullptr);
    char name[64];
    strftime(name, sizeof(name), name_format, localtime(&now));

    capture_file first;
    for (pcstr folder : {graphics_screenshot_dir(), platform.user_directory()}) {
        std::error_code ec;
        capture_file target;
        target.path
          = std::filesystem::absolute(std::filesystem::u8path(folder) / name, ec).lexically_normal().u8string();
        target.file = vfs::file_open_os(target.path.c_str(), "wb");
        if (target.file) {
            return target;
        }
        logs::error("Cannot write %s", target.path.c_str());
        if (first.path.empty()) {
            first = target;
        }
    }
    return first;
}

void capture_file::notify(pcstr text_key) const {
    bstring512 text = localization().text_from_key(text_key);
    text.replace_str("[file]", std::filesystem::u8path(path).generic_u8string().c_str());
    events::emit(event_city_message_banner{text.c_str()});
}
