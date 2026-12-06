#pragma once

#include "core/hvector.h"
#include "core/vec2i.h"
#include "graphics/color.h"

#include <cstdint>
#include <string_view>
#include <type_traits>
#include <vector>

struct painter;

struct render_command_t {
    enum e_render_type : uint8_t {
        ert_none = 0,
        ert_drawtile = 1,
        ert_drawtile_top = 2,
        ert_drawtile_full = 3,
        ert_generic = 4,
        ert_sprite = 5,
        ert_ornament = 6,
        ert_from_below = 7,
        ert_draw_rect = 8,
    };
    enum e_layer : uint8_t {
        layer_ground = 0,
        layer_scene = 1,
    };
    e_render_type rtype = ert_none;
    bool use_sort_pixel = false;
    e_layer layer = layer_scene;
    int32_t image_id = 0;
    int32_t base_id = 0;
    vec2i size = {};
    uint32_t mask = COLOR_MASK_NONE;
    uint32_t tint = COLOR_MASK_NONE;
    float scale = 1.f;
    uint32_t flags = 0;
    vec2i pixel = {};
    vec2i sort_pixel = {};
#ifdef TRACY_ENABLE
    const char* location = nullptr;
#endif

    int start_subcommand = -1;
    int finish_subcommand = -1;

    void set_location(const char* loc) {
#ifdef TRACY_ENABLE
        location = loc;
#else
        (void)loc;
#endif
    }
};
static_assert(std::is_trivially_copyable_v<render_command_t>, "render_command_t must be trivially copyable");

using render_command_vec = std::vector<render_command_t>;
using render_command_block = hvector<render_command_vec, 32>;

namespace render_cmd {
    struct Pixel {
        vec2i value;
    };
    struct SortPixel {
        vec2i value;
    };
    struct Size {
        vec2i value;
    };
    struct ImageId {
        int32_t value;
    };
    struct BaseId {
        int32_t value;
    };
    struct Mask {
        uint32_t value;
    };
    struct Scale {
        float value;
    };
    struct Flags {
        uint32_t value;
    };
    struct Location {
        const char* value;
    };
    struct UseSortPixel {
        bool value;
    };
    struct StartSubcommand {
        int value;
    };
    struct FinishSubcommand {
        int value;
    };

    inline void apply(render_command_t& cmd, const Pixel& p) {
        cmd.pixel = p.value;
    }
    inline void apply(render_command_t& cmd, const SortPixel& p) {
        cmd.sort_pixel = p.value;
    }
    inline void apply(render_command_t& cmd, const Size& s) {
        cmd.size = s.value;
    }
    inline void apply(render_command_t& cmd, const ImageId& id) {
        cmd.image_id = id.value;
    }
    inline void apply(render_command_t& cmd, const BaseId& id) {
        cmd.base_id = id.value;
    }
    inline void apply(render_command_t& cmd, const Mask& m) {
        cmd.mask = m.value;
    }
    inline void apply(render_command_t& cmd, const Scale& s) {
        cmd.scale = s.value;
    }
    inline void apply(render_command_t& cmd, const Flags& f) {
        cmd.flags = f.value;
    }
    inline void apply(render_command_t& cmd, const Location& loc) {
        cmd.set_location(loc.value);
    }
    inline void apply(render_command_t& cmd, const UseSortPixel& u) {
        cmd.use_sort_pixel = u.value;
    }
    inline void apply(render_command_t& cmd, const StartSubcommand& s) {
        cmd.start_subcommand = s.value;
    }
    inline void apply(render_command_t& cmd, const FinishSubcommand& f) {
        cmd.finish_subcommand = f.value;
    }
} // namespace render_cmd

class render_queue_t {
public:
    render_command_t& push(painter& ctx, render_command_t::e_render_type rt);
    render_command_t& push_sub(painter& ctx, render_command_t::e_render_type rt);
    render_command_t& push_debug(render_command_t::e_render_type rt);

    template <typename... Args>
    render_command_t& push(painter& ctx, render_command_t::e_render_type rt, const Args&... args) {
        render_command_t& cmd = push(ctx, rt);
        (render_cmd::apply(cmd, args), ...);
        return cmd;
    }

    template <typename... Args>
    render_command_t& push_sub(painter& ctx, render_command_t::e_render_type rt, const Args&... args) {
        render_command_t& cmd = push_sub(ctx, rt);
        (render_cmd::apply(cmd, args), ...);
        return cmd;
    }

    template <typename... Args>
    render_command_t& push_debug(render_command_t::e_render_type rt, const Args&... args) {
        render_command_t& cmd = push_debug(rt);
        (render_cmd::apply(cmd, args), ...);
        return cmd;
    }

    void prepare_blocks(size_t num_blocks);
    render_command_vec& block_commands(size_t blk) { return block_commands_[blk]; }
    render_command_vec& block_subcommands(size_t blk) { return block_subcommands_[blk]; }
    void merge_blocks();

    void sort_and_execute(painter& ctx, std::string_view pass);
    void finalize(painter& ctx);
    void clear();

private:
    struct sort_key {
        uint64_t hi;
        uint64_t lo;

        uint32_t index() const { return static_cast<uint32_t>(lo); }
        bool operator<(const sort_key& rhs) const { return hi != rhs.hi ? hi < rhs.hi : lo < rhs.lo; }
    };

    static sort_key make_sort_key(const render_command_t& command, uint32_t index);
    void sort();
    void execute(painter& ctx, const render_command_t& command);

    render_command_vec commands_;
    render_command_vec subcommands_;
    render_command_vec debug_commands_;
    render_command_block block_commands_;
    render_command_block block_subcommands_;
    std::vector<sort_key> sort_keys_;
    std::vector<sort_key> sort_merged_;
};

render_queue_t& render_queue();
