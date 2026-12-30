#pragma once

#include "core/vfs/vfs.h"
#include "core/xstring.h"

#include <vector>

namespace vfs {

    struct script_file {
        reader data;
        path file;
        xstring mod;
    };

    // A script or text file: an enabled mod's copy, then the script folders, then the built-in one.
    struct script_files_t {
        using mod_lookup = script_file (*)(pcstr path);

        void set_mod_lookup(mod_lookup lookup) { _find_in_mods = lookup; }
        void add_folder(const path& folder);
        script_file open(pcstr path) const;
        path resolve(pcstr path) const;

    private:
        std::vector<path> _folders;
        mod_lookup _find_in_mods = nullptr;
    };

    script_files_t& script_files();

} // namespace vfs
