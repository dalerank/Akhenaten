#include "graphics/render_queue.h"

#include "core/main_thread.h"
#include "core/profiler.h"
#include "core/thread_pools.h"
#include "core/xvalue.h"
#include "graphics/image.h"
#include "graphics/painter.h"
#include "graphics/render_stats.h"

#include <algorithm>
#include <cassert>
#include <queue>

render_queue_t& render_queue() {
    return xvalue<render_queue_t>::ref();
}

render_command_t& render_queue_t::push(painter& ctx, render_command_t::e_render_type rt) {
    if (!ctx.command_buffer) {
        main_thread::check("render_queue_t::push");
    }
    render_command_vec* dst = ctx.command_buffer ? ctx.command_buffer : &commands_;
    auto& command = dst->emplace_back();
    command.rtype = rt;
    command.tint = ctx.tile_tint;
    return command;
}

render_command_t& render_queue_t::push_sub(painter& ctx, render_command_t::e_render_type rt) {
    OZZY_PROFILER_FUNCTION();
    render_command_vec* cmds = ctx.command_buffer ? ctx.command_buffer : &commands_;
    render_command_vec* subcmds = ctx.subcommand_buffer ? ctx.subcommand_buffer : &subcommands_;
    if (!ctx.command_buffer || !ctx.subcommand_buffer) {
        main_thread::check("render_queue_t::push_sub");
    }

    if (cmds->empty()) {
        return push(ctx, rt);
    }

    int last_idx = static_cast<int>(cmds->size()) - 1;
    while (last_idx >= 0 && (*cmds)[last_idx].layer == render_command_t::layer_ground) {
        --last_idx;
    }
    if (last_idx < 0) {
        return push(ctx, rt);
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

render_command_t& render_queue_t::push_debug(render_command_t::e_render_type rt) {
    auto& command = debug_commands_.emplace_back();
    command.rtype = rt;
    return command;
}

void render_queue_t::prepare_blocks(size_t num_blocks) {
    block_commands_.resize(num_blocks);
    block_subcommands_.resize(num_blocks);
    for (size_t i = 0; i < num_blocks; ++i) {
        block_commands_[i].clear();
        block_subcommands_[i].clear();
    }
}

void render_queue_t::merge_blocks() {
    render_stats::phase_scope phase(render_stats::phase_merge);
    for (size_t b = 0; b < block_commands_.size(); b++) {
        const auto& subcmds = block_subcommands_[b];
        const size_t sub_offset = subcommands_.size();
        subcommands_.insert(subcommands_.end(), subcmds.begin(), subcmds.end());

        for (const auto& cmd : block_commands_[b]) {
            render_command_t c = cmd;
            if (c.start_subcommand >= 0) {
                c.start_subcommand += static_cast<int>(sub_offset);
                c.finish_subcommand += static_cast<int>(sub_offset);
            }
            commands_.push_back(c);
        }
    }
}

void render_queue_t::clear() {
    OZZY_PROFILER_FUNCTION();
    commands_.clear();
    subcommands_.clear();
}

render_queue_t::sort_key render_queue_t::make_sort_key(const render_command_t& command, uint32_t index) {
    const vec2i p = command.use_sort_pixel ? command.sort_pixel : command.pixel;
    const uint32_t y_ascending = static_cast<uint32_t>(p.y) ^ 0x80000000u;
    const uint32_t x_descending = ~(static_cast<uint32_t>(p.x) ^ 0x80000000u);
    return {(uint64_t(command.layer) << 32) | y_ascending, (uint64_t(x_descending) << 32) | index};
}

void render_queue_t::sort() {
    OZZY_PROFILER_SECTION(_, "sort");
    render_stats::phase_scope phase(render_stats::phase_sort);
    auto& vec = commands_;
    auto& keys = sort_keys_;
    const size_t n = vec.size();
    keys.resize(n);
    const size_t num_threads = static_cast<size_t>(threading::task_pool().get_thread_count());

    if (n < 256 || num_threads < 2) {
        for (size_t i = 0; i < n; ++i) {
            keys[i] = make_sort_key(vec[i], static_cast<uint32_t>(i));
        }
        std::sort(keys.begin(), keys.end());
        return;
    }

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
    auto boundary = [&](size_t b) { return b * block_size + (b < remainder ? b : remainder); };

    auto& merged = sort_merged_;
    merged.clear();
    merged.reserve(n);
    using It = std::vector<sort_key>::iterator;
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

void render_queue_t::sort_and_execute(painter& ctx, std::string_view pass) {
    OZZY_PROFILER_SECTION(_, pass);
    render_stats::recorded_scope recorded;
    sort();

    {
        OZZY_PROFILER_SECTION(_, "draw");
        render_stats::phase_scope phase(render_stats::phase_execute);
        for (const sort_key& key : sort_keys_) {
            execute(ctx, commands_[key.index()]);
        }
    }

    clear();
}

void render_queue_t::finalize(painter& ctx) {
    render_stats::recorded_scope recorded;
    render_stats::phase_scope phase(render_stats::phase_execute);
    for (const auto& command : debug_commands_) {
        execute(ctx, command);
    }

    debug_commands_.clear();
}

void render_queue_t::execute(painter& ctx, const render_command_t& command) {
    OZZY_PROFILER_FUNCTION();
    const uint32_t mask = command.tint == COLOR_MASK_NONE ? command.mask : color_mul(command.mask, command.tint);

    if (command.location != nullptr) {
        OZZY_PROFILER_TAG("location", command.location);
    }

    switch (command.rtype) {
    case render_command_t::ert_drawtile: {
        ctx.isometric_from_drawtile(command.image_id, command.pixel, mask, command.flags);
    } break;

    case render_command_t::ert_drawtile_top: {
        ctx.isometric_from_drawtile_top(command.image_id, command.pixel, mask, command.flags);
    } break;

    case render_command_t::ert_drawtile_full: {
        const image_t* img = ctx.isometric_from_drawtile(command.image_id, command.pixel, mask, command.flags);
        int offset_y = image_iso_top_offset_y(img);
        const vec2i pixel = command.pixel - vec2i{0, offset_y};
        ctx.isometric_from_drawtile_top(command.image_id, pixel, mask, command.flags);
    } break;

    case render_command_t::ert_generic: {
        ctx.img_generic(command.image_id, command.pixel, mask, command.scale, command.flags);
    } break;

    case render_command_t::ert_ornament: {
        ctx.img_ornament(command.image_id, command.base_id, command.pixel.x, command.pixel.y, mask, command.scale);
    } break;

    case render_command_t::ert_sprite: {
        ctx.img_sprite(command.image_id, command.pixel, mask, command.scale, command.flags);
    } break;

    case render_command_t::ert_from_below: {
        ctx.img_from_below(command.image_id, command.pixel.x, command.pixel.y, mask, command.scale);
    } break;

    case render_command_t::ert_draw_rect:
        ctx.draw_rect(command.pixel, command.size, mask);
        break;
    }

    int sid = command.start_subcommand;
    if (sid != -1) {
        for (sid = command.start_subcommand; sid <= command.finish_subcommand; ++sid) {
            const render_command_t* subcommand = &subcommands_[sid];
            execute(ctx, *subcommand);
        }
    }
}
