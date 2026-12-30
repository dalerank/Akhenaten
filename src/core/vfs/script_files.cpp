#include "core/vfs/script_files.h"

#include "platform/platform.h"

#include <filesystem>

namespace vfs {

    script_files_t& script_files() {
        static script_files_t instance;
        return instance;
    }

    void script_files_t::add_folder(const path& folder) {
        if (!folder.empty()) {
            _folders.push_back(folder);
        }
    }

    path script_files_t::resolve(pcstr name) const {
        const std::filesystem::path relative(name);
        if (relative.is_absolute()) {
            return name;
        }
        for (const path& folder : _folders) {
            std::error_code ec;
            const auto full = std::filesystem::absolute(std::filesystem::path(folder.c_str()) / relative, ec);
            const path found(full.lexically_normal().generic_string().c_str());
            if (file_exists(found.c_str())) {
                return found;
            }
        }
        const path content = content_path(name);
        return file_exists(content.c_str()) ? content : path(name);
    }

    script_file script_files_t::open(pcstr name) const {
        const bool built_in_first = platform.is_android() && *name == ':';
        pcstr plain = *name == ':' ? name + 1 : name;

        if (built_in_first) {
            if (reader data = file_open(name, "rt")) {
                return {data, name, {}};
            }
        } else if (_find_in_mods) {
            script_file found = _find_in_mods(plain);
            if (found.data) {
                return found;
            }
        }

        const path file = _folders.empty() ? path(name) : resolve(plain);
        reader data = file_open(file, "rt");
        if (!data && !built_in_first) {
            data = file_open(name, "rt");
        }
        return {data, file, {}};
    }

} // namespace vfs
