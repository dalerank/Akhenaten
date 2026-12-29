#include "core/vfs/vfs.h"

#include "cmrc/cmrc.hpp"
#include "js/js_register.h"
#include "core/log.h"
#include "platform/version.hpp"
#include <iostream>
#include <fstream>
#include <filesystem>
#include <string_view>

CMRC_DECLARE(akhenaten);

namespace fs = std::filesystem;

namespace vfs {

    constexpr pcstr internal_scripts_path = "src/scripts/";
    constexpr pcstr internal_texts_root = "src/";
    constexpr pcstr internal_texts_path = "src/localization/";
    constexpr pcstr unpacked_version_file = "akhenaten_scripts_version.txt";

    namespace {
        std::pair<void *, uint32_t> open_embedded_file(pcstr prefix, pcstr path) {
            if (!path || !*path) {
                return { nullptr, 0 };
            }

            auto fs = cmrc::akhenaten::get_filesystem();

            bstring256 fs_path(prefix, (*path == ':') ? (path + 1) : path);
            if (!fs.exists(fs_path.c_str())) {
                return { nullptr, 0 };
            }

            auto fd1 = fs.open(fs_path.c_str());
            return { (void *)fd1.begin(), (uint32_t)fd1.size() };
        }
    }

    std::pair<void *, uint32_t> internal_file_open(pcstr path) {
        const auto script = open_embedded_file(internal_scripts_path, path);
        return script.first ? script : open_embedded_file(internal_texts_root, path);
    }

    std::pair<void *, uint32_t> internal_resource_open(pcstr path) {
        return open_embedded_file("", path);
    }

    // Helper function to unpack a directory recursively
    void unpack_directory(const cmrc::embedded_filesystem &filesystem, const std::string &internal_path, const fs::path &output_base, int &files_unpacked, int &files_failed) {
        for (auto &&entry : filesystem.iterate_directory(internal_path)) {
            std::string filename = entry.filename();
            std::string full_internal_path = internal_path + filename;

            if (entry.is_directory()) {
                // Create subdirectory and recurse
                fs::path subdir = output_base / filename;
                std::error_code ec;
                fs::create_directories(subdir, ec);
                if (ec) {
                    logs::error("Failed to create directory: %s (%s)", subdir.string().c_str(), ec.message().c_str());
                    files_failed++;
                    continue;
                }
                logs::info("Created directory: %s", subdir.string().c_str());

                // Recurse into subdirectory
                unpack_directory(filesystem, full_internal_path + "/", subdir, files_unpacked, files_failed);

            } else if (entry.is_file()) {
                // Open the embedded file
                auto file = filesystem.open(full_internal_path);

                // Create output file path
                fs::path output_file = output_base / filename;

                // Write file to disk
                std::ofstream out(output_file, std::ios::binary);
                if (!out) {
                    logs::error("Failed to create file: %s", output_file.string().c_str());
                    files_failed++;
                    continue;
                }

                out.write(file.begin(), file.size());
                out.close();
                if (!out) {
                    logs::error("Failed to write file: %s", output_file.string().c_str());
                    files_failed++;
                    continue;
                }

                logs::info("Unpacked: %s (%zu bytes)", full_internal_path.c_str(), file.size());
                files_unpacked++;
            }
        }
    }

    // Function to unpack embedded scripts to disk
    xstring platform_unpack_scripts() {
        logs::info("=== Starting to unpack embedded scripts ===");

        auto filesystem = cmrc::akhenaten::get_filesystem();

        // Get base path for writing files
        pcstr base_path = vfs::platform_file_manager_get_base_path();
        if (!base_path) {
            logs::error("Failed to get base path for unpacking scripts");
            return xstring{};
        }

        // Create output directory
        const fs::path output_dir = fs::path(base_path) / "Scripts";
        const fs::path stamp_path = output_dir / unpacked_version_file;
        std::error_code ec;
        fs::create_directories(output_dir, ec);
        if (!ec) {
            fs::remove(stamp_path, ec);
        }
        if (ec) {
            logs::error("Failed to unpack scripts to %s: %s", output_dir.string().c_str(), ec.message().c_str());
            return xstring{};
        }
        logs::info("Output directory: %s", output_dir.string().c_str());

        // Unpack all scripts
        int files_unpacked = 0;
        int files_failed = 0;

        const fs::path texts_dir = output_dir / "localization";
        fs::create_directories(texts_dir, ec);
        vfs::unpack_directory(filesystem, internal_scripts_path, output_dir, files_unpacked, files_failed);
        vfs::unpack_directory(filesystem, internal_texts_path, texts_dir, files_unpacked, files_failed);

        logs::info("=== Unpack complete! ===");
        logs::info("Files unpacked: %d", files_unpacked);
        logs::info("Files failed: %d", files_failed);
        logs::info("Location: %s", output_dir.string().c_str());

        if (files_failed > 0) {
            logs::error("Not all scripts were unpacked; %s is not written and the folder will be ignored",
              unpacked_version_file);
            return xstring{};
        }

        std::ofstream stamp(stamp_path, std::ios::binary | std::ios::trunc);
        stamp << get_version().c_str();
        stamp.close();
        if (!stamp) {
            logs::error("Failed to write %s; the unpacked scripts will be ignored", unpacked_version_file);
            return xstring{};
        }

        return xstring(output_dir.string().c_str());
    }

    bool scripts_folder_matches_build(pcstr dir, xstring& found_version) {
        found_version = {};
        vfs::reader stamp = vfs::file_open(vfs::path(dir, "/", unpacked_version_file), "rt");
        if (!stamp) {
            return false;
        }
        const std::string_view text((pcstr)stamp->data(), stamp->size());
        found_version = std::string(text.substr(0, text.find_first_of("\r\n"))).c_str();
        return found_version == get_version();
    }
}

