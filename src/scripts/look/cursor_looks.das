module cursor_looks

[on_load]
function load_cursor_looks() {
    add_cursor(CursorLook.arrow, "nothing special under the mouse",
        row = 0, hotspot = int2(1, 1), frames = 6, frame_ms = 80, rest_ms = 2600)
    add_cursor(CursorLook.hand, "a button, a menu item",
        row = 1, hotspot = int2(9, 1), frames = 6, frame_ms = 90, rest_ms = 2200)
    add_cursor(CursorLook.text, "a text field", row = 2, hotspot = int2(2, 28), frames = 6, frame_ms = 160)
    add_cursor(CursorLook.wait, "the game is being loaded or saved",
        row = 3, hotspot = int2(15, 15), frames = 6, frame_ms = 120)
    add_cursor(CursorLook.overlay, "an overlay is on",
        row = 5, hotspot = int2(1, 1), frames = 6, frame_ms = 90, rest_ms = 2400)
    add_cursor(CursorLook.pan, "the map is dragged", row = 6, hotspot = int2(15, 14), frames = 4, frame_ms = 110)
    add_cursor(CursorLook.scroll_n, "the map scrolls up", row = 7, hotspot = int2(15, 1), frames = 4, frame_ms = 130)
    add_cursor(CursorLook.scroll_ne, "the map scrolls up and right",
        row = 8, hotspot = int2(29, 2), frames = 4, frame_ms = 130)
    add_cursor(CursorLook.scroll_e, "the map scrolls right",
        row = 9, hotspot = int2(30, 15), frames = 4, frame_ms = 130)
    add_cursor(CursorLook.scroll_se, "the map scrolls down and right",
        row = 10, hotspot = int2(29, 29), frames = 4, frame_ms = 130)
    add_cursor(CursorLook.scroll_s, "the map scrolls down",
        row = 11, hotspot = int2(15, 30), frames = 4, frame_ms = 130)
    add_cursor(CursorLook.scroll_sw, "the map scrolls down and left",
        row = 12, hotspot = int2(2, 29), frames = 4, frame_ms = 130)
    add_cursor(CursorLook.scroll_w, "the map scrolls left", row = 13, hotspot = int2(1, 15), frames = 4, frame_ms = 130)
    add_cursor(CursorLook.scroll_nw, "the map scrolls up and left",
        row = 14, hotspot = int2(2, 2), frames = 4, frame_ms = 130)
    add_cursor(CursorLook.clear, "clearing land", row = 15, hotspot = int2(7, 28), frames = 6, frame_ms = 130)
    add_cursor(CursorLook.build, "a building without a look of its own",
        row = 16, hotspot = int2(2, 28), frames = 6, frame_ms = 120, rest_ms = 500)
    add_cursor(CursorLook.house, "house lots", row = 17, hotspot = int2(1, 1), frames = 6, frame_ms = 200)
    add_cursor(CursorLook.road, "road, plaza, roadblock", row = 18, hotspot = int2(1, 1), frames = 6, frame_ms = 150)
    add_cursor(CursorLook.garden, "gardens and statues", row = 19, hotspot = int2(2, 29), frames = 4, frame_ms = 320)
    add_cursor(CursorLook.farm, "farms", row = 20, hotspot = int2(2, 29), frames = 4, frame_ms = 320)
    add_cursor(CursorLook.canal, "canals, water lifts, wells",
        row = 21, hotspot = int2(4, 28), frames = 6, frame_ms = 100)
    add_cursor(CursorLook.crossing, "bridges, ferries, docks, wharves",
        row = 22, hotspot = int2(1, 1), frames = 6, frame_ms = 160)
    add_cursor(CursorLook.wall, "walls, gates, towers, forts",
        row = 23, hotspot = int2(1, 1), frames = 6, frame_ms = 150)
    add_cursor(CursorLook.monument, "monuments",
        row = 24, hotspot = int2(15, 1), frames = 6, frame_ms = 100, rest_ms = 1800)
    add_cursor(CursorLook.blocked, "the place does not fit",
        row = 25, hotspot = int2(15, 13), frames = 6, frame_ms = 110, rest_ms = 1400)
    add_cursor(CursorLook.no_money, "the treasury is empty", row = 26, hotspot = int2(1, 1), frames = 4, frame_ms = 180)
    add_cursor(CursorLook.troops, "own company or ship",
        row = 27, hotspot = int2(1, 1), frames = 6, frame_ms = 90, rest_ms = 2000)
    add_cursor(CursorLook.march, "order: march here", row = 28, hotspot = int2(3, 29), frames = 6, frame_ms = 120)
    add_cursor(CursorLook.attack, "order: attack",
        row = 29, hotspot = int2(2, 2), frames = 6, frame_ms = 70, rest_ms = 1600)
    add_cursor(CursorLook.sail, "order: sail here", row = 30, hotspot = int2(1, 1), frames = 6, frame_ms = 150)
    add_cursor(CursorLook.moor, "order: to the wharf", row = 31, hotspot = int2(1, 1), frames = 6, frame_ms = 160)
    add_cursor(CursorLook.embark, "order: take the company on board",
        row = 32, hotspot = int2(1, 1), frames = 6, frame_ms = 140)
    add_cursor(CursorLook.land, "order: land the company", row = 33, hotspot = int2(1, 1), frames = 6, frame_ms = 140)
    add_cursor(CursorLook.trade, "empire map: a city to trade with",
        row = 34, hotspot = int2(1, 1), frames = 8, frame_ms = 170)
}

[on_load]
function load_cursor_tools() {
    add_cursor_tools(CursorLook.clear, [BuildingType.clear_land])
    add_cursor_tools(CursorLook.house, [BuildingType.house_crude_hut])
    add_cursor_tools(CursorLook.road, [BuildingType.road, BuildingType.plaza, BuildingType.roadblock])
    add_cursor_tools(CursorLook.garden, [
        BuildingType.gardens,
        BuildingType.small_statue,
        BuildingType.medium_statue,
        BuildingType.large_statue
    ])
    add_cursor_tools(CursorLook.farm, [
        BuildingType.grain_farm,
        BuildingType.barley_farm,
        BuildingType.flax_farm,
        BuildingType.lettuce_farm,
        BuildingType.pomegranates_farm,
        BuildingType.chickpeas_farm,
        BuildingType.henna_farm,
        BuildingType.figs_farm
    ])
    add_cursor_tools(CursorLook.canal, [
        BuildingType.irrigation_ditch,
        BuildingType.dike,
        BuildingType.water_lift,
        BuildingType.well,
        BuildingType.water_supply
    ])
    add_cursor_tools(CursorLook.crossing, [
        BuildingType.low_bridge,
        BuildingType.unused_ship_bridge_83,
        BuildingType.ferry,
        BuildingType.dock,
        BuildingType.dock_up,
        BuildingType.fishing_wharf,
        BuildingType.warship_wharf,
        BuildingType.transport_wharf,
        BuildingType.shipwright
    ])
    add_cursor_tools(CursorLook.wall, [
        BuildingType.mud_wall,
        BuildingType.mud_tower,
        BuildingType.mud_gatehouse,
        BuildingType.brick_wall,
        BuildingType.brick_tower,
        BuildingType.brick_gatehouse,
        BuildingType.wall,
        BuildingType.tower,
        BuildingType.gatehouse,
        BuildingType.tower_gatehouse,
        BuildingType.decorative_gatehouse,
        BuildingType.fort_infantry,
        BuildingType.fort_archers,
        BuildingType.fort_charioteers
    ])
    add_cursor_tools(CursorLook.monument, [
        BuildingType.small_mastaba,
        BuildingType.medium_mastaba,
        BuildingType.large_mastaba,
        BuildingType.small_royal_tomb,
        BuildingType.medium_royal_tomb,
        BuildingType.large_royal_tomb,
        BuildingType.grand_royal_tomb,
        BuildingType.small_stepped_pyramid,
        BuildingType.medium_stepped_pyramid,
        BuildingType.large_stepped_pyramid,
        BuildingType.stepped_pyramid_complex,
        BuildingType.grand_stepped_pyramid_complex,
        BuildingType.small_bent_pyramid,
        BuildingType.medium_bent_pyramid,
        BuildingType.small_mudbrick_pyramid,
        BuildingType.medium_mudbrick_pyramid,
        BuildingType.large_mudbrick_pyramid,
        BuildingType.mudbrick_pyramid_complex,
        BuildingType.grand_mudbrick_pyramid_complex,
        BuildingType.small_pyramid,
        BuildingType.medium_pyramid,
        BuildingType.large_pyramid,
        BuildingType.pyramid_complex,
        BuildingType.pyramid,
        BuildingType.sphinx,
        BuildingType.small_obelisk,
        BuildingType.large_obelisk,
        BuildingType.sun_temple,
        BuildingType.mausoleum,
        BuildingType.alexandria_library,
        BuildingType.caesareum,
        BuildingType.pharos_lighthouse,
        BuildingType.abu_simbel
    ])
}
