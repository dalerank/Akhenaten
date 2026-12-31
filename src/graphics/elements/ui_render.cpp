#include "ui.h"

#include "graphics/painter.h"
#include "graphics/elements/lang_text.h"
#include "graphics/elements/ui_imgui.h"
#include "graphics/font.h"
#include "graphics/render_device.h"
#include "graphics/render_stats.h"
#include "graphics/video.h"

namespace ui {

    namespace {

        int g_record_depth = 0;

        struct record_scope {
            render_stats::recorded_scope recorded;
            render_stats::phase_scope phase{render_stats::phase_ui_record};
            bool outer = g_record_depth == 0;
            bool active = !outer || imgui_record_begin();

            record_scope() {
                if (active) {
                    ++g_record_depth;
                }
            }

            ~record_scope() {
                if (!active) {
                    return;
                }
                --g_record_depth;
                if (outer) {
                    imgui_record_end();
                }
            }

            explicit operator bool() const { return active; }
        };

    } // namespace

    namespace draw {

        void image(int image_id, vec2i pos, color mask, float scale, ImgFlags flags) {
            record_scope rec;
            if (rec) {
                make_painter().img_generic(image_id, pos, mask, scale, flags);
            }
        }

        void image_isometric(int image_id, vec2i pos, color mask, float scale, ImgFlags flags) {
            record_scope rec;
            if (rec) {
                make_painter().img_isometric(image_id, pos, mask, scale, flags);
            }
        }

        void fill_rect(vec2i pos, vec2i size, color clr) {
            record_scope rec;
            if (rec) {
                make_painter().fill_rect(pos, size, clr);
            }
        }

        void rect(vec2i pos, vec2i size, color clr) {
            record_scope rec;
            if (rec) {
                make_painter().draw_rect(pos, size, clr);
            }
        }

        void shade_rect(vec2i pos, vec2i size, int alpha) {
            record_scope rec;
            if (rec) {
                make_painter().fill_rect(pos, size, color(alpha) << COLOR_BITSHIFT_ALPHA);
            }
        }

        void dot_rows(vec2i pos, vec2i size, int step, uint32_t seed, color clr) {
            record_scope rec;
            if (rec) {
                g_render.draw_dot_rows(pos, size, step, seed, clr);
            }
        }

        void turn_grey(vec2i pos, vec2i size, int brightness, vec2i limits) {
            record_scope rec;
            if (rec) {
                g_render.turn_grey(pos, size, brightness, limits);
            }
        }

        void line(vec2i from, vec2i to, color clr) {
            record_scope rec;
            if (rec) {
                g_render.draw_line(from, to, clr);
            }
        }

        void hline(vec2i pos, int width, color clr) {
            line(pos, pos + vec2i{width, 0}, clr);
        }

        void vline(vec2i pos, int height, color clr) {
            line(pos, pos + vec2i{0, height}, clr);
        }

        void pixel(vec2i pos, color clr) {
            record_scope rec;
            if (rec) {
                g_render.draw_pixel(pos, clr);
            }
        }

        void outer_panel(vec2i pos, vec2i size_blocks) {
            record_scope rec;
            if (rec) {
                outer_panel_draw(pos, size_blocks.x, size_blocks.y);
            }
        }

        void outer_panel_exact(vec2i pos, vec2i size) {
            record_scope rec;
            if (rec) {
                outer_panel_draw_exact(pos, size);
            }
        }

        void inner_panel(vec2i pos, vec2i size_blocks) {
            record_scope rec;
            if (rec) {
                inner_panel_draw(pos, size_blocks);
            }
        }

        void unbordered_panel(vec2i pos, vec2i size_blocks) {
            record_scope rec;
            if (rec) {
                unbordered_panel_draw(pos.x, pos.y, size_blocks.x, size_blocks.y);
            }
        }

        void small_panel(vec2i pos, int width_blocks, int type, color mask) {
            record_scope rec;
            if (rec) {
                small_panel_draw_colored(pos, width_blocks, type, mask);
            }
        }

        void button_border(vec2i pos, vec2i size, bool focused) {
            record_scope rec;
            if (rec) {
                button_border_draw(pos, size, focused);
            }
        }

        void large_label(pcstr str, vec2i pos, vec2i size, int type, e_font font) {
            record_scope rec;
            if (!rec) {
                return;
            }
            large_label_draw(pos, size.x / 16, type);
            const int letter_height = fonts().definition(font)->line_height;
            text_draw_centered((uint8_t*)str, pos.x + 1, pos.y + (size.y - letter_height) / 2, size.x, font, 0);
        }

        void text(pcstr str, vec2i pos, e_font font, int box_width) {
            record_scope rec;
            if (rec) {
                lang_text_draw(str, pos, font, box_width);
            }
        }

        void text_centered(pcstr str, vec2i pos, int box_width, e_font font, color clr) {
            record_scope rec;
            if (rec) {
                text_draw_centered(str, pos.x, pos.y, box_width, font, clr);
            }
        }

        void text_multiline(pcstr str, vec2i pos, int box_width, e_font font, color clr) {
            record_scope rec;
            if (rec) {
                text_draw_multiline(str, pos, box_width, font, clr);
            }
        }

        void text_multiline_centered(pcstr str, vec2i pos, int box_width, e_font font, color clr) {
            record_scope rec;
            if (rec) {
                text_draw_multiline_centered(str, pos, box_width, font, clr);
            }
        }

        void text_colored(pcstr str, vec2i pos, e_font font, color clr, int box_width) {
            record_scope rec;
            if (!rec) {
                return;
            }
            if (box_width > 0) {
                text_draw_centered(str, pos.x, pos.y, box_width, font, clr);
            } else if (text_cursor().capture_active()) {
                text_draw((const uint8_t*)str, pos.x, pos.y + 3, font, clr);
            } else {
                lang_text_draw_colored(str, pos.x, pos.y, font, clr);
            }
        }

        void year(int value, vec2i pos, e_font font) {
            record_scope rec;
            if (rec) {
                lang_text_draw_year(value, pos.x, pos.y, font);
            }
        }

        void rich_text(pcstr str, vec2i pos, e_font font, int box_width, int height_lines, rich_text_t::margin_t margin,
          bool centered) {
            record_scope rec;
            if (!rec) {
                return;
            }
            rich_text_t text;
            text.set_fonts(font, FONT_NORMAL_YELLOW);
            text.set_margin(margin);
            text.draw(str, pos, box_width, height_lines, false, centered);
        }

        void rich(rich_text_t& text, pcstr str, vec2i pos, int box_width, int height_lines, bool scrollbar) {
            record_scope rec;
            if (!rec) {
                return;
            }
            text.draw(str, pos, box_width, height_lines, false);
            if (scrollbar) {
                text.draw_scrollbar(vec2i{-16, 0});
            }
        }

        void rich_scrollbar(rich_text_t& text) {
            record_scope rec;
            if (rec) {
                text.draw_scrollbar(vec2i{-16, 0});
            }
        }

        void clip(vec2i pos, vec2i size) {
            record_scope rec;
            if (rec) {
                g_render.set_clip_rectangle(pos, size.x, size.y);
            }
        }

        void clip_reset() {
            record_scope rec;
            if (rec) {
                g_render.reset_clip_rectangle();
            }
        }

        void cursor_insert(vec2i pos) {
            record_scope rec;
            if (!rec) {
                return;
            }
            const vec2i c = pos + vec2i{text_cursor().x_offset(), text_cursor().y_offset()};
            g_render.draw_line(vec2i{c.x - 3, c.y - 3}, vec2i{c.x + 1, c.y - 3}, COLOR_WHITE);
            g_render.draw_line(vec2i{c.x - 1, c.y - 3}, vec2i{c.x - 1, c.y + 13}, COLOR_WHITE);
            g_render.draw_line(vec2i{c.x - 3, c.y + 14}, vec2i{c.x + 1, c.y + 14}, COLOR_WHITE);
            text_cursor().consume_capture();
        }

        void cursor_block(vec2i pos, int width) {
            record_scope rec;
            if (!rec) {
                return;
            }
            const int w = width > 0 ? width : text_cursor().width();
            make_painter().fill_rect(pos + vec2i{text_cursor().x_offset(), 14}, vec2i{w, 2}, COLOR_WHITE);
            text_cursor().consume_capture();
        }

        void cursor_capture(int cursor_position, int offset_start, int offset_end) {
            record_scope rec;
            if (rec) {
                text_cursor().capture(cursor_position, offset_start, offset_end);
            }
        }

        void cursor_consume() {
            record_scope rec;
            if (rec) {
                text_cursor().consume_capture();
            }
        }

        void saved_texture(int texture_id, vec2i pos, vec2i size) {
            record_scope rec;
            if (rec) {
                g_render.draw_saved_texture_to_screen(texture_id, pos.x, pos.y, size.x, size.y);
            }
        }

        void texture_icon(void* texture, vec2i pos, vec2i size, color mask, float scale, ImgFlags flags) {
            record_scope rec;
            if (rec && texture) {
                make_painter().draw(
                  sprite_request{(texture_handle)texture, {0, 0}, size, pos, scale, scale, mask, 0, flags});
            }
        }

        void background(int image_id, vec2i pos, float scale, bool fit) {
            record_scope rec;
            if (rec) {
                painter ctx = make_painter();
                graphics_draw_background(ctx, image_id, scale, pos, fit);
            }
        }

        void video(vec2i pos, vec2i size) {
            record_scope rec;
            if (!rec) {
                return;
            }
            if (size.x > 0) {
                video_draw_in_rect(pos.x, pos.y, size.x, size.y);
            } else {
                video_draw(pos.x, pos.y);
            }
        }

    } // namespace draw

    size_t command_mark() {
        return imgui_command_mark();
    }

    void move_commands_below(size_t from, size_t below) {
        imgui_move_commands_below(from, below);
    }

} // namespace ui
