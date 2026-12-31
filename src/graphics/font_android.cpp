#include "graphics/font_raster.h"

#include "core/bstring.h"
#include "core/vfs/file_manager.h"
#include "window/popup_dialog.h"

#include <vector>

std::unique_ptr<font_rasterizer> font_rasterizer_ttf_android(vfs::path symbols_font, bool required) {
    std::vector<uint8_t> resolved_font_data;
    const bool is_app_data_font = (symbols_font == "data/neucha.ttf");
    if (is_app_data_font) {
        auto data = vfs::internal_resource_open(symbols_font.c_str());
        if (data.first && data.second > 0) {
            const auto* font_bytes = static_cast<const uint8_t*>(data.first);
            resolved_font_data.assign(font_bytes, font_bytes + data.second);
        }
    }

    if (resolved_font_data.empty()) {
        vfs::reader font_reader = vfs::file_open(symbols_font, "rb");
        if (!font_reader) {
            vfs::path fallback_font_path = symbols_font.resolve();
            font_reader = vfs::file_open(fallback_font_path, "rb");
        }

        if (!font_reader && !required) {
            return nullptr;
        }

        if (!font_reader) {
            bstring512 message_text;
            message_text.printf("The specified font symbols file could not be opened:%s", symbols_font.c_str());
            popup_dialog::show_ok("Data issue", message_text.c_str());
            return nullptr;
        }

        const auto* font_bytes = static_cast<const uint8_t*>(font_reader->data());
        resolved_font_data.assign(font_bytes, font_bytes + font_reader->size());
    }

    return font_rasterizer_ttf_bytes(std::move(resolved_font_data));
}
