#pragma once

#include "content/file_formats.h"
#include "core/string.h"
#include "core/vec2i.h"
#include "core/color.h"
#include "core/texture_handle.h"

#include <cstdint>
#include <functional>

struct painter;
struct image_t;
struct SDL_Window;
struct buffer_texture;

enum e_custome_image_type {
    CUSTOM_IMAGE_NONE = 0,
    CUSTOM_IMAGE_EXTERNAL = 1,
    CUSTOM_IMAGE_MINIMAP = 2,
    CUSTOM_IMAGE_VIDEO = 3,
    CUSTOM_IMAGE_EMPIRE_MAP = 4,
    CUSTOM_IMAGE_RED_FOOTPRINT = 5,
    CUSTOM_IMAGE_GREEN_FOOTPRINT = 6,
    CUSTOM_IMAGE_CLOUDS = 7,
    CUSTOM_IMAGE_MAX = 8
};

struct render_material_t {
    texture_handle texture;
    int blend;
    bool linear;
};

struct sprite_draw_t {
    uint16_t material;
    int src_x, src_y, src_w, src_h;
    float dst_x, dst_y, dst_w, dst_h;
    uint8_t r, g, b, a;
    double angle;
    bool mirrored;
    uint16_t clip = 0;
};

struct gpu_color {
    uint8_t r, g, b, a;
};

struct render_geometry_t {
    const float* xy;
    int xy_stride;
    const gpu_color* colors;
    int color_stride;
    const float* uv;
    int uv_stride;
    int num_vertices;
    const void* indices;
    int num_indices;
    int index_size;
};

struct render_sink_t {
    virtual ~render_sink_t() = default;
    virtual void sprite(const render_material_t& material, const sprite_draw_t& sprite, vec2i texture_size, rect clip)
      = 0;
    virtual void deferred(std::function<void()> call) = 0;
};

struct graphics_renderer_interface {
    void clear_screen();
    void set_clip_rectangle(vec2i pos, int width, int height);
    bool inside_clip_rectangle(vec2i pos);
    rect clip_rectangle();
    void reset_clip_rectangle();
    void apply_filter();

    void draw_line(vec2i start, vec2i end, color color);
    void draw_pixel(vec2i pixel, color color);
    void draw_rect(vec2i start, vec2i size, color color);
    void fill_rect(vec2i start, vec2i size, color color);
    void draw_dot_rows(vec2i start, vec2i size, int step, uint32_t seed, color color);
    void turn_grey(vec2i start, vec2i size, int brightness, vec2i limits);
    uint16_t material(texture_handle texture, int blend, bool linear);
    void draw_sprite(const sprite_draw_t& sprite);
    void set_sink(render_sink_t* sink);
    void draw_geometry(const render_material_t& material, const render_geometry_t& geometry, rect clip);

    bool save_screen_buffer(color* pixels, int x, int y, int width, int height, int row_width);
    bool restore_screen_buffer(const color* pixels, int x, int y, int width, int height);

    void create_custom_texture(int type, int width, int height);
    int has_custom_texture(int type);
    color* get_custom_texture_buffer(int type, int* actual_texture_width);
    void release_custom_texture_buffer(int type);
    void update_custom_texture(int type);
    texture_handle get_custom_texture(int type);
    void update_custom_texture_from(int type, const color* buffer, int x_offset, int y_offset, int width, int height);
    void update_custom_texture_yuv(int type, const uint8_t* y_data, int y_width, const uint8_t* cb_data, int cb_width,
      const uint8_t* cr_data, int cr_width);
    void draw_texture_advanced(const image_t* img, float x, float y, color color, float scale_x, float scale_y,
      double angle, int disable_coord_scaling);
    void draw_custom_texture(int type, int x, int y, float scale);

    int save_texture_from_screen(int image_id, vec2i pos, int width, int height);
    int ensure_saved_texture(int image_id, int width, int height);
    bool begin_saved_texture_target(int image_id);
    void end_saved_texture_target();
    void delete_saved_texture(int image_id);
    void draw_saved_texture_to_screen(int image_id, int x, int y, int width, int height);
    void clear_saved_texture(int image_id, color clr);
    void set_texture_scale_mode(texture_handle texture, float scale_factor, bool force_linear);
    unsigned int premult_alpha();
    unsigned int straight_alpha();
    bool is_straight_alpha(texture_handle texture);

    vec2i get_max_image_size();

    texture_handle create_texture_from_buffer(color* p_data, int width, int height);
    void destroy_texture(texture_handle texture);
    texture_handle grayscale_texture(texture_handle source, vec2i offset, vec2i size);
    texture_handle take_grayscale_texture(texture_handle source, vec2i offset, vec2i size);
    void forget_grayscale_textures();
    texture_handle create_texture_from_png_buffer(void* p_data, int size, vec2i& txsize);

    bool has_texture_scale_mode();

    bool save_texture_to_file(pcstr filename, texture_handle tex, e_file_format file_format = FILE_FORMAT_BMP);
    float scale();

    /**
     * Returns whether the window must always be fullscreen
     * @return true when only fullscreen can be used, false otherwise
     */
    bool is_fullscreen_only();

    void imgui_init();
    void imgui_shutdown();
    void imgui_new_frame();
    void imgui_render();
    SDL_Window* window();

private:
    template <typename F>
    static bool defer_to_sink(F&& call);
    static texture_handle create_grayscale_texture(texture_handle tx, vec2i offset, vec2i size);
    static buffer_texture* get_saved_texture_info(int texture_id);
    static void set_texture_color_and_scale_mode(texture_handle texture, color color, float scale);
    static void draw_texture(const image_t* img, int x, int y, color color, float scale);
};

extern graphics_renderer_interface g_render;

void set_render_scale(painter& ctx, float scale);
