module venue

require entertainment public
require building_config public
require ../figures/walker_actions.das

struct VenueLayout {
    orientation : int
    garden : int2
    other_garden : int2
    booth : int2
    stand : int2
    stand_end : int2
    stage : int2
}

let stand_images = fixed_array(
    fixed_array(1, 2, 0, 3),
    fixed_array(2, 0, 3, 1),
    fixed_array(1, 2, 0, 3),
    fixed_array(3, 1, 2, 0)
)

let stand_end_images = fixed_array(
    fixed_array(0, 3, 1, 2),
    fixed_array(3, 1, 2, 0),
    fixed_array(0, 3, 1, 2),
    fixed_array(2, 0, 3, 1)
)

function plaza_offset(index, size : int) : int2 {
    let along = index % size
    let across = index / size
    let last = size - 1
    let turn = view_orientation() / 2
    if (turn == 1) {
        return int2(last - across, along)
    }
    if (turn == 2) {
        return int2(last - along, last - across)
    }
    if (turn == 3) {
        return int2(across, last - along)
    }
    return int2(along, across)
}

function place_plaza(b : Building) {
    let square = b.params().first_image("square")
    for (i in range(b.size * b.size)) {
        let tile = b.tile + plaza_offset(i, b.size)
        tile.set_image(square + i)
        tile.add_terrain(TERRAIN_BUILDING)
        tile.set_building(b)
        tile.clear_constructing()
    }
}

function turn_plaza(b : Building; corner : Tile; whole : bool) {
    let square = b.params().first_image("square")
    for (i in range(b.size * b.size)) {
        let tile = corner + plaza_offset(i, b.size)
        if (whole || tile.has_terrain(TERRAIN_ROAD)) {
            tile.set_image(square + i)
        }
    }
}

function layout_for(layouts; orientation : int) : VenueLayout {
    for (layout in layouts) {
        if (layout.orientation == orientation) {
            return layout
        }
    }
    return layouts[0]
}

function claim_plaza(b : Building; corner : Tile) {
    for (i in range(b.size * b.size)) {
        let tile = corner + int2(i % b.size, i / b.size)
        if (tile.building_id() == 0) {
            tile.set_building(b)
        }
    }
}

function show_goes_on(var days_left : uint8&) : int {
    if (int(days_left) == 0) {
        return 0
    }
    days_left = uint8(int(days_left) - 1)
    return 1
}

function allow_road(var p : PlannerPreview) {
    p.allow = p.allow || (p.tile.terrain() & TERRAIN_ROAD) != 0
}

struct Venue : Entertainment {
    function corner() : Tile {
        return tile_at_offset(int(b.entertainment().booth_corner_grid_offset))
    }

    function remember_corner() {
        var venue = b.entertainment()
        venue.booth_corner_grid_offset = uint(b.tile.grid_offset)
    }

    function on_place(orientation, style : int) {
        b.orientation = orientation
        self.remember_corner()
        b.base_on_place(orientation, style)
    }

    function on_post_load() {
        if (int(b.entertainment().booth_corner_grid_offset) == 0) {
            self.remember_corner()
        }
        b.base_on_post_load()
    }

    function on_undo() {
        claim_plaza(*b, self.corner())
    }

    function update_map_orientation(orientation : int) {
        turn_plaza(*b, self.corner(), false)
    }

    function place_booth(offset : int2) {
        (b.tile + offset).set_image(b.params().first_image("booth"))
    }

    function place_garden(offset : int2) {
        (b.tile + offset).add_terrain(TERRAIN_GARDEN)
        update_garden_images()
    }

    function latch_stand(layout : VenueLayout) {
        var venue = b.entertainment()
        venue.latched_venue_main_grid_offset = uint((b.tile + layout.stand).grid_offset)
        venue.latched_venue_add_grid_offset = uint((b.tile + layout.stand_end).grid_offset)
    }

    function has_stand() : bool {
        let venue = b.entertainment()
        return int(venue.latched_venue_main_grid_offset) != 0 && int(venue.latched_venue_add_grid_offset) != 0
    }

    function draw_stand(turn : int) {
        if (!self.has_stand()) {
            return
        }
        let venue = b.entertainment()
        let image = b.params().first_image("stand_sn_s")
        let view = view_orientation() / 2
        tile_at_offset(int(venue.latched_venue_main_grid_offset)).set_image(image + stand_images[turn % 4][view])
        tile_at_offset(int(venue.latched_venue_add_grid_offset)).set_image(image + stand_end_images[turn % 4][view])
    }

    function send_performer(performer : FigureType; days_left : int; slot : BuildingSlot) : bool {
        if (!b.common_spawn_figure_trigger(int(b.params().min_houses_coverage), slot) || days_left == 0) {
            return false
        }
        b.create_roaming_figure(performer, int(EntertainerAction.roaming), slot)
        return true
    }
}
