#include "image.h"
#include "grid/tile_pixels.h"
#include "core/draw_phase.h"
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
    images().ensure_loaded(h.id);
}

bool image_data_fonts_ready() {
    return images().fonts_loaded;
}

bool image_data_render_on_new_loadpacks() {
    return images().allow_updata_on_load;
}

imagepak_handle* images_t::slot(int pak_id) {
    return (pak_id >= 0 && pak_id < static_cast<int>(pak_list.size())) ? &pak_list[pak_id] : nullptr;
}

const imagepak_handle* images_t::slot(int pak_id) const {
    return (pak_id >= 0 && pak_id < static_cast<int>(pak_list.size())) ? &pak_list[pak_id] : nullptr;
}

void images_t::dequeue(int pak_id) {
    const auto it = std::find(load_queue.begin(), load_queue.end(), pak_id);
    if (it == load_queue.end()) {
        return;
    }

    load_queue.erase(it);
    if (options.log_resources) {
        logs::info("VFS: pak-queue: dequeue on sync id=%d queue_size=%zu", pak_id, load_queue.size());
    }
}

void images_t::set_status(int pak_id, e_imagepak_load_status status) {
    if (status == IMAGEPAK_LOAD_QUEUED) {
        load_queue.push_back(pak_id);
    } else {
        dequeue(pak_id);
    }
    pak_list[pak_id].load_status = status;
}

void images_t::unload(int pak_id) {
    imagepak_handle* pak = slot(pak_id);
    if (pak == nullptr) {
        return;
    }

    main_thread::check("images_t::unload");
    if (pak->load_status == IMAGEPAK_LOAD_LOADED) {
        draw_phase::check_write("images_t::unload");
    }

    // Before delete: the cache range comes from the live handle.
    invalidate_cache(pak_id);
    delete pak->handle;
    pak->handle = nullptr;
    set_status(pak_id, IMAGEPAK_LOAD_IDLE);
}

void images_t::fail(int pak_id) {
    unload(pak_id);
    set_status(pak_id, IMAGEPAK_LOAD_FAILED);
}

void images_t::set_pak_entries(int pak_id, uint32_t entries) {
    if (imagepak_handle* pak = slot(pak_id)) {
        pak->entries_num = entries;
        layout_changed();
    }
}

void images_t::mount_mod_pak(int pak_id, const xstring& name, int first_image_id, uint32_t entries) {
    imagepak_handle* pak = slot(pak_id);
    if (pak == nullptr || (pak->handle && pak->name == name)) {
        return;
    }

    unload(pak_id);
    pak->entries_num = entries;
    pak->index = first_image_id;
    pak->id = pak_id;
    pak->name = name;
    pak->delayed = true;
    pak->custom = true;
    layout_changed();
}

void images_t::unmount_mod_pak(int pak_id) {
    imagepak_handle* pak = slot(pak_id);
    if (pak == nullptr) {
        return;
    }

    unload(pak_id);
    pak->entries_num = 0;
    pak->index = 0;
    pak->id = 0;
    pak->delayed = true;
    pak->name = xstring();
    layout_changed();
}

void images_t::rebuild_layout() {
    struct pak_range {
        int begin;
        int end;
        uint8_t pak_id;
    };
    svector<pak_range, IMAGE_PAK_SLOTS> ranges;
    std::vector<int> bounds;
    for (uint8_t pakidx = 1; pakidx < pak_list.size(); ++pakidx) {
        const auto& pak = pak_list[pakidx];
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
    for (size_t i = 0; i < pak_list.size(); ++i) {
        const auto& pak = pak_list[i];
        if (pak.name.empty()) {
            continue;
        }
        layout.named_starts.push_back(pak.index);
        layout.pak_by_name.emplace(pak.name, static_cast<int>(i));
    }
    std::sort(layout.named_starts.begin(), layout.named_starts.end());

    layout_dirty = false;
}

const imagepak_layout_t* images_t::layout_for_read() {
    if (layout_dirty) {
        if (!main_thread::is()) {
            return nullptr;
        }
        rebuild_layout();
    }
    return &layout;
}

int images_t::find_pak_scan(const xstring& key) const {
    for (size_t i = 0; i < pak_list.size(); ++i) {
        const auto& pak = pak_list[i];
        if (!pak.name.empty() && pak.name == key) {
            return static_cast<int>(i);
        }
    }
    return -1;
}

int images_t::find_pak(const xstring& name) {
    if (name.empty()) {
        return -1;
    }

    const bool has_upper
      = std::any_of(name.c_str(), name.c_str() + name.size(), [](char c) { return std::tolower(c) != c; });
    const xstring key = has_upper ? name.tolower() : name;

    const imagepak_layout_t* paks_layout = layout_for_read();
    if (paks_layout == nullptr) {
        return find_pak_scan(key);
    }

    const auto it = paks_layout->pak_by_name.find(key);
    return it == paks_layout->pak_by_name.end() ? -1 : it->second;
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

bool images_t::load_pak(int pak_id, const pak_source& source) {
    main_thread::check("images_t::load_pak");
    auto& pak = pak_list[pak_id];
    unload(pak_id);
    set_status(pak_id, IMAGEPAK_LOAD_LOADING);
    pak.handle = new imagepak(static_cast<uint8_t>(pak_id), source.name, source.first_image_id, source.system_sprites,
      source.fonts, source.custom, source.compact);
    if (source.range_from_file) {
        pak.entries_num = pak.handle->get_entry_count();
        pak.index = pak.handle->global_image_index_offset;
        layout_changed();
    }

    if (!image_pak_load_succeeded(pak.handle)) {
        fail(pak_id);
        return false;
    }

    pak.entries_num = pak.handle->get_entry_count();
    layout_changed();
    set_status(pak_id, IMAGEPAK_LOAD_LOADED);
    return true;
}

bool images_t::is_loaded(int pak_id) const {
    const imagepak_handle* pak = slot(pak_id);
    return pak != nullptr && pak->handle != nullptr && pak->load_status == IMAGEPAK_LOAD_LOADED;
}

bool image_pak_is_loaded(int pak_id) {
    return images().is_loaded(pak_id);
}

bool image_pak_is_loaded(const xstring &name) {
    return images().is_loaded(images().find_pak(name));
}

int images_t::ids_end(int pak_id) {
    const imagepak_handle* pak = slot(pak_id);
    if (pak == nullptr) {
        return 0;
    }

    const int start = pak->index;
    if (const imagepak_layout_t* paks_layout = layout_for_read()) {
        const auto next = std::upper_bound(paks_layout->named_starts.begin(), paks_layout->named_starts.end(), start);
        return (next == paks_layout->named_starts.end() || *next >= IMAGE_CACHE_SIZE) ? IMAGE_CACHE_SIZE : *next;
    }

    int end = IMAGE_CACHE_SIZE;
    for (const auto& other : pak_list) {
        if (!other.name.empty() && other.index > start && other.index < end) {
            end = other.index;
        }
    }
    return end;
}

int image_pak_ids_end(int pak_id) {
    return images().ids_end(pak_id);
}

int images_t::loaded_count() const {
    int count = 0;
    for (size_t i = 0; i < pak_list.size(); ++i) {
        count += is_loaded(static_cast<int>(i)) ? 1 : 0;
    }
    return count;
}

int image_paks_loaded_count() {
    return images().loaded_count();
}

bool images_t::image_cached(int id) const {
    return id >= 0 && static_cast<size_t>(id) < image_cache_size && image_cache[id].load() != nullptr;
}

bool images_t::worker_requested(int pak_id) {
    std::scoped_lock lock(worker_requests_mutex);
    return std::find(worker_requests.begin(), worker_requests.end(), pak_id) != worker_requests.end();
}

bool images_t::loaded_for_worker(int pak_id) {
    const imagepak_handle* pak = slot(pak_id);
    if (pak == nullptr || (pak->name.empty() && pak->handle == nullptr)) {
        return false;
    }

    if (pak->load_status == IMAGEPAK_LOAD_FAILED || pak->load_status == IMAGEPAK_LOAD_LOADING) {
        return false;
    }

    if (pak->load_status == IMAGEPAK_LOAD_LOADED && pak->handle != nullptr) {
        return true;
    }

    std::scoped_lock lock(worker_requests_mutex);
    if (std::find(worker_requests.begin(), worker_requests.end(), pak_id) == worker_requests.end()) {
        worker_requests.push_back(pak_id);
    }
    return false;
}

bool images_t::ensure_loaded(int pak_id, e_load_caller caller) {
    OZZY_PROFILER_FUNCTION();

    imagepak_handle* slot_ptr = slot(pak_id);
    if (slot_ptr == nullptr) {
        return false;
    }

    if (!main_thread::is()) {
        return loaded_for_worker(pak_id);
    }

    auto& pak = *slot_ptr;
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

    if (pak.handle != nullptr) {
        if (!image_pak_load_succeeded(pak.handle)) {
            fail(pak_id);
            return false;
        }
        if (pak.entries_num == 0) {
            pak.entries_num = pak.handle->get_entry_count();
            layout_changed();
        }
        set_status(pak_id, IMAGEPAK_LOAD_LOADED);
        return true;
    }

    const bool was_queued = pak.load_status == IMAGEPAK_LOAD_QUEUED;
    if (was_queued && caller == load_sync) {
        dequeue(pak_id);
        logs::info("VFS: pak-queue: sync load id=%d name=%s", pak_id, pak.name.c_str());
    }

    const Uint32 t0 = SDL_GetTicks();

    if (!load_pak(pak_id, pak_source_of(pak))) {
        logs::warn("VFS: pak-queue: fail id=%d name=%s", pak_id, pak.name.c_str());
        return false;
    }

    const Uint32 elapsed = SDL_GetTicks() - t0;
    logs::info("VFS: pak-queue: done id=%d name=%s entries=%u pages=%zu ms=%u",
               pak_id, pak.name.c_str(), pak.entries_num, pak.handle->atlas_pages.size(), elapsed);
    return true;
}

bool images_t::ensure_loaded(int pak_id) {
    return ensure_loaded(pak_id, load_sync);
}

bool image_ensure_pak_loaded(int pak_id) {
    return images().ensure_loaded(pak_id);
}

bool images_t::request(int pak_id) {
    imagepak_handle* slot_ptr = slot(pak_id);
    if (slot_ptr == nullptr) {
        return false;
    }

    auto& pak = *slot_ptr;
    if (pak.name.empty()) {
        return false;
    }

    if (pak.load_status == IMAGEPAK_LOAD_FAILED) {
        return false;
    }

    if (pak.load_status == IMAGEPAK_LOAD_LOADED && pak.handle != nullptr) {
        if (options.log_resources) {
            logs::info("VFS: pak-queue: already loaded id=%d name=%s", pak_id, pak.name.c_str());
        }
        return true;
    }

    if (pak.load_status == IMAGEPAK_LOAD_QUEUED || pak.load_status == IMAGEPAK_LOAD_LOADING) {
        if (options.log_resources) {
            logs::info("VFS: pak-queue: already queued id=%d name=%s status=%d",
                       pak_id, pak.name.c_str(), static_cast<int>(pak.load_status));
        }
        return true;
    }

    set_status(pak_id, IMAGEPAK_LOAD_QUEUED);
    logs::info("VFS: pak-queue: enqueued id=%d name=%s queue_size=%zu", pak_id, pak.name.c_str(), load_queue.size());
    return true;
}

bool image_request_pak(int pak_id) {
    return images().request(pak_id);
}

bool image_request_pak(const xstring &name) {
    const int pak_id = images().find_pak(name);
    if (pak_id < 0) {
        logs::warn("VFS: pak-queue: request unknown name=%s", name.c_str());
        return false;
    }
    return images().request(pak_id);
}

void images_t::pump() {
    if (!common_inited) {
        return;
    }

    hvector<int, 32> requests;
    {
        std::scoped_lock lock(worker_requests_mutex);
        requests = worker_requests;
        worker_requests.clear();
    }
    // Already visible on screen: load all of them now instead of one per frame.
    for (const int pak_id : requests) {
        logs::info("VFS: pak-queue: load for render id=%d", pak_id);
        ensure_loaded(pak_id);
    }

    if (load_queue.empty()) {
        return;
    }

    const int pak_id = load_queue.front();
    load_queue.erase(load_queue.begin());

    imagepak_handle* slot_ptr = slot(pak_id);
    if (slot_ptr == nullptr) {
        return;
    }

    auto& pak = *slot_ptr;
    if (pak.load_status == IMAGEPAK_LOAD_LOADED && pak.handle != nullptr) {
        return;
    }
    if (pak.load_status == IMAGEPAK_LOAD_LOADING) {
        return;
    }

    logs::info("VFS: pak-queue: pump start id=%d name=%s", pak_id, pak.name.c_str());
    ensure_loaded(pak_id, load_from_queue);
}

void image_paks_pump() {
    images().pump();
}

void images_t::load_all() {
    constexpr int pharaoh_fonts_first_image_id = 18765;
    fonts_loaded = false;
    allow_updata_on_load = true;
    load_queue.clear();

    auto& fontpack = pak_list[PACK_FONT];
    if (!fontpack.handle) {
        const pak_source pharaoh_fonts{"Pharaoh_Fonts", pharaoh_fonts_first_image_id, false, true, false, false, true};
        fontpack.id = PACK_FONT;
        load_pak(PACK_FONT, pharaoh_fonts);
    } else if (image_pak_load_succeeded(fontpack.handle)) {
        set_status(PACK_FONT, IMAGEPAK_LOAD_LOADED);
    } else {
        fail(PACK_FONT);
    }
    fonts_loaded = fontpack.load_status == IMAGEPAK_LOAD_LOADED;

    for (uint8_t pakidx = 0; pakidx < pak_list.size(); ++pakidx) {
        auto& imgpak = pak_list[pakidx];
        if (imgpak.name.empty()) {
            continue;
        }

        imagepak::useridx_update(pakidx);

        const int pack_entries = imagepak::get_entries_num(imgpak.name, imgpak.system, imgpak.compact);
        if (pack_entries > 0) {
            imgpak.entries_num = pack_entries;
            layout_changed();
            imagepak::update_max_imgid(imgpak.index + imgpak.entries_num);
        }

        if (imgpak.delayed) {
            continue;
        }

        // Already loaded early (sync ensure before image_load_paks) — do not reload.
        if (imgpak.handle && imgpak.load_status == IMAGEPAK_LOAD_LOADED) {
            if (options.log_resources) {
                logs::info("VFS: Pack %d (%s) already loaded - %d groups, %d entries",
                           pakidx, imgpak.name.c_str(), imgpak.handle->image_ids().size(), imgpak.entries_num);
            }
            continue;
        }

        load_pak(pakidx, pak_source_of(imgpak));

        if (options.log_resources) {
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

    allow_updata_on_load = false;
    logs::info("[resources] data_dir=%s paks_loaded=%d pharaoh_art=%d", vfs::platform_file_manager_get_base_path(),
      loaded_count(), is_loaded(PACK_SPR_MAIN) ? 1 : 0);

    if (!fonts_loaded) {
        fonts().enable_sg3_fallback();
    }
}

void image_load_paks() {
    images().load_all();
}

imagepak* images_t::pak_by_name(const xstring& name) {
    const int pak_id = find_pak(name);
    if (pak_id < 0) {
        return nullptr;
    }

    if (!ensure_loaded(pak_id)) {
        return nullptr;
    }

    return pak_list[pak_id].handle;
}

imagepak* images_t::pak_with_groups(int pak_id) {
    const imagepak_handle* pak = slot(pak_id);
    if (pak == nullptr) {
        logs::error("pak_from_collection_id: invalid collection %d", pak_id);
        return nullptr;
    }

    if (!ensure_loaded(pak_id)) {
        return nullptr;
    }

    if (!pak->handle) {
        return nullptr;
    }

    if (pak->handle->image_ids().size() == 0) {
        logs::error(
          "pak_from_collection_id: pack %d (%s) loaded but has 0 groups - pack file may be missing or corrupted",
          pak_id, pak->name.c_str());
        return nullptr;
    }
    return pak->handle;
}

int image_id_from_group(int collection, int group) {
    imagepak* pak = images().pak_with_groups(collection);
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
        imagepak* pak = images().pak_by_name(parts[0].c_str());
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
    imagepak* pak = images().pak_with_groups(desc.pack);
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
    imagepak* handle = images().pak_with_groups(pak);
    if (handle == nullptr) {
        return nullptr;
    }

    const int img_id = image_offset(handle->get_global_image_index(id), offset);
    if (img_id < 0) {
        return nullptr;
    }
    return handle->get_image(img_id, true);
}

void images_t::invalidate_cache(int pak_id) {
    const imagepak_handle* pak = slot(pak_id);
    if (pak == nullptr) {
        return;
    }

    int begin = pak->index;
    int count = static_cast<int>(pak->entries_num);
    if (pak->handle) {
        if (pak->handle->global_image_index_offset >= 0) {
            begin = pak->handle->global_image_index_offset;
        }
        count = std::max<int>(count, pak->handle->entries_num);
        count = std::max<int>(count, pak->handle->images_array.size());
    }

    if (begin < 0 || count <= 0) {
        return;
    }

    const int end = begin + count;
    for (int id = begin; id < end && static_cast<size_t>(id) < image_cache_size; ++id) {
        image_cache[id].store(nullptr, std::memory_order_release);
    }
}

void image_invalidate_pak_cache(int pak_id) {
    images().invalidate_cache(pak_id);
}

void image_unload_pak(int pak_id) {
    images().unload(pak_id);
}

void images_t::recreate_textures() {
    bool regenerate_fonts = false;
    for (int pak_id = 0; pak_id < static_cast<int>(pak_list.size()); ++pak_id) {
        imagepak* pak = pak_list[pak_id].handle;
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
        fonts().regenerate();
    }
}

void image_recreate_all_textures() {
    images().recreate_textures();
}

const image_t* images_t::get(int id) {
    OZZY_PROFILER_FUNCTION();

    if (id < 0) {
        return nullptr;
    }

    if (static_cast<size_t>(id) >= image_cache_size) {
        return nullptr;
    }

    if (const image_t* cached = image_cache[id].load(std::memory_order_acquire)) {
        return cached;
    }

    auto image_from_pak = [&](uint8_t pakidx) -> const image_t* {
        if (!ensure_loaded(pakidx)) {
            return nullptr;
        }
        const image_t* img = pak_list[pakidx].handle->get_image(id);
        if (img != nullptr) {
            image_cache[id].store(img, std::memory_order_release);
        }
        return img;
    };

    if (const imagepak_layout_t* paks_layout = layout_for_read()) {
        const auto& segments = paks_layout->segments;
        auto segment = std::upper_bound(segments.begin(), segments.end(), id,
          [](int value, const image_id_segment& s) { return value < s.begin; });
        if (segment == segments.begin()) {
            return nullptr;
        }
        --segment;

        svector<uint8_t, IMAGE_PAK_SLOTS> candidates;
        for (int i = 0; i < segment->paks_num; ++i) {
            candidates.push_back(paks_layout->segment_paks[segment->first_pak + i]);
        }
        for (const uint8_t pakidx : candidates) {
            if (const image_t* img = image_from_pak(pakidx)) {
                return img;
            }
        }
        return nullptr;
    }

    for (uint8_t pakidx = 1; pakidx < pak_list.size(); ++pakidx) {
        const auto& pak = pak_list[pakidx];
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

const image_t* image_get(int id) {
    return images().get(id);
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
