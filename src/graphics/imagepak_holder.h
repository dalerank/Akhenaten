#pragma once 

#include "content/imagepak.h"
#include "core/xstring.h"
#include "core/archive.h"
#include "core/hvector.h"

#include <array>
#include <atomic>
#include <memory>
#include <mutex>
#include <thread>
#include <unordered_map>
#include <vector>

enum e_imagepak_load_status : uint8_t {
    IMAGEPAK_LOAD_IDLE = 0,
    IMAGEPAK_LOAD_QUEUED,
    IMAGEPAK_LOAD_LOADING,
    IMAGEPAK_LOAD_LOADED,
    IMAGEPAK_LOAD_FAILED,
};

struct imagepak_config {
    xstring name;
    int16_t id = -1;
    int index = -1;
    bool system = false;
    bool custom = false;
    bool delayed = false;
    // Drop SYSTEM.BMP index slots when system:false. Only for dense packs (sphinx/obelisk).
    // Classic Pharaoh packs must keep the 201-slot layout — map absolute image IDs depend on it.
    bool compact = false;
};
ANK_CONFIG_STRUCT(imagepak_config, name, id, index, system, custom, delayed, compact)

template <>
struct stable_array_max_elements<imagepak_config> {
    enum { max_elements = 192 };
};

constexpr int IMAGE_PAK_SLOTS = stable_array_max_elements<imagepak_config>::max_elements;
constexpr int IMAGE_ID_LIMIT = 65 * 1024;

template <>
struct std::hash<imagepak_config> {
    [[nodiscard]] size_t operator()(const imagepak_config& h) const noexcept { return h.id; }
};

struct imagepak_slot {
    imagepak_config config;
    std::unique_ptr<imagepak> handle;
    e_imagepak_load_status load_status = IMAGEPAK_LOAD_IDLE;
    uint32_t entries_num = 0;
};

struct image_id_segment {
    int begin;
    uint16_t first_pak;
    uint16_t paks_num;
};

struct imagepak_layout_t {
    std::vector<image_id_segment> segments;
    std::vector<uint8_t> segment_paks;
    std::vector<int> named_starts;
    std::unordered_map<xstring, int> pak_by_name;
};

struct pak_source;

class images_t {
public:
    struct options_t {
        bool no_resource = false;
        bool log_resources = false;
        bool save_debug_texture = false;
    };

    const options_t& options() const { return _options; }
    void set_options(const options_t& opts) { _options = opts; }
    bool fonts_ready() const { return _fonts_ready; }
    void set_fonts_ready(bool ready) { _fonts_ready = ready; }
    bool startup_loading() const { return _startup_loading; }

    void load_config();
    void load_all();

    imagepak_slot* slot(int pak_id);
    const imagepak_slot* slot(int pak_id) const;
    const std::array<imagepak_slot, IMAGE_PAK_SLOTS>& paks() const { return pak_list; }
    int find_pak(const xstring& name);
    int ids_end(int pak_id);
    bool is_loaded(int pak_id) const;
    int loaded_count() const;
    bool image_cached(int id) const;
    bool worker_requested(int pak_id);

    void set_pak_entries(int pak_id, uint32_t entries);
    void mount_mod_pak(int pak_id, const xstring& name, int first_image_id, uint32_t entries);
    void unmount_mod_pak(int pak_id);

    bool request(int pak_id);
    bool request(const xstring& name);
    bool ensure_loaded(int pak_id);
    void pump();
    // The only way to drop a pack: clears its image cache range, deletes the handle and resets the status.
    void unload(int pak_id);
    void invalidate_cache(int pak_id);
    void recreate_textures();
    void prepare_worker_reads();

    const image_t* get(int id);
    imagepak* pak_with_groups(int pak_id);
    imagepak* pak_by_name(const xstring& name);

private:
    enum e_load_caller { load_sync, load_from_queue };
    enum class e_pak_state { unknown, failed, idle, queued, loading, ready };

    e_pak_state state(int pak_id) const;

    bool ensure_loaded(int pak_id, e_load_caller caller);
    bool loaded_for_worker(int pak_id);
    bool load_pak(int pak_id, const pak_source& source);
    void fail(int pak_id);
    void reset_slot(int pak_id, const imagepak_config& config, uint32_t entries);
    void dequeue(int pak_id);
    void set_status(int pak_id, e_imagepak_load_status status);
    void layout_changed() { layout_dirty = true; }
    void rebuild_layout();
    void grow_cache(int ids_end);
    const imagepak_layout_t& layout_view();

    bool common_inited = false;
    options_t _options;
    bool _fonts_ready = false;
    bool _startup_loading = false;

    std::array<imagepak_slot, IMAGE_PAK_SLOTS> pak_list;
    std::unique_ptr<std::atomic<const image_t*>[]> image_cache;
    size_t image_cache_size = 0;
    std::atomic<bool> id_outside_logged = false;
    hvector<int, 32> load_queue;

    bool layout_dirty = true;
    imagepak_layout_t layout;

    // Packs load only on the main thread (SDL textures, unsynchronized pak_list); render workers
    // that hit an unloaded pack leave the id here and draw without it until the main thread loads it.
    std::mutex worker_requests_mutex;
    hvector<int, 32> worker_requests;
};

images_t& images();
