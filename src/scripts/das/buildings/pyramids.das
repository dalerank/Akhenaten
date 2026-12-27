module pyramids

require monument

struct PyramidArt {
    pack : Pack
    folder : string
    sheet : string
    polish : int
}

struct Stair {
    phase : int
    part : int2
    image : int
    offset : int2
}

function image_path(sheet : string; image : int) : string {
    return "{sheet}_{image:05d}"
}

function add_part_pairs(var list; rings : int) {
    for (ring in range(rings)) {
        let start = 4 * ring * ring
        let next = 4 * (ring + 1) * (ring + 1)
        let row = 2 * ring + 2
        for (column in range(ring + 1)) {
            list.add(first = start + 2 * column, second = start + 2 * column + 1)
        }
        for (side in range(ring)) {
            let near = start + row + 4 * side
            list.add(first = near, second = near + 2)
            list.add(first = near + 1, second = near + 3)
        }
        for (column in range(ring + 1)) {
            list.add(first = next - row + 2 * column, second = next - row + 2 * column + 1)
        }
    }
}

function set_footprint(var site; tiles : int) {
    site {
        init_tiles = (tiles, tiles)
        enter_offset = (2, tiles)
        part_count = uint16(tiles * tiles / 4)
    }
}

function add_stairs(var site; sheet : string; stairs : array<Stair>) {
    for (stair in stairs) {
        var row & = unsafe(site.stairs.add(phase = stair.phase, part = stair.part, offset = stair.offset))
        row.tex.fill(Anim(path = image_path(sheet, stair.image)))
    }
}

function small_plan(var site) {
    site.set_footprint(8)
    site.part_pairs.add_part_pairs(2)
    site {
        entry_points.add(part = 13, height = 1)
        entry_points.add(part = 14, height = 2)
        entry_points.add(part = 15, height = 2)
        entry_points.add(part = 11, height = 3)
        entry_points.add(part = 9, height = 4)
        entry_points.add(part = 7, height = 4)
        entry_points.add(part = 6, height = 5)
        entry_points.add(part = 5, height = 6)
        entry_points.add(part = 0, height = 7)
        entry_points.add(part = 2, height = 8)
        entry_points.add(part = 3, height = 9)
        entry_points.add(part = 1, height = 10)
        entry_points.add(part = 0, height = 11)
        entry_points.add(part = 2, height = 12)

        ramps.add(part = 13, ramp1_height = 1)
        ramps.add(part = 14, ramp1_height = 2, ramp1_linked_part = 15)
        ramps.add(part = 11, ramp1_height = 3)
        ramps.add(part = 9, ramp1_height = 4, ramp1_linked_part = 7)
        ramps.add(part = 6, ramp1_height = 5)
        ramps.add(part = 5, ramp1_height = 6)
    }
}

function medium_plan(var site) {
    site.set_footprint(12)
    site.part_pairs.add_part_pairs(3)
    site {
        entry_points.add(part = 31, height = 1)
        entry_points.add(part = 32, height = 2)
        entry_points.add(part = 33, height = 3)
        entry_points.add(part = 34, height = 4)
        entry_points.add(part = 35, height = 4)
        entry_points.add(part = 29, height = 5)
        entry_points.add(part = 27, height = 6)
        entry_points.add(part = 9, height = 7)
        entry_points.add(part = 7, height = 7)
        entry_points.add(part = 6, height = 8)
        entry_points.add(part = 5, height = 9)
        entry_points.add(part = 4, height = 9)
        entry_points.add(part = 8, height = 10)
        entry_points.add(part = 10, height = 11)
        entry_points.add(part = 12, height = 11)
        entry_points.add(part = 13, height = 12)
        entry_points.add(part = 3, height = 13)
        entry_points.add(part = 1, height = 14)
        entry_points.add(part = 0, height = 15)
        entry_points.add(part = 2, height = 16)
        entry_points.add(part = 3, height = 17)
        entry_points.add(part = 1, height = 18)

        ramps.add(part = 31, ramp1_height = 1)
        ramps.add(part = 32, ramp1_height = 2)
        ramps.add(part = 33, ramp1_height = 3)
        ramps.add(part = 34, ramp1_height = 4, ramp1_linked_part = 35)
        ramps.add(part = 29, ramp1_height = 5)
        ramps.add(part = 27, ramp1_height = 6)
        ramps.add(part = 9, ramp1_height = 7, ramp1_linked_part = 7)
        ramps.add(part = 6, ramp1_height = 8)
        ramps.add(part = 5, ramp1_height = 9)
        ramps.add(part = 8, ramp1_height = 10)
        ramps.add(part = 10, ramp1_height = 11, ramp1_linked_part = 12)
        ramps.add(part = 13, ramp1_height = 12)
    }
}

function large_plan(var site) {
    site.set_footprint(16)
    site.part_pairs.add_part_pairs(4)
    site {
        entry_points.add(part = 57, height = 1)
        entry_points.add(part = 58, height = 2)
        entry_points.add(part = 59, height = 3)
        entry_points.add(part = 60, height = 4)
        entry_points.add(part = 61, height = 5)
        entry_points.add(part = 62, height = 6)
        entry_points.add(part = 63, height = 6)
        entry_points.add(part = 55, height = 6)
        entry_points.add(part = 29, height = 7)
        entry_points.add(part = 27, height = 8)
        entry_points.add(part = 25, height = 9)
        entry_points.add(part = 23, height = 10)
        entry_points.add(part = 21, height = 10)
        entry_points.add(part = 20, height = 11)
        entry_points.add(part = 19, height = 12)
        entry_points.add(part = 5, height = 13)
        entry_points.add(part = 4, height = 13)
        entry_points.add(part = 8, height = 14)
        entry_points.add(part = 10, height = 15)
        entry_points.add(part = 12, height = 15)
        entry_points.add(part = 13, height = 16)
        entry_points.add(part = 14, height = 17)
        entry_points.add(part = 15, height = 17)
        entry_points.add(part = 11, height = 18)
        entry_points.add(part = 1, height = 19)
        entry_points.add(part = 0, height = 20)
        entry_points.add(part = 2, height = 21)
        entry_points.add(part = 3, height = 22)
        entry_points.add(part = 1, height = 23)
        entry_points.add(part = 0, height = 24)

        ramps.add(part = 57, ramp1_height = 1)
        ramps.add(part = 58, ramp1_height = 2)
        ramps.add(part = 59, ramp1_height = 3)
        ramps.add(part = 60, ramp1_height = 4)
        ramps.add(part = 61, ramp1_height = 5)
        ramps.add(part = 62, ramp1_height = 6)
        ramps.add(part = 29, ramp1_height = 7)
        ramps.add(part = 27, ramp1_height = 8)
        ramps.add(part = 25, ramp1_height = 9)
        ramps.add(part = 23, ramp1_height = 10, ramp1_linked_part = 21)
        ramps.add(part = 20, ramp1_height = 11)
        ramps.add(part = 19, ramp1_height = 12)
        ramps.add(part = 5, ramp1_height = 13, ramp1_linked_part = 4)
        ramps.add(part = 8, ramp1_height = 14)
        ramps.add(part = 10, ramp1_height = 15)
        ramps.add(part = 13, ramp1_height = 16)
        ramps.add(part = 14, ramp1_height = 17, ramp1_linked_part = 15)
        ramps.add(part = 11, ramp1_height = 18)
    }
}

function complex_plan(var site) {
    site.set_footprint(20)
    site.part_pairs.add_part_pairs(5)
    site {
        entry_points.add(part = 91, height = 1)
        entry_points.add(part = 92, height = 2)
        entry_points.add(part = 93, height = 3)
        entry_points.add(part = 94, height = 4)
        entry_points.add(part = 95, height = 5)
        entry_points.add(part = 96, height = 6)
        entry_points.add(part = 62, height = 7)
        entry_points.add(part = 63, height = 7)
        entry_points.add(part = 55, height = 8)
        entry_points.add(part = 53, height = 9)
        entry_points.add(part = 51, height = 10)
        entry_points.add(part = 49, height = 11)
        entry_points.add(part = 47, height = 12)
        entry_points.add(part = 45, height = 12)
        entry_points.add(part = 43, height = 12)
        entry_points.add(part = 42, height = 12)
        entry_points.add(part = 20, height = 13)
        entry_points.add(part = 19, height = 14)
        entry_points.add(part = 18, height = 15)
        entry_points.add(part = 17, height = 16)
        entry_points.add(part = 16, height = 16)
        entry_points.add(part = 22, height = 17)
        entry_points.add(part = 24, height = 18)
        entry_points.add(part = 10, height = 19)
        entry_points.add(part = 12, height = 19)
        entry_points.add(part = 13, height = 20)
        entry_points.add(part = 14, height = 21)
        entry_points.add(part = 15, height = 21)
        entry_points.add(part = 11, height = 22)
        entry_points.add(part = 9, height = 23)
        entry_points.add(part = 7, height = 23)
        entry_points.add(part = 6, height = 24)
        entry_points.add(part = 0, height = 25)
        entry_points.add(part = 2, height = 26)
        entry_points.add(part = 3, height = 27)
        entry_points.add(part = 1, height = 28)
        entry_points.add(part = 3, height = 29)
        entry_points.add(part = 1, height = 30)
    }
    site.add_complex_ramps()
}

function add_complex_ramps(var site) {
    site {
        ramps.add(part = 91, ramp1_height = 1)
        ramps.add(part = 92, ramp1_height = 2)
        ramps.add(part = 93, ramp1_height = 3)
        ramps.add(part = 94, ramp1_height = 4)
        ramps.add(part = 95, ramp1_height = 5)
        ramps.add(part = 96, ramp1_height = 6)
        ramps.add(part = 62, ramp1_height = 7, ramp1_linked_part = 63)
        ramps.add(part = 55, ramp1_height = 8)
        ramps.add(part = 53, ramp1_height = 9)
        ramps.add(part = 51, ramp1_height = 10)
        ramps.add(part = 49, ramp1_height = 11)
        ramps.add(part = 47, ramp1_height = 12)
        ramps.add(part = 20, ramp1_height = 13)
        ramps.add(part = 19, ramp1_height = 14)
        ramps.add(part = 18, ramp1_height = 15)
        ramps.add(part = 17, ramp1_height = 16, ramp1_linked_part = 16)
        ramps.add(part = 22, ramp1_height = 17)
        ramps.add(part = 24, ramp1_height = 18)
        ramps.add(part = 10, ramp1_height = 19, ramp1_linked_part = 12)
        ramps.add(part = 13, ramp1_height = 20)
        ramps.add(part = 14, ramp1_height = 21)
        ramps.add(part = 11, ramp1_height = 22)
        ramps.add(part = 9, ramp1_height = 23, ramp1_linked_part = 7)
        ramps.add(part = 6, ramp1_height = 24)
    }
}

function grand_complex_plan(var site) {
    site.set_footprint(20)
    site.part_pairs.add_part_pairs(6)
    site {
        entry_points.add(part = 133, height = 1)
        entry_points.add(part = 134, height = 2)
        entry_points.add(part = 135, height = 3)
        entry_points.add(part = 136, height = 4)
        entry_points.add(part = 137, height = 5)
        entry_points.add(part = 138, height = 6)
        entry_points.add(part = 96, height = 7)
        entry_points.add(part = 97, height = 8)
        entry_points.add(part = 98, height = 9)
        entry_points.add(part = 99, height = 9)
        entry_points.add(part = 89, height = 10)
        entry_points.add(part = 87, height = 11)
        entry_points.add(part = 85, height = 12)
        entry_points.add(part = 51, height = 13)
        entry_points.add(part = 49, height = 14)
        entry_points.add(part = 47, height = 15)
        entry_points.add(part = 45, height = 16)
        entry_points.add(part = 43, height = 16)
        entry_points.add(part = 42, height = 17)
        entry_points.add(part = 41, height = 18)
        entry_points.add(part = 19, height = 19)
        entry_points.add(part = 18, height = 20)
        entry_points.add(part = 17, height = 21)
        entry_points.add(part = 16, height = 21)
        entry_points.add(part = 22, height = 22)
        entry_points.add(part = 24, height = 23)
        entry_points.add(part = 26, height = 24)
        entry_points.add(part = 28, height = 24)
        entry_points.add(part = 30, height = 24)
        entry_points.add(part = 31, height = 24)
        entry_points.add(part = 13, height = 25)
        entry_points.add(part = 14, height = 26)
        entry_points.add(part = 15, height = 26)
        entry_points.add(part = 11, height = 27)
        entry_points.add(part = 9, height = 28)
        entry_points.add(part = 7, height = 28)
        entry_points.add(part = 6, height = 29)
        entry_points.add(part = 5, height = 30)
        entry_points.add(part = 0, height = 31)
        entry_points.add(part = 2, height = 32)
        entry_points.add(part = 3, height = 33)
        entry_points.add(part = 1, height = 34)
        entry_points.add(part = 3, height = 35)
        entry_points.add(part = 1, height = 36)
    }
    site.add_complex_ramps()
}

function small_stepped_stairs() : array<Stair> {
    return <- [
        Stair(phase = 7, part = int2(2, 6), image = 110, offset = int2(-15, 25)),
        Stair(phase = 8, part = int2(4, 6), image = 111, offset = int2(-15, 25)),
        Stair(phase = 9, part = int2(6, 6), image = 122, offset = int2(15, -40)),
        Stair(phase = 10, part = int2(6, 4), image = 114, offset = int2(25, -30)),
        Stair(phase = 11, part = int2(6, 2), image = 115, offset = int2(20, -30)),
        Stair(phase = 16, part = int2(2, 4), image = 118, offset = int2(-28, -155)),
        Stair(phase = 17, part = int2(4, 4), image = 112, offset = int2(-40, -158)),
        Stair(phase = 18, part = int2(4, 2), image = 113, offset = int2(10, -180))
    ]
}

function medium_stairs() : array<Stair> {
    return <- [
        Stair(phase = 7, part = int2(2, 10), image = 110, offset = int2(-15, 25)),
        Stair(phase = 8, part = int2(4, 10), image = 111, offset = int2(-15, 25)),
        Stair(phase = 9, part = int2(6, 10), image = 112, offset = int2(-15, 25)),
        Stair(phase = 10, part = int2(8, 10), image = 110, offset = int2(15, -35)),
        Stair(phase = 10, part = int2(10, 10), image = 122, offset = int2(15, -40)),
        Stair(phase = 11, part = int2(10, 8), image = 114, offset = int2(25, -30)),
        Stair(phase = 12, part = int2(10, 6), image = 115, offset = int2(20, -30)),
        Stair(phase = 13, part = int2(10, 4), image = 113, offset = int2(0, -90)),
        Stair(phase = 13, part = int2(10, 2), image = 124, offset = int2(0, -95)),
        Stair(phase = 16, part = int2(4, 8), image = 118, offset = int2(-28, -155)),
        Stair(phase = 17, part = int2(6, 8), image = 111, offset = int2(-48, -158)),
        Stair(phase = 18, part = int2(8, 8), image = 112, offset = int2(-48, -158)),
        Stair(phase = 19, part = int2(8, 6), image = 113, offset = int2(0, -180)),
        Stair(phase = 20, part = int2(8, 4), image = 124, offset = int2(0, -180)),
        Stair(phase = 21, part = int2(4, 6), image = 119, offset = int2(-20, -175)),
        Stair(phase = 21, part = int2(6, 6), image = 112, offset = int2(-40, -175)),
        Stair(phase = 22, part = int2(6, 4), image = 113, offset = int2(10, -200))
    ]
}

function medium_mudbrick_stairs() : array<Stair> {
    return <- [
        Stair(phase = 7, part = int2(2, 10), image = 112, offset = int2(-15, 25)),
        Stair(phase = 8, part = int2(4, 10), image = 113, offset = int2(-15, 25)),
        Stair(phase = 9, part = int2(6, 10), image = 112, offset = int2(-15, 25)),
        Stair(phase = 10, part = int2(8, 10), image = 112, offset = int2(15, -35)),
        Stair(phase = 10, part = int2(10, 10), image = 122, offset = int2(15, -40)),
        Stair(phase = 11, part = int2(10, 8), image = 114, offset = int2(25, -30)),
        Stair(phase = 12, part = int2(10, 6), image = 115, offset = int2(20, -30)),
        Stair(phase = 13, part = int2(10, 4), image = 113, offset = int2(0, -90)),
        Stair(phase = 13, part = int2(10, 2), image = 124, offset = int2(0, -95)),
        Stair(phase = 16, part = int2(4, 8), image = 118, offset = int2(-28, -155)),
        Stair(phase = 17, part = int2(6, 8), image = 113, offset = int2(-48, -158)),
        Stair(phase = 18, part = int2(8, 8), image = 112, offset = int2(-48, -158)),
        Stair(phase = 19, part = int2(8, 6), image = 113, offset = int2(0, -180)),
        Stair(phase = 20, part = int2(8, 4), image = 124, offset = int2(0, -180)),
        Stair(phase = 21, part = int2(4, 6), image = 119, offset = int2(-20, -175)),
        Stair(phase = 21, part = int2(6, 6), image = 112, offset = int2(-40, -175)),
        Stair(phase = 22, part = int2(6, 4), image = 113, offset = int2(10, -200))
    ]
}

function large_stairs() : array<Stair> {
    return <- [
        Stair(phase = 7, part = int2(2, 14), image = 112, offset = int2(-15, 25)),
        Stair(phase = 8, part = int2(4, 14), image = 113, offset = int2(-15, 25)),
        Stair(phase = 9, part = int2(6, 14), image = 112, offset = int2(-15, 25)),
        Stair(phase = 10, part = int2(10, 14), image = 112, offset = int2(15, -35)),
        Stair(phase = 10, part = int2(14, 14), image = 122, offset = int2(15, -40)),
        Stair(phase = 11, part = int2(14, 12), image = 114, offset = int2(25, -30)),
        Stair(phase = 12, part = int2(14, 10), image = 115, offset = int2(20, -30)),
        Stair(phase = 13, part = int2(14, 6), image = 113, offset = int2(0, -90)),
        Stair(phase = 13, part = int2(14, 2), image = 124, offset = int2(0, -95)),
        Stair(phase = 16, part = int2(6, 12), image = 118, offset = int2(-28, -155)),
        Stair(phase = 17, part = int2(8, 12), image = 113, offset = int2(-48, -158)),
        Stair(phase = 18, part = int2(12, 12), image = 112, offset = int2(-48, -158)),
        Stair(phase = 19, part = int2(12, 10), image = 113, offset = int2(0, -180)),
        Stair(phase = 20, part = int2(12, 6), image = 124, offset = int2(0, -180)),
        Stair(phase = 21, part = int2(6, 10), image = 119, offset = int2(-20, -175)),
        Stair(phase = 21, part = int2(8, 10), image = 112, offset = int2(-40, -175)),
        Stair(phase = 22, part = int2(8, 6), image = 113, offset = int2(10, -200))
    ]
}

function complex_stairs() : array<Stair> {
    return <- [
        Stair(phase = 7, part = int2(4, 18), image = 110, offset = int2(-20, 20)),
        Stair(phase = 8, part = int2(6, 18), image = 111, offset = int2(-25, 20)),
        Stair(phase = 9, part = int2(8, 18), image = 112, offset = int2(-20, 20)),
        Stair(phase = 10, part = int2(12, 18), image = 110, offset = int2(0, -40)),
        Stair(phase = 11, part = int2(14, 18), image = 111, offset = int2(-5, -40)),
        Stair(phase = 12, part = int2(16, 18), image = 112, offset = int2(-5, -45)),
        Stair(phase = 13, part = int2(18, 14), image = 113, offset = int2(10, -100)),
        Stair(phase = 14, part = int2(18, 12), image = 114, offset = int2(0, -100)),
        Stair(phase = 15, part = int2(18, 10), image = 115, offset = int2(-5, -100)),
        Stair(phase = 16, part = int2(18, 8), image = 113, offset = int2(0, -170)),
        Stair(phase = 17, part = int2(18, 6), image = 114, offset = int2(0, -170)),
        Stair(phase = 18, part = int2(18, 4), image = 125, offset = int2(-5, -170)),
        Stair(phase = 19, part = int2(12, 16), image = 110, offset = int2(15, -200)),
        Stair(phase = 20, part = int2(14, 16), image = 111, offset = int2(10, -200)),
        Stair(phase = 20, part = int2(16, 16), image = 123, offset = int2(15, -205)),
        Stair(phase = 21, part = int2(16, 14), image = 115, offset = int2(20, -200)),
        Stair(phase = 22, part = int2(14, 10), image = 113, offset = int2(20, -210)),
        Stair(phase = 23, part = int2(14, 8), image = 114, offset = int2(20, -210)),
        Stair(phase = 24, part = int2(14, 6), image = 115, offset = int2(15, -210)),
        Stair(phase = 24, part = int2(14, 4), image = 127, offset = int2(10, -220)),
        Stair(phase = 25, part = int2(8, 14), image = 110, offset = int2(0, -300)),
        Stair(phase = 26, part = int2(10, 14), image = 111, offset = int2(0, -300)),
        Stair(phase = 27, part = int2(12, 14), image = 112, offset = int2(0, -300)),
        Stair(phase = 28, part = int2(12, 10), image = 113, offset = int2(20, -300)),
        Stair(phase = 29, part = int2(12, 8), image = 114, offset = int2(15, -300)),
        Stair(phase = 30, part = int2(12, 6), image = 127, offset = int2(15, -300)),
        Stair(phase = 31, part = int2(10, 12), image = 110, offset = int2(0, -390)),
        Stair(phase = 32, part = int2(12, 12), image = 122, offset = int2(0, -400)),
        Stair(phase = 33, part = int2(10, 12), image = 114, offset = int2(0, -400))
    ]
}

function mudbrick_complex_stairs() : array<Stair> {
    return <- [
        Stair(phase = 7, part = int2(4, 18), image = 112, offset = int2(-20, 20)),
        Stair(phase = 8, part = int2(6, 18), image = 113, offset = int2(-25, 20)),
        Stair(phase = 9, part = int2(8, 18), image = 112, offset = int2(-20, 20)),
        Stair(phase = 10, part = int2(12, 18), image = 112, offset = int2(0, -40)),
        Stair(phase = 11, part = int2(14, 18), image = 113, offset = int2(-5, -40)),
        Stair(phase = 12, part = int2(16, 18), image = 112, offset = int2(-5, -45)),
        Stair(phase = 13, part = int2(18, 14), image = 113, offset = int2(10, -100)),
        Stair(phase = 14, part = int2(18, 12), image = 114, offset = int2(0, -100)),
        Stair(phase = 15, part = int2(18, 10), image = 115, offset = int2(-5, -100)),
        Stair(phase = 16, part = int2(18, 8), image = 113, offset = int2(0, -170)),
        Stair(phase = 18, part = int2(18, 6), image = 114, offset = int2(0, -170)),
        Stair(phase = 20, part = int2(18, 4), image = 124, offset = int2(0, -180))
    ]
}

function grand_mudbrick_complex_stairs() : array<Stair> {
    return <- [
        Stair(phase = 7, part = int2(4, 18), image = 112, offset = int2(-20, 20)),
        Stair(phase = 10, part = int2(12, 18), image = 112, offset = int2(0, -40)),
        Stair(phase = 12, part = int2(16, 18), image = 122, offset = int2(-5, -45)),
        Stair(phase = 14, part = int2(18, 12), image = 114, offset = int2(0, -100)),
        Stair(phase = 16, part = int2(18, 8), image = 113, offset = int2(0, -170)),
        Stair(phase = 20, part = int2(18, 4), image = 124, offset = int2(0, -180))
    ]
}

struct Pyramid : Monument {
    function pyramid_config(var p : building_static_params; art : PyramidArt; help_link : string) {
        self.monument_flags(p)
        p {
            building_size = 2

            meta { text_id = 178; help_link = help_link }
        }
        self.add_art(p, art)
    }

    function add_art(var p : building_static_params; art : PyramidArt) {
        let site = "{art.folder}/pyramid_phase_one"
        p {
            animations {
                Anim preview { pack = art.pack; id = 2; offset = 7 }
                Anim base { pack = art.pack; id = 2; offset = 7 }
                Anim clear_land { pack = art.pack; id = 2; offset = 12 }
                Anim base_bricks { path = image_path(art.sheet, 103) }
                Anim corner_bricks { path = image_path(art.sheet, 1) }
                Anim wall_bricks { path = image_path(art.sheet, 5) }
                Anim empty_land { path = image_path(art.sheet, 109) }
                Anim ramps { path = image_path(art.sheet, 110) }
                Anim enter { path = "pharaoh_general/plazatiles_00064" }
                if (art.polish != 0) {
                    Anim corner_polish { path = image_path(art.sheet, art.polish) }
                    Anim wall_polish { path = image_path(art.sheet, art.polish + 4) }
                }
                Anim base_grounded { path = image_path(site, 13) }
                Anim ground_phase_0 { path = image_path(site, 13) }
                Anim image_stick { path = image_path(site, 21) }
                Anim ditches_phase_1 { path = image_path(site, 22) }
                Anim ditches_phase_2 { path = image_path(site, 31) }
                Anim ditches_phase_3 { path = image_path(site, 40) }
                Anim ditches_phase_4 { path = image_path(site, 49) }
                Anim basement { path = image_path(site, 58) }
            }
        }
    }
}

function stepped_art() : PyramidArt {
    return PyramidArt(pack = Pack.stepped_pyramid, folder = "stepped_pyramid", sheet = "stepped_pyramid/stepped_pyramid")
}

function bent_art() : PyramidArt {
    return PyramidArt(pack = Pack.bent_pyramid, folder = "bent_pyramid", sheet = "bent_pyramid/Bent_pyramid", polish = 49)
}

function mudbrick_art() : PyramidArt {
    return PyramidArt(pack = Pack.mudbrick_pyramid, folder = "mudbrick_pyramid", sheet = "mudbrick_pyramid/mudbrick_pyramid", polish = 54)
}

function true_art() : PyramidArt {
    return PyramidArt(pack = Pack.pyramid, folder = "Pyramid", sheet = "Pyramid/Pyramid", polish = 49)
}

[building(types=(small_stepped_pyramid, small_stepped_pyramid_corner, small_stepped_pyramid_wall))]
struct SmallSteppedPyramid : Pyramid {
    function config(var p : building_static_params) {
        self.pyramid_config(p, stepped_art(), "message_building_stepped_pyramid")
        p {
            info_title_id = "#building_small_stepped_pyramid"

            small_stepped_pyramid {
                pyramide_type = PyramidStyle.stepped
                access_offset = (0, 10)
                corner_type = BuildingType.small_stepped_pyramid_corner
                wall_type = BuildingType.small_stepped_pyramid_wall
                cone_type = BuildingType.small_stepped_pyramid_cone
                filler_type = BuildingType.small_stepped_pyramid
                block_total = 120
            }
        }
        p.small_stepped_pyramid().small_plan()
        p.small_stepped_pyramid().add_stairs(stepped_art().sheet, small_stepped_stairs())
    }
}

[building(types=(medium_stepped_pyramid, medium_stepped_pyramid_corner, medium_stepped_pyramid_wall))]
struct MediumSteppedPyramid : Pyramid {
    function config(var p : building_static_params) {
        self.pyramid_config(p, stepped_art(), "message_building_stepped_pyramid")
        p {
            info_title_id = "#building_medium_stepped_pyramid"

            medium_stepped_pyramid {
                pyramide_type = PyramidStyle.stepped
                access_offset = (0, 14)
                corner_type = BuildingType.medium_stepped_pyramid_corner
                wall_type = BuildingType.medium_stepped_pyramid_wall
                cone_type = BuildingType.medium_stepped_pyramid_cone
                filler_type = BuildingType.medium_stepped_pyramid
                block_total = 336
            }
        }
        p.medium_stepped_pyramid().medium_plan()
        p.medium_stepped_pyramid().add_stairs(stepped_art().sheet, medium_stairs())
    }
}

[building(types=(large_stepped_pyramid, large_stepped_pyramid_corner, large_stepped_pyramid_wall))]
struct LargeSteppedPyramid : Pyramid {
    function config(var p : building_static_params) {
        self.pyramid_config(p, stepped_art(), "message_building_stepped_pyramid")
        p {
            info_title_id = "#building_large_stepped_pyramid"

            large_stepped_pyramid {
                pyramide_type = PyramidStyle.stepped
                access_offset = (0, 22)
                corner_type = BuildingType.large_stepped_pyramid_corner
                wall_type = BuildingType.large_stepped_pyramid_wall
                cone_type = BuildingType.large_stepped_pyramid_cone
                filler_type = BuildingType.large_stepped_pyramid
                block_total = 720
            }
        }
        p.large_stepped_pyramid().large_plan()
    }
}

[building(type=stepped_pyramid_complex)]
struct SteppedPyramidComplex : Pyramid {
    function config(var p : building_static_params) {
        self.pyramid_config(p, stepped_art(), "message_building_stepped_pyramid")
        p {
            info_title_id = "#building_stepped_pyramid_complex"

            stepped_pyramid_complex {
                pyramide_type = PyramidStyle.stepped
                access_offset = (0, 22)
                corner_type = BuildingType.large_stepped_pyramid_corner
                wall_type = BuildingType.large_stepped_pyramid_wall
                cone_type = BuildingType.large_stepped_pyramid_cone
                filler_type = BuildingType.large_stepped_pyramid
                block_total = 1320
            }
        }
        p.stepped_pyramid_complex().complex_plan()
        p.stepped_pyramid_complex().add_stairs(stepped_art().sheet, complex_stairs())
    }
}

[building(type=grand_stepped_pyramid_complex)]
struct GrandSteppedPyramidComplex : Pyramid {
    function config(var p : building_static_params) {
        self.pyramid_config(p, stepped_art(), "message_building_stepped_pyramid")
        p {
            info_title_id = "#building_grand_stepped_pyramid_complex"

            grand_stepped_pyramid_complex {
                pyramide_type = PyramidStyle.stepped
                access_offset = (0, 22)
                corner_type = BuildingType.large_stepped_pyramid_corner
                wall_type = BuildingType.large_stepped_pyramid_wall
                cone_type = BuildingType.large_stepped_pyramid_cone
                filler_type = BuildingType.grand_stepped_pyramid_complex
                block_total = 1320
            }
        }
        p.grand_stepped_pyramid_complex().grand_complex_plan()
        p.grand_stepped_pyramid_complex().add_stairs(stepped_art().sheet, complex_stairs())
    }
}

[building(types=(small_bent_pyramid, small_bent_pyramid_corner, small_bent_pyramid_wall))]
struct SmallBentPyramid : Pyramid {
    function config(var p : building_static_params) {
        self.pyramid_config(p, bent_art(), "message_bent_pyramid")
        p {
            info_title_id = "#building_small_bent_pyramid"

            animations {
                Anim half_bricks { path = image_path(bent_art().sheet, 112) }
            }

            small_bent_pyramid {
                pyramide_type = PyramidStyle.bent
                access_offset = (0, 10)
                corner_type = BuildingType.small_bent_pyramid_corner
                wall_type = BuildingType.small_bent_pyramid_wall
                cone_type = BuildingType.small_bent_pyramid_cone
                filler_type = BuildingType.small_bent_pyramid
                block_total = 192
                casing_total = 84
            }
        }
        p.small_bent_pyramid().small_plan()
    }
}

[building(types=(medium_bent_pyramid, medium_bent_pyramid_corner, medium_bent_pyramid_wall))]
struct MediumBentPyramid : Pyramid {
    function config(var p : building_static_params) {
        self.pyramid_config(p, bent_art(), "message_bent_pyramid")
        p {
            info_title_id = "#building_medium_bent_pyramid"

            animations {
                Anim half_bricks { path = image_path(bent_art().sheet, 112) }
            }

            medium_bent_pyramid {
                pyramide_type = PyramidStyle.bent
                access_offset = (0, 14)
                corner_type = BuildingType.medium_bent_pyramid_corner
                wall_type = BuildingType.medium_bent_pyramid_wall
                cone_type = BuildingType.medium_bent_pyramid_cone
                filler_type = BuildingType.medium_bent_pyramid
                block_total = 444
                casing_total = 168
            }
        }
        p.medium_bent_pyramid().medium_plan()
    }
}

[building(types=(small_mudbrick_pyramid, small_mudbrick_pyramid_corner, small_mudbrick_pyramid_wall))]
struct SmallMudbrickPyramid : Pyramid {
    function config(var p : building_static_params) {
        self.pyramid_config(p, mudbrick_art(), "message_brick_core_pyramid")
        p {
            info_title_id = "#building_small_mudbrick_pyramid"

            small_mudbrick_pyramid {
                pyramide_type = PyramidStyle.mudbrick
                access_offset = (0, 10)
                corner_type = BuildingType.small_mudbrick_pyramid_corner
                wall_type = BuildingType.small_mudbrick_pyramid_wall
                cone_type = BuildingType.small_mudbrick_pyramid_cone
                filler_type = BuildingType.small_mudbrick_pyramid
                block_total = 216
                casing_total = 96
            }
        }
        p.small_mudbrick_pyramid().small_plan()
    }
}

[building(types=(medium_mudbrick_pyramid, medium_mudbrick_pyramid_corner, medium_mudbrick_pyramid_wall))]
struct MediumMudbrickPyramid : Pyramid {
    function config(var p : building_static_params) {
        self.pyramid_config(p, mudbrick_art(), "message_brick_core_pyramid")
        p {
            info_title_id = "#building_medium_mudbrick_pyramid"

            medium_mudbrick_pyramid {
                pyramide_type = PyramidStyle.mudbrick
                access_offset = (0, 14)
                corner_type = BuildingType.medium_mudbrick_pyramid_corner
                wall_type = BuildingType.medium_mudbrick_pyramid_wall
                cone_type = BuildingType.medium_mudbrick_pyramid_cone
                filler_type = BuildingType.medium_mudbrick_pyramid
                block_total = 552
                casing_total = 216
            }
        }
        p.medium_mudbrick_pyramid().medium_plan()
        p.medium_mudbrick_pyramid().add_stairs(mudbrick_art().sheet, medium_mudbrick_stairs())
    }
}

[building(types=(large_mudbrick_pyramid, large_mudbrick_pyramid_corner, large_mudbrick_pyramid_wall))]
struct LargeMudbrickPyramid : Pyramid {
    function config(var p : building_static_params) {
        self.pyramid_config(p, mudbrick_art(), "message_brick_core_pyramid")
        p {
            info_title_id = "#building_large_mudbrick_pyramid"

            large_mudbrick_pyramid {
                pyramide_type = PyramidStyle.mudbrick
                access_offset = (0, 18)
                corner_type = BuildingType.large_mudbrick_pyramid_corner
                wall_type = BuildingType.large_mudbrick_pyramid_wall
                cone_type = BuildingType.large_mudbrick_pyramid_cone
                filler_type = BuildingType.large_mudbrick_pyramid
                block_total = 1104
                casing_total = 384
            }
        }
        p.large_mudbrick_pyramid().large_plan()
        p.large_mudbrick_pyramid().add_stairs(mudbrick_art().sheet, large_stairs())
    }
}

[building(type=mudbrick_pyramid_complex)]
struct MudbrickPyramidComplex : Pyramid {
    function config(var p : building_static_params) {
        self.pyramid_config(p, mudbrick_art(), "message_brick_core_pyramid")
        p {
            info_title_id = "#building_mudbrick_pyramid_complex"

            animations {
                Anim complex_walkway { pack = Pack.mudbrick_pyramid; id = 8 }
            }

            mudbrick_pyramid_complex {
                pyramide_type = PyramidStyle.mudbrick
                access_offset = (0, 22)
                corner_type = BuildingType.large_mudbrick_pyramid_corner
                wall_type = BuildingType.large_mudbrick_pyramid_wall
                cone_type = BuildingType.large_mudbrick_pyramid_cone
                filler_type = BuildingType.mudbrick_pyramid_complex
                block_total = 1920
                casing_total = 600
            }
        }
        p.mudbrick_pyramid_complex().complex_plan()
        p.mudbrick_pyramid_complex().add_stairs(mudbrick_art().sheet, mudbrick_complex_stairs())
    }
}

[building(type=grand_mudbrick_pyramid_complex)]
struct GrandMudbrickPyramidComplex : Pyramid {
    function config(var p : building_static_params) {
        self.pyramid_config(p, mudbrick_art(), "message_brick_core_pyramid")
        p {
            info_title_id = "#building_grand_mudbrick_pyramid_complex"

            animations {
                Anim complex_walkway { pack = Pack.mudbrick_pyramid; id = 8 }
            }

            grand_mudbrick_pyramid_complex {
                pyramide_type = PyramidStyle.mudbrick
                access_offset = (0, 22)
                corner_type = BuildingType.large_mudbrick_pyramid_corner
                wall_type = BuildingType.large_mudbrick_pyramid_wall
                cone_type = BuildingType.large_mudbrick_pyramid_cone
                filler_type = BuildingType.grand_mudbrick_pyramid_complex
                block_total = 1920
                casing_total = 600
            }
        }
        p.grand_mudbrick_pyramid_complex().grand_complex_plan()
        p.grand_mudbrick_pyramid_complex().add_stairs(mudbrick_art().sheet, grand_mudbrick_complex_stairs())
    }
}

[building(types=(small_pyramid, small_pyramid_corner, small_pyramid_wall))]
struct SmallPyramid : Pyramid {
    function config(var p : building_static_params) {
        self.pyramid_config(p, true_art(), "message_true_pyramid")
        p {
            info_title_id = "#building_small_pyramid"

            small_pyramid {
                pyramide_type = PyramidStyle.true_pyramid
                access_offset = (0, 10)
                corner_type = BuildingType.small_pyramid_corner
                wall_type = BuildingType.small_pyramid_wall
                cone_type = BuildingType.small_pyramid_cone
                filler_type = BuildingType.small_pyramid
                block_total = 216
                casing_total = 96
            }
        }
        p.small_pyramid().small_plan()
    }
}

[building(types=(medium_pyramid, medium_pyramid_corner, medium_pyramid_wall))]
struct MediumPyramid : Pyramid {
    function config(var p : building_static_params) {
        self.pyramid_config(p, true_art(), "message_true_pyramid")
        p {
            info_title_id = "#building_medium_pyramid"

            medium_pyramid {
                pyramide_type = PyramidStyle.true_pyramid
                access_offset = (0, 14)
                corner_type = BuildingType.medium_pyramid_corner
                wall_type = BuildingType.medium_pyramid_wall
                cone_type = BuildingType.medium_pyramid_cone
                filler_type = BuildingType.medium_pyramid
                block_total = 552
                casing_total = 216
            }
        }
        p.medium_pyramid().medium_plan()
        p.medium_pyramid().add_stairs(true_art().sheet, medium_stairs())
    }
}

[building(types=(large_pyramid, large_pyramid_corner, large_pyramid_wall))]
struct LargePyramid : Pyramid {
    function config(var p : building_static_params) {
        self.pyramid_config(p, true_art(), "message_true_pyramid")
        p {
            info_title_id = "#building_large_pyramid"

            large_pyramid {
                pyramide_type = PyramidStyle.true_pyramid
                access_offset = (0, 22)
                corner_type = BuildingType.large_pyramid_corner
                wall_type = BuildingType.large_pyramid_wall
                cone_type = BuildingType.large_pyramid_cone
                filler_type = BuildingType.large_pyramid
                block_total = 1104
                casing_total = 384
            }
        }
        p.large_pyramid().large_plan()
        p.large_pyramid().add_stairs(true_art().sheet, large_stairs())
    }
}

[building(type=pyramid_complex)]
struct PyramidComplex : Pyramid {
    function config(var p : building_static_params) {
        self.pyramid_config(p, true_art(), "message_true_pyramid")
        p {
            info_title_id = "#building_pyramid_complex"

            animations {
                Anim complex_walkway { pack = Pack.pyramid; id = 8 }
            }

            pyramid_complex {
                pyramide_type = PyramidStyle.true_pyramid
                access_offset = (0, 22)
                corner_type = BuildingType.large_pyramid_corner
                wall_type = BuildingType.large_pyramid_wall
                cone_type = BuildingType.large_pyramid_cone
                filler_type = BuildingType.pyramid_complex
                block_total = 1920
                casing_total = 600
            }
        }
        p.pyramid_complex().complex_plan()
        p.pyramid_complex().add_stairs(true_art().sheet, complex_stairs())
    }
}

[building(type=grand_pyramid_complex)]
struct GrandPyramidComplex : Pyramid {
    function config(var p : building_static_params) {
        self.pyramid_config(p, true_art(), "message_true_pyramid")
        p {
            info_title_id = "#building_grand_pyramid_complex"

            animations {
                Anim complex_walkway { pack = Pack.pyramid; id = 8 }
            }

            grand_pyramid_complex {
                pyramide_type = PyramidStyle.true_pyramid
                access_offset = (0, 22)
                corner_type = BuildingType.large_pyramid_corner
                wall_type = BuildingType.large_pyramid_wall
                cone_type = BuildingType.large_pyramid_cone
                filler_type = BuildingType.grand_pyramid_complex
                block_total = 1920
                casing_total = 600
            }
        }
        p.grand_pyramid_complex().grand_complex_plan()
        p.grand_pyramid_complex().add_stairs(true_art().sheet, complex_stairs())
    }
}

struct ComplexAnnex : Monument {
    function annex_config(var p : building_static_params; image : int) {
        self.monument_flags(p)
        p {
            building_size = 2

            animations {
                Anim base { pack = Pack.mudbrick_pyramid; id = image }
            }
        }
    }
}

[building(type=mortuary_temple)]
struct MortuaryTemple : ComplexAnnex {
    function config(var p : building_static_params) {
        self.annex_config(p, 9)
    }
}

[building(type=causeway)]
struct Causeway : ComplexAnnex {
    function config(var p : building_static_params) {
        self.annex_config(p, 10)
    }
}

[building(type=valley_temple)]
struct ValleyTemple : ComplexAnnex {
    function config(var p : building_static_params) {
        self.annex_config(p, 11)
    }
}
