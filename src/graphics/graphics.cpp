#include "graphics/graphics.h"
#include "graphics/image.h"
#include "graphics/painter.h"
#include "core/main_thread.h"

#include "core/profiler.h"
#include "graphics/render_device.h"
#include "graphics/render_stats.h"
#include "graphics/screen.h"
#include "core/thread_pools.h"

#include <vector>
#include <algorithm>
#include <cassert>
#include <queue>

ImageDraw::render_command_vec g_render_commands;
ImageDraw::render_command_vec g_render_subcommands;
ImageDraw::render_command_vec g_render_debug_commands;
ImageDraw::render_command_block g_parallel_block_commands;
ImageDraw::render_command_block g_parallel_block_subcommands;

namespace {
    struct render_sort_key {
        uint64_t hi;
        uint64_t lo;

        uint32_t index() const { return static_cast<uint32_t>(lo); }
        bool operator<(const render_sort_key& rhs) const { return hi != rhs.hi ? hi < rhs.hi : lo < rhs.lo; }
    };

    render_sort_key make_sort_key(const render_command_t& command, uint32_t index) {
        const vec2i p = command.use_sort_pixel ? command.sort_pixel : command.pixel;
        const uint32_t y_ascending = static_cast<uint32_t>(p.y) ^ 0x80000000u;
        const uint32_t x_descending = ~(static_cast<uint32_t>(p.x) ^ 0x80000000u);
        return {(uint64_t(command.layer) << 32) | y_ascending, (uint64_t(x_descending) << 32) | index};
    }

    std::vector<render_sort_key> g_render_sort_keys;
    std::vector<render_sort_key> g_render_sort_merged;
} // namespace

void graphics_draw_line(vec2i start, vec2i end, color color) {
    g_render.draw_line(start, end, color);
}
void graphics_draw_vertical_line(vec2i start, int ny, color color) {
    g_render.draw_line(start, vec2i{start.x, start.y + ny}, color);
}
void graphics_draw_horizontal_line(vec2i start, int nx, color color) {
    g_render.draw_line(start, vec2i{start.x + nx, start.y}, color);
}
void graphics_draw_pixel(vec2i pixel, color color) {
    g_render.draw_pixel(pixel, color);
}
void graphics_draw_rect(vec2i start, vec2i size, color color) {
    g_render.draw_rect(start, size, color);
}
void graphics_fill_rect(vec2i start, vec2i size, color color) {
    g_render.fill_rect(start, size, color);
}

void graphics_shade_rect(vec2i start, vec2i size, int darkness) {
    color alpha = (darkness << COLOR_BITSHIFT_ALPHA);
    g_render.fill_rect(start, size, alpha);
}

void ui::textured::graphics_draw_background(painter& ctx, int image_id, float scale, vec2i offset, bool fit) {
    const image_t* img = image_get(image_id);
    if (!img || img->width <= 0 || img->height <= 0) {
        return;
    }

    float fit_scale = scale;
    if (fit && img->width >= 500 && img->height >= 350) {
        float fit_x = (float)screen_width() / (float)img->width;
        float fit_y = (float)screen_height() / (float)img->height;
        fit_scale = std::max(fit_x, fit_y) * scale;
    }

    const int scaled_w = (int)(img->width * fit_scale);
    const int scaled_h = (int)(img->height * fit_scale);
    const int x = (screen_width() - scaled_w) / 2;
    const int y = (screen_height() - scaled_h) / 2;
    ctx.draw_image(img, vec2i{x, y} + offset, COLOR_MASK_NONE, fit_scale);
}

void ImageDraw::execute_render_command(painter& ctx, const render_command_t& command) {
    OZZY_PROFILER_FUNCTION();
    const uint32_t mask = command.tint == COLOR_MASK_NONE ? command.mask : color_mul(command.mask, command.tint);

    if (command.location != nullptr) {
        OZZY_PROFILER_TAG("location", command.location);
    }

    switch (command.rtype) {
    case render_command_t::ert_drawtile: {
        ctx.isometric_from_drawtile(command.image_id, command.pixel, mask, command.flags);
        }
        break;

    case render_command_t::ert_drawtile_top: {
        ctx.isometric_from_drawtile_top(command.image_id, command.pixel, mask, command.flags);
        }
        break;

    case render_command_t::ert_drawtile_full: {
        const image_t* img = ctx.isometric_from_drawtile(command.image_id, command.pixel, mask, command.flags);
        int offset_y = image_iso_top_offset_y(img);
        const vec2i pixel = command.pixel - vec2i{0, offset_y};
        ctx.isometric_from_drawtile_top(command.image_id, pixel, mask, command.flags);
        }
        break;

    case render_command_t::ert_generic: {
        ctx.img_generic(command.image_id, command.pixel, mask, command.scale, command.flags);
        }
        break;

    case render_command_t::ert_ornament: {
        ctx.img_ornament(command.image_id, command.base_id, command.pixel.x, command.pixel.y, mask, command.scale);
        }
        break;

    case render_command_t::ert_sprite: {
        ctx.img_sprite(command.image_id, command.pixel, mask, command.scale, command.flags);
        }
        break;

    case render_command_t::ert_from_below: {
        ctx.img_from_below(command.image_id, command.pixel.x, command.pixel.y, mask, command.scale);
        }
        break;

    case render_command_t::ert_draw_rect:
        ctx.draw_rect(command.pixel, command.size, mask);
        break;
    }

    int sid = command.start_subcommand;
    if (sid != -1) {
        for (sid = command.start_subcommand; sid <= command.finish_subcommand; ++sid) {
            const render_command_t *subcommand = &g_render_subcommands[sid];
            execute_render_command(ctx, *subcommand);
        }
    }
}

void ImageDraw::prepare_parallel_render_blocks(size_t num_blocks) {
    g_parallel_block_commands.resize(num_blocks);
    g_parallel_block_subcommands.resize(num_blocks);
    for (size_t i = 0; i < num_blocks; ++i) {
        g_parallel_block_commands[i].clear();
        g_parallel_block_subcommands[i].clear();
    }
}

ImageDraw::render_command_block& ImageDraw::parallel_block_commands() {
    return g_parallel_block_commands;
}

ImageDraw::render_command_block& ImageDraw::parallel_block_subcommands() {
    return g_parallel_block_subcommands;
}

ImageDraw::render_command_vec& ImageDraw::parallel_block_commands(int blk) {
    return g_parallel_block_commands[blk];
}

ImageDraw::render_command_vec& ImageDraw::parallel_block_subcommands(int blk) {
    return g_parallel_block_subcommands[blk];
}

void ImageDraw::merge_block_commands_into_global(const render_command_block& block_commands, const render_command_block & block_subcommands) {
    render_stats::phase_scope phase(render_stats::phase_merge);
    for (size_t b = 0; b < block_commands.size(); b++) {
        const auto& subcmds = block_subcommands[b];
        const size_t sub_offset = g_render_subcommands.size();
        g_render_subcommands.insert(g_render_subcommands.end(), subcmds.begin(), subcmds.end());

        for (const auto& cmd : block_commands[b]) {
            render_command_t c = cmd;
            if (c.start_subcommand >= 0) {
                c.start_subcommand += static_cast<int>(sub_offset);
                c.finish_subcommand += static_cast<int>(sub_offset);
            }
            g_render_commands.push_back(c);
        }
    }
}

render_command_t& ImageDraw::create_command(painter& ctx, render_command_t::e_render_type rt) {
    if (!ctx.command_buffer) {
        main_thread::check("ImageDraw::create_command");
    }
    render_command_vec* dst = ctx.command_buffer ? ctx.command_buffer : &g_render_commands;
    auto& command = dst->emplace_back();
    command.rtype = rt;
    command.tint = ctx.tile_tint;
    return command;
}

render_command_t &ImageDraw::create_dcommand(render_command_t::e_render_type rt) {
    auto& command = g_render_debug_commands.emplace_back();
    command.rtype = rt;
    return command;
}

render_command_t& ImageDraw::active_command(painter& ctx) {
    if (ctx.command_buffer && !ctx.command_buffer->empty())
        return ctx.command_buffer->back();

    return g_render_commands.back();
}

render_command_t& ImageDraw::create_subcommand(painter& ctx, render_command_t::e_render_type rt) {
    OZZY_PROFILER_FUNCTION();
    render_command_vec* cmds = ctx.command_buffer ? ctx.command_buffer : &g_render_commands;
    render_command_vec* subcmds = ctx.subcommand_buffer ? ctx.subcommand_buffer : &g_render_subcommands;
    if (!ctx.command_buffer || !ctx.subcommand_buffer) {
        main_thread::check("ImageDraw::create_subcommand");
    }

    if (cmds->empty()) {
        return create_command(ctx, rt);
    }

    int last_idx = static_cast<int>(cmds->size()) - 1;
    while (last_idx >= 0 && (*cmds)[last_idx].layer == render_command_t::layer_ground) {
        --last_idx;
    }
    if (last_idx < 0) {
        return create_command(ctx, rt);
    }
    auto& subcommand = subcmds->emplace_back();
    int new_idx = static_cast<int>(subcmds->size()) - 1;

    if ((*cmds)[last_idx].start_subcommand == -1) {
        (*cmds)[last_idx].start_subcommand = new_idx;
        (*cmds)[last_idx].finish_subcommand = new_idx;
    } else {
        assert((*cmds)[last_idx].finish_subcommand == new_idx - 1);
        (*cmds)[last_idx].finish_subcommand = new_idx;
    }

    subcommand.rtype = rt;
    subcommand.tint = ctx.tile_tint;
    return subcommand;
}

void ImageDraw::clear_render_commands() {
    OZZY_PROFILER_FUNCTION();
    g_render_commands.clear();
    g_render_subcommands.clear();
}

void ImageDraw::apply_render_commands(painter& ctx, std::string_view p) {
    OZZY_PROFILER_SECTION(_, p);
    render_stats::recorded_scope recorded;
    auto& vec = g_render_commands;
    auto& keys = g_render_sort_keys;
    const size_t n = vec.size();
    {
        OZZY_PROFILER_SECTION(_, "sort");
        render_stats::phase_scope phase(render_stats::phase_sort);
        keys.resize(n);
        const size_t num_threads = static_cast<size_t>(threading::task_pool().get_thread_count());

        if (n < 256 || num_threads < 2) {
            for (size_t i = 0; i < n; ++i) {
                keys[i] = make_sort_key(vec[i], static_cast<uint32_t>(i));
            }
            std::sort(keys.begin(), keys.end());
        } else {
            auto futures = threading::task_pool().submit_blocks(size_t(0), n, [&vec, &keys](size_t start, size_t end) {
                OZZY_PROFILER_SECTION(_, "parallel_sort");
                for (size_t i = start; i < end; ++i) {
                    keys[i] = make_sort_key(vec[i], static_cast<uint32_t>(i));
                }
                std::sort(keys.begin() + start, keys.begin() + end);
            });
            futures.wait();

            const size_t num_blocks = std::min(n, num_threads);
            const size_t block_size = n / num_blocks;
            const size_t remainder = n % num_blocks;
            auto boundary = [&](size_t b) {
                return b * block_size + (b < remainder ? b : remainder);
            };

            auto& merged = g_render_sort_merged;
            merged.clear();
            merged.reserve(n);
            using It = std::vector<render_sort_key>::iterator;
            hvector<std::pair<It, It>, 64> segments;
            for (size_t b = 0; b < num_blocks; ++b) {
                size_t s = boundary(b), e = boundary(b + 1);
                if (s < e) {
                    segments.push_back({keys.begin() + s, keys.begin() + e});
                }
            }
            auto heap_comp = [&segments](size_t i, size_t j) { return *segments[j].first < *segments[i].first; };
            std::priority_queue<size_t, hvector<size_t, 256>, decltype(heap_comp)> pq(heap_comp);
            for (size_t i = 0; i < segments.size(); ++i) {
                pq.push(i);
            }
            while (!pq.empty()) {
                const size_t i = pq.top();
                pq.pop();
                // Copy a run from this segment while it stays ≤ other segments' heads (bulk copy + fewer heap ops)
                It cur = segments[i].first;
                It run_end = cur;
                const It seg_end = segments[i].second;
                for (;;) {
                    ++run_end;
                    if (run_end == seg_end)
                        break;
                    if (!pq.empty() && *segments[pq.top()].first < *run_end)
                        break;
                }
                merged.insert(merged.end(), cur, run_end);
                segments[i].first = run_end;
                if (run_end != seg_end)
                    pq.push(i);
            }
            // swap, not move: both buffers keep their capacity for the next phase.
            keys.swap(merged);
        }
    }

    {
        OZZY_PROFILER_SECTION(_, "draw");
        render_stats::phase_scope phase(render_stats::phase_execute);
        for (const render_sort_key& key : keys) {
            execute_render_command(ctx, vec[key.index()]);
        }
    }

    clear_render_commands();
}

void ImageDraw::finalize_render(painter &ctx) {
    render_stats::recorded_scope recorded;
    render_stats::phase_scope phase(render_stats::phase_execute);
    for (const auto &command : g_render_debug_commands) {
        execute_render_command(ctx, command);
    }

    g_render_debug_commands.clear();
}