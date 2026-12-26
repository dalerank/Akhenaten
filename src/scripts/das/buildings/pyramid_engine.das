module pyramid_engine

struct Config {
    grid_width : int = 228
    sizes : int = 5
    rings : int = 6
    parts_per_size : int = 144
}

let settings = Config()

enum PartKind {
    corner_top
    corner_left
    corner_bottom
    corner_right
    edge_top_left
    edge_bottom_left
    edge_bottom_right
    edge_top_right
    inner
}

struct Part {
    offset : int2
    kind : PartKind
}

function grid_delta(offset : int2) : int {
    return offset.x + offset.y * settings.grid_width
}

function ring_start(ring : int) : int {
    return 4 * ring * ring
}

function add_row(var parts : array<Part>; near, far, y : int; left, middle, right : PartKind) {
    parts.push(Part(offset = int2(near, y), kind = left))
    for (i in range(1, (far - near) / 2)) {
        parts.push(Part(offset = int2(near + 2 * i, y), kind = middle))
    }
    parts.push(Part(offset = int2(far, y), kind = right))
}

function ring_parts(ring : int) : array<Part> {
    var parts : array<Part>
    let near = -2 * ring
    let far = 2 * ring + 2
    parts.add_row(near, far, near, PartKind.corner_top, PartKind.edge_top_right, PartKind.corner_right)
    for (i in range(1, 2 * ring + 1)) {
        parts.push(Part(offset = int2(near, near + 2 * i), kind = PartKind.edge_top_left))
        parts.push(Part(offset = int2(far, near + 2 * i), kind = PartKind.edge_bottom_right))
    }
    parts.add_row(near, far, far, PartKind.corner_left, PartKind.edge_bottom_left, PartKind.corner_bottom)
    return <- parts
}

function set_layout(var config : pyramid_engine_config_t) {
    var offsets : array<int>
    for (ring in range(settings.rings)) {
        for (part in ring_parts(ring)) {
            offsets.push(grid_delta(part.offset))
        }
    }
    config.part_grid_offsets.set(offsets)

    var kinds : array<int>
    var layers : array<int>
    for (size in range(settings.sizes)) {
        for (ring in range(size + 2)) {
            for (part in ring_parts(ring)) {
                kinds.push(int(part.kind))
                layers.push(size + 1 - ring)
            }
        }
        while (length(kinds) < (size + 1) * settings.parts_per_size) {
            kinds.push(int(PartKind.inner))
            layers.push(0)
        }
    }
    config.part_kinds.set(kinds)
    config.part_layers.set(layers)
}

function set_rings(var config : pyramid_engine_config_t) {
    for (ring in range(settings.rings)) {
        let first = ring_start(ring)
        let next = ring_start(ring + 1)
        let row = 2 * ring + 2
        config.part_rings.add(down_first = first, down_last = first + row - 1, up_first = next - row, up_last = next - 1)
    }
}

function set_neighbours(var config : pyramid_engine_config_t) {
    let by_view = fixed_array(
        int2(2, 2), int2(2, 0), int2(0, 2),
        int2(-2, 2), int2(0, 2), int2(-2, 0),
        int2(-2, -2), int2(-2, 0), int2(0, -2),
        int2(2, -2), int2(0, -2), int2(2, 0)
    )
    var deltas : array<int>
    for (offset in by_view) {
        deltas.push(grid_delta(offset))
    }
    config.neighbour_offsets.set(deltas)
}

function set_ramp_steps(var offsets : pyramid_ramp_offsets_t) {
    with (offsets) {
        corner_top.set([int2(0, -42), int2(0, -47), int2(0, -52), int2(0, -57), int2(0, -62), int2(0, -67)])
        corner_left.set([int2(-49, -18), int2(-29, -32), int2(-9, -47), int2(13, -63), int2(33, -77), int2(52, -92)])
        corner_bottom.set([int2(0, 10), int2(0, -18), int2(0, -43), int2(0, -68), int2(0, -94), int2(0, -118)])
        corner_right.set([int2(51, -18), int2(30, -32), int2(10, -47), int2(-12, -62), int2(-32, -77), int2(-52, -92)])
        edge_top_left.set([int2(-22, -31), int2(-12, -41), int2(0, -51), int2(11, -61), int2(18, -70), int2(29, -80)])
        edge_bottom_left.set([int2(-28, -5), int2(-17, -25), int2(-6, -44), int2(7, -64), int2(15, -85), int2(25, -104)])
        edge_bottom_right.set([int2(28, -6), int2(18, -26), int2(9, -47), int2(-4, -66), int2(-15, -86), int2(-27, -105)])
        edge_top_right.set([int2(26, -30), int2(15, -39), int2(4, -48), int2(-7, -58), int2(-18, -69), int2(-27, -79)])
        inner.set([int2(0, -17), int2(0, -32), int2(0, -47), int2(0, -62), int2(0, -77), int2(0, -92)])
    }
}

[config_table]
function pyramid_engine_config(var config : pyramid_engine_config_t) {
    set_layout(config)
    set_rings(config)
    set_neighbours(config)
    set_ramp_steps(config.ramp_offsets)
    set_ramp_steps(config.stepped_ramp_offsets)
    with (config) {
        blocks_per_layer = 6
        block_ticks_a = 41
        block_ticks_b = 69
        casing_ticks = 40
        ramp_base.set([
            int2(0, 0), int2(0, 0), int2(0, 0), int2(0, 0),
            int2(0, 0), int2(-17, 29), int2(-4, 22), int2(0, 0)
        ])
        stepped_ramp_offsets.edge_bottom_left.set([int2(-28, -5), int2(-13, -35), int2(-9, -53), int2(4, -66), int2(19, -96), int2(23, -114)])
        stepped_ramp_offsets.edge_bottom_right.set([int2(28, -6), int2(12, -37), int2(10, -53), int2(-4, -66), int2(-20, -97), int2(-22, -113)])
        stepped_ramp_shift.set([
            int2(-16, 36), int2(-20, 18), int2(-16, 0), int2(3, 20), int2(-1, 2), int2(-5, -15),
            int2(-8, 10), int2(2, 6), int2(-8, 10), int2(-8, -10), int2(-47, 3), int2(-43, -15),
            int2(-15, 20), int2(-11, 2), int2(-24, 11), int2(-26, 7), int2(6, 11), int2(0, -10)
        ])
        bent_half_layer.set([
            0, 1, 0, 0, 0, 0,
            0, 1, 1, 0, 0, 0,
            0, 0, 1, 1
        ])
        bent_pixel_heights.set([
            0, 90, 0, 0, 0, 0,
            0, 90, 135, 180, 0, 0,
            0, 90, 180, 225
        ])
    }
}
