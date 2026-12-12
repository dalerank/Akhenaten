#pragma once

#include "graphics/image.h"
#include "core/vfs/vfs.h"
#include "core/xstring.h"
#include "core/bstring.h"
#include "core/custom_span.hpp"
#include "config/font_config.h"

#include <vector>

#define PAK_HEADER_INFO_BYTES 80
#define PAK_HEADER_SIZE_BASE PAK_HEADER_INFO_BYTES + (PAK_GROUPS_MAX * 2) // total = 680 bytes

#define PAK_IMAGE_ENTRY_SIZE 64

class buffer;

class imagepak {
public:
    using bmp_name = bstring<200>;
    enum {
        PAK_GROUPS_MAX = 300,
    };

private:
    bool userpack;
    bool has_system_bmp;
    uint8_t pack;
    uint16_t useridx;

    static int max_seen_imgid;
    static int max_seen_useridx;

    int version;
    size_t groups_num;
    std::array<bmp_name, PAK_GROUPS_MAX> bmp_names;
    uint16_t num_bmp_names = 0;
    uint16_t group_image_ids[PAK_GROUPS_MAX];

    bool should_load_system_sprites;
    bool should_convert_fonts;
    bool should_compact_system;
    xstring source_name;
    int source_index;

    bool load_pak(vfs::path pak_name, int starting_index);
    bool load_zip_pak(vfs::path pak_name, int starting_index);

    static int convert_uncompressed(buffer* buf, const image_t& img);
    static int convert_compressed(buffer* buf, int data_length, const image_t& img);
    static int convert_footprint_tile(buffer* buf, const image_t& img, int x_offset, int y_offset);
    static int convert_isometric_footprint(buffer* buf, const image_t& img);
    static bool is_pixel_transparent(color pixel);
    static void convert_to_plain_white(image_t& img);
    static void add_edge_to_letter(image_t& img);
    static void create_special_fonts(std::vector<image_t>* images, int start_index);
    static bool is_font_glyph_in_range(const image_t& img, e_font font_start, e_font font_end);
    static buffer* load_external_data(const image_t& img);
    static int isometric_calculate_top_height(image_t& img);
    static void isometric_clear_top_height(image_t& img);
    static bool convert_image_data(buffer* buf, image_t& img, bool convert_fonts);

public:
    xstring name;
    std::vector<atlas_data_t> atlas_pages;

    uint16_t entries_num;
    std::vector<image_t> images_array;

    int global_image_index_offset = 0;

    imagepak(uint8_t ipack, xstring pak_name, int starting_index, bool system_sprites = false, bool fonts = false, bool custom = false, bool compact_system = false);
    ~imagepak();

    bool reload_textures();

    span_const<bmp_name> names();
    span_const<uint16_t> image_ids();

    const image_t *front() const { return &images_array.front(); }
    const image_t *back() const { return &images_array.back(); }

    inline int get_entry_count() const { return entries_num; }
    int get_global_image_index(int group);
    image_desc get_image_desc(const xstring &name) const;
    inline uint16_t get_user_idx() const { return useridx; }
    inline uint8_t get_pack() const { return pack; }
    const image_t* get_image(int id, bool relative = false);
    bool loaded_system_sprites() const { return should_load_system_sprites; }
    static void useridx_update(int index);
    static int get_max_useridx() { return max_seen_useridx; }

    static void update_max_imgid(int imgid);
    static int get_maxseen_imgid() { return max_seen_imgid; }
    static int get_entries_num(xstring pak_name, bool load_system_sprites = true, bool compact_system = false);

    void cleanup_and_destroy();
};

int isometric_foot_first_row(int width, int height, int x);
void isometric_clear_above_foot(color *pixels, int stride, int width, int height);
int isometric_split_top(color* pixels, int stride, int width, int height, bool footprint_high);
