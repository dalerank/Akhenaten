#include "image.h"
#include "core/main_thread.h"
#include "font.h"
#include "image_groups.h"
#include "content/imagepak.h"
#include "graphics/image_desc.h"
#include "graphics/imagepak_holder.h"
#include "graphics/residency_atlas.h"
#include "core/vfs/dir.h"
#include "core/vfs/file_manager.h"
#include "core/svector.h"
#include "core/log.h"
#include "core/profiler.h"

#include <SDL.h>

#include <algorithm>
#include <array>
#include <cctype>
#include <limits>

#include "graphics/render_device.h"

int image_copy_to_atlas(const image_t &img) {
    int pixels_count = 0;
    atlas_data_t *p_atlas = img.atlas.p_atlas;
    color *pixels = (color *)((SDL_Surface *)img.temp.surface)->pixels;

    for (int y = 0; y < img.height; y++) {
        color *pixel = &p_atlas->temp.pixel_buffer[(img.atlas.offset.y + y) * p_atlas->width + img.atlas.offset.x];
        for (int x = 0; x < img.width; x++) {
            color color = image_to_argb(pixels[y * img.width + x]);
            pixel[x] = color;
            pixels_count++;
        }
    }
    return pixels_count;
}

void image_data_touch(const imagepak_handle& h) {
    image_ensure_pak_loaded(h.id);
}

bool image_data_fonts_ready() {
    return g_image_data && g_image_data->fonts_loaded;
}

bool image_data_render_on_new_loadpacks() {
    return g_image_data && g_image_data->allow_updata_on_load;
}

static void image_dequeue_pak(int pak_id) {
    if (!g_image_data) {
        return;
    }

    auto &queue = g_image_data->load_queue;
    const auto it = std::find(queue.begin(), queue.end(), pak_id);
    if (it == queue.end()) {
        return;
    }

    queue.erase(it);
    if (image_options().log_resources) {
        logs::info("VFS: pak-queue: dequeue on sync id=%d queue_size=%zu", pak_id, queue.size());
    }
}

static void image_set_pak_status(int pak_id, e_imagepak_load_status status) {
    if (status == IMAGEPAK_LOAD_QUEUED) {
        g_image_data->load_queue.push_back(pak_id);
    } else {
        image_dequeue_pak(pak_id);
    }
    g_image_data->pak_list[pak_id].load_status = status;
}

void image_unload_pak(int pak_id) {
    if (!g_image_data || pak_id < 0 || pak_id >= static_cast<int>(g_image_data->pak_list.size())) {
        return;
    }

    // Before delete: the cache range comes from the live handle.
    image_invalidate_pak_cache(pak_id);
    auto& pak = g_image_data->pak_list[pak_id];
    delete pak.handle;
    pak.handle = nullptr;
    image_set_pak_status(pak_id, IMAGEPAK_LOAD_IDLE);
}

static void image_fail_pak(int pak_id) {
    image_unload_pak(pak_id);
    image_set_pak_status(pak_id, IMAGEPAK_LOAD_FAILED);
}

void image_paks_layout_changed() {
    if (g_image_data) {
        g_image_data->layout_dirty = true;
    }
}

static void image_rebuild_layout() {
    auto& data = *g_image_data;
    auto& layout = data.layout;

    struct pak_range {
        int begin;
        int end;
        uint8_t pak_id;
    };
    svector<pak_range, IMAGE_PAK_SLOTS> ranges;
    std::vector<int> bounds;
    for (uint8_t pakidx = 1; pakidx < data.pak_list.size(); ++pakidx) {
        const auto& pak = data.pak_list[pakidx];
        const int end = pak.index + static_cast<int>(pak.entries_num);
        if (pak.index < 0 || end <= pak.index) {
            continue;
        }
        ranges.push_back({pak.index, end, pakidx});
        bounds.push_back(pak.index);
        bounds.push_back(end);
    }
    std::sort(bounds.begin(), bounds.end());
    bounds.erase(std::unique(bounds.begin(), bounds.end()), bounds.end());

    layout.segments.clear();
    layout.segment_paks.clear();
    for (const int begin : bounds) {
        image_id_segment segment{begin, static_cast<uint16_t>(layout.segment_paks.size()), 0};
        for (const auto& range : ranges) {
            if (range.begin <= begin && begin < range.end) {
                layout.segment_paks.push_back(range.pak_id);
                ++segment.paks_num;
            }
        }
        layout.segments.push_back(segment);
    }

    layout.named_starts.clear();
    layout.pak_by_name.clear();
    for (size_t i = 0; i < data.pak_list.size(); ++i) {
        const auto& pak = data.pak_list[i];
        if (pak.name.empty()) {
            continue;
        }
        layout.named_starts.push_back(pak.index);
        layout.pak_by_name.emplace(pak.name, static_cast<int>(i));
    }
    std::sort(layout.named_starts.begin(), layout.named_starts.end());

    data.layout_dirty = false;
}

static const imagepak_layout_t* image_layout_for_read() {
    auto& data = *g_image_data;
    if (data.layout_dirty) {
        if (!main_thread::is()) {
            return nullptr;
        }
        image_rebuild_layout();
    }
    return &data.layout;
}

static int image_find_pak_id_by_name_scan(const xstring& key) {
    for (size_t i = 0; i < g_image_data->pak_list.size(); ++i) {
        const auto& pak = g_image_data->pak_list[i];
        if (!pak.name.empty() && pak.name == key) {
            return static_cast<int>(i);
        }
    }
    return -1;
}

static int image_find_pak_id_by_name(const xstring& name) {
    if (!g_image_data || name.empty()) {
        return -1;
    }

    const bool has_upper
      = std::any_of(name.c_str(), name.c_str() + name.size(), [](char c) { return std::tolower(c) != c; });
    const xstring key = has_upper ? name.tolower() : name;

    const imagepak_layout_t* layout = image_layout_for_read();
    if (layout == nullptr) {
        return image_find_pak_id_by_name_scan(key);
    }

    const auto it = layout->pak_by_name.find(key);
    return it == layout->pak_by_name.end() ? -1 : it->second;
}

static bool image_pak_load_succeeded(const imagepak *pak) {
    // Failed loads call cleanup_and_destroy() and leave an empty husk. Never
    // treat that as success — including under --no-resource (CI hermetic runs),
    // where a fake LOADED pack later crashes image lookups (e.g. phoenician).
    return pak != nullptr && !pak->atlas_pages.empty();
}

struct pak_source {
    xstring name;
    int first_image_id;
    bool system_sprites;
    bool fonts;
    bool custom;
    bool compact;
    bool range_from_file;
};

static pak_source pak_source_of(const imagepak_handle& pak) {
    return {pak.name, pak.index, pak.system, false, pak.custom, pak.compact, false};
}

static bool image_load_pak(int pak_id, const pak_source& source) {
    auto& pak = g_image_data->pak_list[pak_id];
    image_unload_pak(pak_id);
    image_set_pak_status(pak_id, IMAGEPAK_LOAD_LOADING);
    pak.handle = new imagepak(static_cast<uint8_t>(pak_id), source.name, source.first_image_id, source.system_sprites,
      source.fonts, source.custom, source.compact);
    if (source.range_from_file) {
        pak.entries_num = pak.handle->get_entry_count();
        pak.index = pak.handle->global_image_index_offset;
        image_paks_layout_changed();
    }

    if (!image_pak_load_succeeded(pak.handle)) {
        image_fail_pak(pak_id);
        return false;
    }

    pak.entries_num = pak.handle->get_entry_count();
    image_paks_layout_changed();
    image_set_pak_status(pak_id, IMAGEPAK_LOAD_LOADED);
    return true;
}

bool image_pak_is_loaded(int pak_id) {
    if (!g_image_data || pak_id < 0 || pak_id >= static_cast<int>(g_image_data->pak_list.size())) {
        return false;
    }
    const auto &pak = g_image_data->pak_list[pak_id];
    return pak.handle != nullptr && pak.load_status == IMAGEPAK_LOAD_LOADED;
}

bool image_pak_is_loaded(const xstring &name) {
    return image_pak_is_loaded(image_find_pak_id_by_name(name));
}

int image_pak_ids_end(int pak_id) {
    if (!g_image_data || pak_id < 0 || pak_id >= static_cast<int>(g_image_data->pak_list.size())) {
        return 0;
    }
    const int start = g_image_data->pak_list[pak_id].index;
    if (const imagepak_layout_t* layout = image_layout_for_read()) {
        const auto next = std::upper_bound(layout->named_starts.begin(), layout->named_starts.end(), start);
        return (next == layout->named_starts.end() || *next >= IMAGE_CACHE_SIZE) ? IMAGE_CACHE_SIZE : *next;
    }

    int end = IMAGE_CACHE_SIZE;
    for (const auto& pak : g_image_data->pak_list) {
        if (!pak.name.empty() && pak.index > start && pak.index < end) {
            end = pak.index;
        }
    }
    return end;
}

int image_paks_loaded_count() {
    if (!g_image_data) {
        return 0;
    }
    int count = 0;
    for (size_t i = 0; i < g_image_data->pak_list.size(); ++i) {
        count += image_pak_is_loaded(static_cast<int>(i)) ? 1 : 0;
    }
    return count;
}

enum e_pak_load_caller { pak_load_sync, pak_load_from_queue };

static bool image_ensure_pak_loaded(int pak_id, e_pak_load_caller caller) {
    OZZY_PROFILER_FUNCTION();

    if (!g_image_data || pak_id < 0 || pak_id >= static_cast<int>(g_image_data->pak_list.size())) {
        return false;
    }

    auto &pak = g_image_data->pak_list[pak_id];
    if (pak.name.empty() && pak.handle == nullptr) {
        return false;
    }

    if (pak.load_status == IMAGEPAK_LOAD_FAILED) {
        return false;
    }

    if (pak.load_status == IMAGEPAK_LOAD_LOADED && pak.handle != nullptr) {
        return true;
    }

    if (pak.load_status == IMAGEPAK_LOAD_LOADING) {
        return false;
    }

    if (!main_thread::is()) {
        std::scoped_lock lock(g_image_data->worker_requests_mutex);
        auto& requests = g_image_data->worker_requests;
        if (std::find(requests.begin(), requests.end(), pak_id) == requests.end()) {
            requests.push_back(pak_id);
        }
        return false;
    }

    if (pak.handle != nullptr) {
        if (!image_pak_load_succeeded(pak.handle)) {
            image_fail_pak(pak_id);
            return false;
        }
        if (pak.entries_num == 0) {
            pak.entries_num = pak.handle->get_entry_count();
            image_paks_layout_changed();
        }
        image_set_pak_status(pak_id, IMAGEPAK_LOAD_LOADED);
        return true;
    }

    const bool was_queued = pak.load_status == IMAGEPAK_LOAD_QUEUED;
    if (was_queued && caller == pak_load_sync) {
        image_dequeue_pak(pak_id);
        logs::info("VFS: pak-queue: sync load id=%d name=%s", pak_id, pak.name.c_str());
    }

    const Uint32 t0 = SDL_GetTicks();

    if (!image_load_pak(pak_id, pak_source_of(pak))) {
        logs::warn("VFS: pak-queue: fail id=%d name=%s", pak_id, pak.name.c_str());
        return false;
    }

    const Uint32 elapsed = SDL_GetTicks() - t0;
    logs::info("VFS: pak-queue: done id=%d name=%s entries=%u pages=%zu ms=%u",
               pak_id, pak.name.c_str(), pak.entries_num, pak.handle->atlas_pages.size(), elapsed);
    return true;
}

bool image_ensure_pak_loaded(int pak_id) {
    return image_ensure_pak_loaded(pak_id, pak_load_sync);
}

bool image_request_pak(int pak_id) {
    if (!g_image_data || pak_id < 0 || pak_id >= static_cast<int>(g_image_data->pak_list.size())) {
        return false;
    }

    auto &pak = g_image_data->pak_list[pak_id];
    if (pak.name.empty()) {
        return false;
    }

    if (pak.load_status == IMAGEPAK_LOAD_FAILED) {
        return false;
    }

    if (pak.load_status == IMAGEPAK_LOAD_LOADED && pak.handle != nullptr) {
        if (image_options().log_resources) {
            logs::info("VFS: pak-queue: already loaded id=%d name=%s", pak_id, pak.name.c_str());
        }
        return true;
    }

    if (pak.load_status == IMAGEPAK_LOAD_QUEUED || pak.load_status == IMAGEPAK_LOAD_LOADING) {
        if (image_options().log_resources) {
            logs::info("VFS: pak-queue: already queued id=%d name=%s status=%d",
                       pak_id, pak.name.c_str(), static_cast<int>(pak.load_status));
        }
        return true;
    }

    image_set_pak_status(pak_id, IMAGEPAK_LOAD_QUEUED);
    logs::info("VFS: pak-queue: enqueued id=%d name=%s queue_size=%zu",
               pak_id, pak.name.c_str(), g_image_data->load_queue.size());
    return true;
}

bool image_request_pak(const xstring &name) {
    const int pak_id = image_find_pak_id_by_name(name);
    if (pak_id < 0) {
        logs::warn("VFS: pak-queue: request unknown name=%s", name.c_str());
        return false;
    }
    return image_request_pak(pak_id);
}

void image_paks_pump() {
    if (!g_image_data || !g_image_data->common_inited) {
        return;
    }

    hvector<int, 32> worker_requests;
    {
        std::scoped_lock lock(g_image_data->worker_requests_mutex);
        worker_requests = g_image_data->worker_requests;
        g_image_data->worker_requests.clear();
    }
    // Already visible on screen: load all of them now instead of one per frame.
    for (const int pak_id : worker_requests) {
        logs::info("VFS: pak-queue: load for render id=%d", pak_id);
        image_ensure_pak_loaded(pak_id);
    }

    auto &queue = g_image_data->load_queue;
    if (queue.empty()) {
        return;
    }

    const int pak_id = queue.front();
    queue.erase(queue.begin());

    if (pak_id < 0 || pak_id >= static_cast<int>(g_image_data->pak_list.size())) {
        return;
    }

    auto &pak = g_image_data->pak_list[pak_id];
    if (pak.load_status == IMAGEPAK_LOAD_LOADED && pak.handle != nullptr) {
        return;
    }
    if (pak.load_status == IMAGEPAK_LOAD_LOADING) {
        return;
    }

    logs::info("VFS: pak-queue: pump start id=%d name=%s", pak_id, pak.name.c_str());
    image_ensure_pak_loaded(pak_id, pak_load_from_queue);
}

void image_load_paks() {
    constexpr int pharaoh_fonts_first_image_id = 18765;
    auto& data = *g_image_data;
    data.fonts_loaded = false;
    data.allow_updata_on_load = true;
    data.load_queue.clear();

    auto &fontpack = data.pak_list[PACK_FONT];
    if (!fontpack.handle) {
        const pak_source pharaoh_fonts{"Pharaoh_Fonts", pharaoh_fonts_first_image_id, false, true, false, false, true};
        fontpack.id = PACK_FONT;
        image_load_pak(PACK_FONT, pharaoh_fonts);
    } else {
        image_set_pak_status(PACK_FONT, IMAGEPAK_LOAD_LOADED);
    }
    data.fonts_loaded = fontpack.load_status == IMAGEPAK_LOAD_LOADED;

    for (uint8_t pakidx = 0; pakidx < g_image_data->pak_list.size(); ++pakidx) {
        auto &imgpak = g_image_data->pak_list[pakidx];
        if (imgpak.name.empty()) {
            continue;
        }

        imagepak::useridx_update(pakidx);

        const int pack_entries = imagepak::get_entries_num(imgpak.name, imgpak.system, imgpak.compact);
        if (pack_entries > 0) {
            imgpak.entries_num = pack_entries;
            image_paks_layout_changed();
            imagepak::update_max_imgid(imgpak.index + imgpak.entries_num);
        }

        if (imgpak.delayed) {
            continue;
        }

        // Already loaded early (sync ensure before image_load_paks) — do not reload.
        if (imgpak.handle && imgpak.load_status == IMAGEPAK_LOAD_LOADED) {
            if (image_options().log_resources) {
                logs::info("VFS: Pack %d (%s) already loaded - %d groups, %d entries",
                           pakidx, imgpak.name.c_str(), imgpak.handle->image_ids().size(), imgpak.entries_num);
            }
            continue;
        }

        image_load_pak(pakidx, pak_source_of(imgpak));

        if (image_options().log_resources) {
            if (imgpak.handle) {
                logs::info("VFS: Pack %d (%s) loaded - %d groups, %d entries",
                           pakidx, imgpak.name.c_str(), imgpak.handle->image_ids().size(), imgpak.entries_num);
            } else {
                logs::warn("VFS: Pack %d (%s) failed to load", pakidx, imgpak.name.c_str());
            }
        }

        if (imgpak.handle && imgpak.handle->image_ids().size() == 0) {
            logs::warn("image_load_paks: pack %d (%s) loaded but has 0 groups", pakidx, imgpak.name.c_str());
        }
    }

    data.allow_updata_on_load = false;
    logs::info("[resources] data_dir=%s paks_loaded=%d pharaoh_art=%d", vfs::platform_file_manager_get_base_path(),
      image_paks_loaded_count(), image_pak_is_loaded(PACK_SPR_MAIN) ? 1 : 0);

    if (!data.fonts_loaded) {
        font_enable_sg3_fallback();
    }
}

static imagepak* pak_from_collection_name(const xstring &name) {
    const int pak_id = image_find_pak_id_by_name(name);
    if (pak_id < 0) {
        return nullptr;
    }

    if (!image_ensure_pak_loaded(pak_id)) {
        return nullptr;
    }

    return g_image_data->pak_list[pak_id].handle;
}

static imagepak* pak_from_collection_id(int collection) {
    auto& data = *g_image_data;
    if (collection < 0 || collection >= static_cast<int>(data.pak_list.size())) {
        logs::error("pak_from_collection_id: invalid collection %d", collection);
        return nullptr;
    }

    if (!image_ensure_pak_loaded(collection)) {
        return nullptr;
    }

    const auto &imgpak = data.pak_list[collection];
    if (!imgpak.handle) {
        return nullptr;
    }

    if (imgpak.handle->image_ids().size() == 0) {
        logs::error("pak_from_collection_id: pack %d (%s) loaded but has 0 groups - pack file may be missing or corrupted",
                    collection, imgpak.name.c_str());
        return nullptr;
    }
    return imgpak.handle;
}

int image_id_from_group(int collection, int group) {
    imagepak* pak = pak_from_collection_id(collection);
    if (pak == nullptr) {
        return IMAGE_ID_MISSING;
    }

    int result = pak->get_global_image_index(group);
    if (result < 0) {
        logs::error("image_id_from_group: group %d not found in pack %d (pack has %d groups)", 
                    group, collection, pak->image_ids().size());
        return IMAGE_ID_MISSING;
    }
    return result;
}

int image_id_from_group(int collection, int group, int offset) {
    return image_offset(image_id_from_group(collection, group), offset);
}

image_desc image_desc_from_name(const xstring &name) {
    bstring128 tname = name.c_str();

    svector<bstring128, 4> parts;
    string_to_array_t(parts, tname, '/');
    if (parts.size() > 1) {
        imagepak *pak = pak_from_collection_name(parts[0].c_str());
        if (pak) {
            return pak->get_image_desc(name);
        }
    }

    return image_desc{};
}

const image_t *image_get(image_desc desc) {
    const int id = image_offset(image_id_from_group(desc.pack, desc.id), desc.offset);
    return image_get(id);
}

const image_t *image_next_close_get(image_desc desc, bool &last, int &last_index) {
    last = false;
    imagepak *pak = pak_from_collection_id(desc.pack);
    if (pak == nullptr) {
        return nullptr;
    }

    const auto ids = pak->image_ids();
    if (desc.id < 0 || desc.id >= static_cast<int>(ids.size())) {
        return nullptr;
    }

    const int start = ids[desc.id];
    int groups_at_start = 0;
    int max_start = start;
    int next_start = std::numeric_limits<int>::max();
    for (const uint16_t group_start : ids) {
        groups_at_start += (group_start == start) ? 1 : 0;
        max_start = std::max<int>(max_start, group_start);
        if (group_start > start) {
            next_start = std::min<int>(next_start, group_start);
        }
    }

    if (start == max_start) {
        last = true;
        last_index = pak->get_entry_count();
        return nullptr;
    }

    const int end = (groups_at_start > 1) ? start : next_start;
    return pak->get_image(end, true);
}

const image_t *image_get(int pak, int id, int offset) {
    imagepak* handle = pak_from_collection_id(pak);
    if (handle == nullptr) {
        return nullptr;
    }

    const int img_id = image_offset(handle->get_global_image_index(id), offset);
    if (img_id < 0) {
        return nullptr;
    }
    return handle->get_image(img_id, true);
}

void image_invalidate_pak_cache(int pak_id) {
    auto &data = *g_image_data;
    if (pak_id < 0 || pak_id >= static_cast<int>(data.pak_list.size())) {
        return;
    }

    const auto &pak = data.pak_list[pak_id];
    int begin = pak.index;
    int count = static_cast<int>(pak.entries_num);
    if (pak.handle) {
        if (pak.handle->global_image_index_offset >= 0) {
            begin = pak.handle->global_image_index_offset;
        }
        count = std::max<int>(count, pak.handle->entries_num);
        count = std::max<int>(count, pak.handle->images_array.size());
    }

    if (begin < 0 || count <= 0) {
        return;
    }

    const int end = begin + count;
    for (int id = begin; id < end && static_cast<size_t>(id) < data.image_cache_size; ++id) {
        data.image_cache[id].store(nullptr, std::memory_order_release);
    }
}

void image_recreate_all_textures() {
    auto &data = *g_image_data;
    bool regenerate_fonts = false;
    for (int pak_id = 0; pak_id < static_cast<int>(data.pak_list.size()); ++pak_id) {
        imagepak* pak = data.pak_list[pak_id].handle;
        if (!pak || pak->atlas_pages.empty()) {
            continue;
        }

        const bool from_buffers = std::all_of(pak->atlas_pages.begin(), pak->atlas_pages.end(),
          [](const atlas_data_t& page) { return page.temp.pixel_buffer != nullptr; });
        if (from_buffers) {
            for (auto& atlas : pak->atlas_pages) {
                if (atlas.texture) {
                    res_atlas::forget_source(atlas.texture);
                    g_render.destroy_texture(atlas.texture);
                }
                atlas.texture = g_render.create_texture_from_buffer(atlas.temp.pixel_buffer, atlas.width, atlas.height);
            }
        } else if (pak_id == PACK_CUSTOM_FONT) {
            regenerate_fonts = true;
        } else if (!pak->reload_textures()) {
            logs::error("image: pak '%s' could not be reloaded after the render device reset", pak->name.c_str());
        }
    }

    if (regenerate_fonts) {
        font_atlas_regenerate();
    }
}

const image_t* image_get(int id) {
    OZZY_PROFILER_FUNCTION();

    if (id < 0) {
        return nullptr;
    }

    auto& data = *g_image_data;
    if (static_cast<size_t>(id) >= data.image_cache_size) {
        return nullptr;
    }

    if (const image_t* cached = data.image_cache[id].load(std::memory_order_acquire)) {
        return cached;
    }

    auto image_from_pak = [&](uint8_t pakidx) -> const image_t* {
        if (!image_ensure_pak_loaded(pakidx)) {
            return nullptr;
        }
        const image_t* img = data.pak_list[pakidx].handle->get_image(id);
        if (img != nullptr) {
            data.image_cache[id].store(img, std::memory_order_release);
        }
        return img;
    };

    if (const imagepak_layout_t* layout = image_layout_for_read()) {
        const auto& segments = layout->segments;
        auto segment = std::upper_bound(segments.begin(), segments.end(), id,
          [](int value, const image_id_segment& s) { return value < s.begin; });
        if (segment == segments.begin()) {
            return nullptr;
        }
        --segment;

        svector<uint8_t, IMAGE_PAK_SLOTS> candidates;
        for (int i = 0; i < segment->paks_num; ++i) {
            candidates.push_back(layout->segment_paks[segment->first_pak + i]);
        }
        for (const uint8_t pakidx : candidates) {
            if (const image_t* img = image_from_pak(pakidx)) {
                return img;
            }
        }
        return nullptr;
    }

    for (uint8_t pakidx = 1; pakidx < data.pak_list.size(); ++pakidx) {
        const auto& pak = data.pak_list[pakidx];
        if (pak.index < 0) {
            continue;
        }

        const bool is_pak_id = (id >= pak.index && id < pak.index + static_cast<int>(pak.entries_num));
        if (!is_pak_id) {
            continue;
        }

        if (const image_t* img = image_from_pak(pakidx)) {
            return img;
        }
    }

    return nullptr;
}

const image_t* image_letter(int letter_id) {
    constexpr int letter_ids_from_here_are_image_ids = 10000;
    if (letter_id >= letter_ids_from_here_are_image_ids) {
        return image_get(letter_id);
    }

    const int font_glyph_offset = letter_id;
    return image_get(image_id_from_group(PACK_FONT, 1) + font_glyph_offset);
}

int image_t::isometric_size() const {
    return (width + 2) / TILE_WIDTH_PIXELS;
}

int image_t::calc_isometric_top_height() const {
    if (has_isometric_top)
        return height - (isometric_size() * TILE_HEIGHT_PIXELS);

    return 0;
}

int image_t::isometric_3d_height() const {
    if (has_isometric_top)
        return isometric_box_height;
    return 0;
}
