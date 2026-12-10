#include "ui.h"

#include "core/hvector.h"
#include "graphics/painter.h"
#include "graphics/elements/lang_text.h"
#include "graphics/elements/ui_imgui.h"
#include "graphics/font.h"
#include "graphics/render_device.h"
#include "graphics/render_stats.h"
#include "graphics/video.h"

#include <algorithm>

namespace ui {

    static hvector<ui::cmd_t, 16> g_ui_commands;

    void execute_ui_command(painter& ctx, const ui::cmd_t& cmd) {
        switch (cmd.type) {
        case cmd_t::image:
            ctx.img_generic(cmd.image_id, cmd.pos, cmd.mask, cmd.scale, cmd.img_flags);
            break;

        case cmd_t::image_isometric:
            ctx.img_isometric(cmd.image_id, cmd.pos, cmd.mask, cmd.scale, cmd.img_flags);
            break;

        case cmd_t::fill_rect:
            ctx.fill_rect(cmd.pos, cmd.size, cmd.clr);
            break;

        case cmd_t::draw_rect:
            ctx.draw_rect(cmd.pos, cmd.size, cmd.clr);
            break;

        case cmd_t::h_line:
            g_render.draw_line(cmd.pos, cmd.pos + vec2i{cmd.box_width, 0}, cmd.clr);
            break;

        case cmd_t::v_line:
            g_render.draw_line(cmd.pos, cmd.pos + vec2i{0, cmd.box_width}, cmd.clr);
            break;

        case cmd_t::panel_outer:
            outer_panel_draw(cmd.pos, cmd.size.x, cmd.size.y);
            break;

        case cmd_t::panel_inner:
            inner_panel_draw(cmd.pos, cmd.size);
            break;

        case cmd_t::text:
            if (!!(cmd.flags & UiFlags_LabelMultiline)) {
                text_draw_multiline(cmd.str.c_str(), cmd.pos, cmd.box_width, cmd.font, 0);
            } else {
                lang_text_draw(cmd.str.c_str(), cmd.pos, cmd.font, cmd.box_width);
            }
            break;

        case cmd_t::text_centered:
            text_draw_centered(cmd.str.c_str(), cmd.pos.x, cmd.pos.y, cmd.box_width, cmd.font, cmd.clr);
            break;

        case cmd_t::text_multiline:
            text_draw_multiline(cmd.str.c_str(), cmd.pos, cmd.box_width, cmd.font, cmd.clr);
            break;

        case cmd_t::text_multiline_centered:
            text_draw_multiline_centered(cmd.str.c_str(), cmd.pos, cmd.box_width, cmd.font, cmd.clr);
            break;

        case cmd_t::lang_text_year:
            lang_text_draw_year(cmd.year, cmd.pos.x, cmd.pos.y, cmd.font);
            break;

        case cmd_t::text_colored:
            if (cmd.box_width > 0) {
                text_draw_centered(cmd.str.c_str(), cmd.pos.x, cmd.pos.y, cmd.box_width, cmd.font, cmd.clr);
            } else if (text_cursor_capture_active()) {
                text_draw((const uint8_t*)cmd.str.c_str(), cmd.pos.x, cmd.pos.y + 3, cmd.font, cmd.clr);
            } else {
                lang_text_draw_colored(cmd.str.c_str(), cmd.pos.x, cmd.pos.y, cmd.font, cmd.clr);
            }
            break;

        case cmd_t::text_rich: {
            rich_text_t rich_text;
            rich_text.set_fonts(cmd.font, FONT_NORMAL_YELLOW);
            rich_text.set_margin(cmd.margin);
            const bool centered = !!(cmd.flags & UiFlags_AlignCentered);
            rich_text.draw(cmd.str.c_str(), cmd.pos, cmd.box_width, cmd.size.y, false, centered);
            break;
        }

        case cmd_t::clip_set:
            g_render.set_clip_rectangle(cmd.pos, cmd.size.x, cmd.size.y);
            break;

        case cmd_t::clip_reset:
            g_render.reset_clip_rectangle();
            break;

        case cmd_t::button_border:
            button_border_draw(cmd.pos, cmd.size, cmd.img_flags != 0);
            break;

        case cmd_t::small_panel:
            small_panel_draw_colored(cmd.pos, cmd.box_width, cmd.image_id, cmd.mask);
            break;

        case cmd_t::shade_rect:
            ctx.fill_rect(cmd.pos, cmd.size, color(cmd.image_id) << COLOR_BITSHIFT_ALPHA);
            break;

        case cmd_t::large_label: {
            large_label_draw(cmd.pos, cmd.box_width, cmd.image_id);
            const int letter_height = fonts().definition(cmd.font)->line_height;
            text_draw_centered((uint8_t*)cmd.str.c_str(), cmd.pos.x + 1, cmd.pos.y + (cmd.size.y - letter_height) / 2,
              cmd.size.x, cmd.font, 0);
            break;
        }

        case cmd_t::rich_draw:
            if (cmd.rt) {
                cmd.rt->draw(cmd.str.c_str(), cmd.pos, cmd.box_width, cmd.size.y, false);
                if (!(cmd.flags & UiFlags_NoScroll)) {
                    cmd.rt->draw_scrollbar(vec2i{-16, 0});
                }
            }
            break;

        case cmd_t::rich_scrollbar:
            if (cmd.rt) {
                cmd.rt->draw_scrollbar(vec2i{-16, 0});
            }
            break;

        case cmd_t::cursor_capture:
            text_capture_cursor(cmd.pos.x, cmd.pos.y, cmd.box_width);
            break;

        case cmd_t::cursor_consume:
            text_cursor_consume_capture();
            break;

        case cmd_t::cursor_insert: {
            const vec2i c = cmd.pos + vec2i{text_cursor_x_offset(), text_cursor_y_offset()};
            g_render.draw_line(vec2i{c.x - 3, c.y - 3}, vec2i{c.x + 1, c.y - 3}, COLOR_WHITE);
            g_render.draw_line(vec2i{c.x - 1, c.y - 3}, vec2i{c.x - 1, c.y + 13}, COLOR_WHITE);
            g_render.draw_line(vec2i{c.x - 3, c.y + 14}, vec2i{c.x + 1, c.y + 14}, COLOR_WHITE);
            text_cursor_consume_capture();
            break;
        }
        case cmd_t::cursor_block: {
            const int w = cmd.box_width > 0 ? cmd.box_width : text_cursor_width();
            ctx.fill_rect(cmd.pos + vec2i{text_cursor_x_offset(), 14}, vec2i{w, 2}, COLOR_WHITE);
            text_cursor_consume_capture();
            break;
        }

        case cmd_t::saved_texture:
            g_render.draw_saved_texture_to_screen(cmd.image_id, cmd.pos.x, cmd.pos.y, cmd.size.x, cmd.size.y);
            break;

        case cmd_t::background:
            graphics_draw_background(ctx, cmd.image_id, cmd.scale, cmd.pos, cmd.box_width != 0);
            break;

        case cmd_t::line:
            g_render.draw_line(cmd.pos, cmd.size, cmd.clr);
            break;

        case cmd_t::pixel:
            g_render.draw_pixel(cmd.pos, cmd.clr);
            break;

        case cmd_t::panel_outer_exact:
            outer_panel_draw_exact(cmd.pos, cmd.size);
            break;

        case cmd_t::video:
            if (cmd.size.x > 0) {
                video_draw_in_rect(cmd.pos.x, cmd.pos.y, cmd.size.x, cmd.size.y);
            } else {
                video_draw(cmd.pos.x, cmd.pos.y);
            }
            break;

        case cmd_t::panel_unbordered:
            unbordered_panel_draw(cmd.pos.x, cmd.pos.y, cmd.size.x, cmd.size.y);
            break;

        case cmd_t::texture_icon:
            if (cmd.sdl_texture) {
                painter tex_ctx = make_painter();
                tex_ctx.draw(sprite_request{(SDL_Texture*)cmd.sdl_texture, {0, 0}, cmd.size, cmd.pos, cmd.scale,
                  cmd.scale, cmd.mask, 0, (ImgFlags)cmd.img_flags});
            }
            break;

        default:
            break;
        }
    }

    static bool g_running = false;

    static void run_commands() {
        render_stats::recorded_scope recorded;
        render_stats::phase_scope phase(render_stats::phase_ui);
        if (!imgui_record_begin()) {
            g_ui_commands.clear();
            return;
        }
        g_running = true;
        painter ctx = make_painter();
        for (size_t i = 0; i < g_ui_commands.size(); ++i) {
            const size_t queued = g_ui_commands.size();
            const cmd_t cmd = std::move(g_ui_commands[i]);
            execute_ui_command(ctx, cmd);
            std::rotate(g_ui_commands.begin() + i + 1, g_ui_commands.begin() + queued, g_ui_commands.end());
        }
        g_ui_commands.clear();
        g_running = false;
        imgui_record_end();
    }

    void push_cmd(cmd_t&& cmd) {
        g_ui_commands.push_back(std::move(cmd));
        if (!g_running) {
            run_commands();
        }
    }

    size_t command_mark() {
        return imgui_command_mark();
    }

    void move_commands_below(size_t from, size_t below) {
        imgui_move_commands_below(from, below);
    }

    void flush_commands() {
        render_stats::recorded_scope recorded;
        render_stats::phase_scope phase(render_stats::phase_ui);
        imgui_end_pass();
    }

    void reset_ui_command_queue() {
        imgui_discard_pass();
    }

} // namespace ui
