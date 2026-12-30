#pragma once

#include <cstdint>
#include <cstring>

#include "core/xstring.h"
#include "core/vfs/dir.h"
#include <memory>
#include <vector>
#include "core/vfs/vfs.h"
#include "core/hvector.h"
#include "core/svector.h"
#include "core/archive.h"

struct event_mods_info_updated { uint64_t count; };

struct saved_mod {
    xstring id;
    xstring version;
    static bool same(const xstring& a, const xstring& b) {
        return strcmp(a.empty() ? "" : a.c_str(), b.empty() ? "" : b.c_str()) == 0;
    }
    bool operator==(const saved_mod& o) const { return same(id, o.id) && same(version, o.version); }
};

struct mod_entry {
    xstring name;
    xstring desc;
    xstring version;
    xstring author;
    xstring url;
    xstring email;
};
ANK_CONFIG_STRUCT(mod_entry,
    name, desc, version, author, url, email)

struct mods_catalog_t {
    svector<mod_entry, 32> mods;
};
ANK_CONFIG_STRUCT(mods_catalog_t, mods)

struct mod_info : public mod_entry {
    vfs::path path;
    int useridx = 0;
    int start_index = 0;
    int entries_num = 0;
    hvector<xstring, 32> scripts;
    hvector<xstring, 32> sounds;
    uint8_t download_progress = 0;
    bool downloaded = false;
    bool enabled = false;
    bool folder = false; // a plain directory instead of an .sgx archive
    bool mounted = false;
    // A script of this mod threw or failed to parse; it stays out of the VM until switched off and on.
    bool broken = false;

    const xstring* find_script(pcstr name) const;
    const xstring* find_sound(pcstr name) const;
    bool has_das() const;

    void fill_entries();
};

struct mod_reader {
    xstring path;
    vfs::reader reader;
    xstring mod;
};

struct mods_options {
    vfs::path directory; // empty: "mods" under the Pharaoh data directory
    // --integraltests: mods only from `directory` (default tests/fixtures/mods), none enabled
    // from the user's config, and the enabled list is never written back.
    bool isolated = false;
};

// Mod order and conflicts
// -----------------------
// Mods are kept sorted by id (file or folder name, case-insensitive). That is the order in which
// they are mounted, get image pack slots and run their scripts, and it is the only conflict rule:
// when two enabled mods provide the same file (script or sound), the one later in id order wins
// (e.g. `b_mod/city.js` over `a_mod/city.js`); a mod file always wins over the built-in one.
// remount logs every such clash as "[mods] conflict <path>: <winner> overrides <loser>".
// Image packs never clash: each mod's pack is named after its id.
class mods_manager_t {
public:
    mod_info* find(xstring id) const;
    const mod_info& info(xstring id) const;
    const std::vector<std::unique_ptr<mod_info>>& entries() const { return _list; }

    void init(const mods_options& opts);
    vfs::path directory() const;
    vfs::path path_of(xstring id) const;
    bool is_enabled(xstring id) const;
    void set_enabled(xstring id, bool enabled);
    void toggle(xstring id);
    void remount();
    void save();
    void load();
    void refresh_from_config();
    void refresh_available_list();
    void download_mod_async(xstring id);
    void download_info_async();

    // Queues the scripts of every mounted, working mod; js_vm_sync calls it after a VM reset.
    void queue_enabled_scripts();
    // Id of the mounted mod whose file path appears in `text` (a script name, error or stack trace).
    xstring owner_of_script(pcstr text) const;
    // Marks the mod broken and asks for a VM rebuild without it. False if it was already broken.
    bool mark_broken(xstring id, pcstr reason);

    std::vector<saved_mod> active_list() const;
    void check_save(const std::vector<saved_mod>& saved);
    void forget_saved();
    // After loading a save made with other mods: enable exactly the save's installed mods and load the
    // save again. False when the last load had no mismatch.
    bool apply_saved_mods();

    mod_reader find_script(pcstr script_path, bool find_in_enabled) const;
    xstring script_owner(pcstr script_path) const;
    int script_rank(pcstr script_path) const;
    std::vector<xstring> scripts_in(pcstr folder) const;
    mod_reader find_audio(pcstr wav_path) const;
    vfs::path exist_audio(pcstr wav_path) const;

private:
    mod_info& add(xstring id);
    mod_info* add_remote_file(xstring name, xstring uri);
    void log_conflicts() const;
    const mod_info* script_mod(pcstr script_path) const;

    // unique_ptr keeps mod_info addresses stable while the list grows.
    std::vector<std::unique_ptr<mod_info>> _list;
    vfs::path _directory_override;
    bool _isolated = false;
    // The load does not switch mods on or off: which set is right is the player's call.
    // Mods of the last loaded save when they differ from the enabled ones; consumed by apply_saved_mods.
    std::vector<saved_mod> _save_mods_pending;
    bool _save_mods_differ = false;
};

mods_manager_t& mods_manager();
