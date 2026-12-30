module minimap

require game/anim

function picture(var image : animation_t; id : int; offset : int = 0) {
    image.fill(Anim(pack = Pack.general, id = id, offset = offset))
}

[config_table]
function minimap_config(var config : minimap_config_t) {
    with (config) {
        draw_size = int2(73, 111)
        terrain_water.picture(142)
        terrain_shrub.picture(143)
        terrain_tree.picture(143)
        terrain_marshland.picture(144)
        terrain_rock.picture(145)
        terrain_elevation.picture(145)
        terrain_meadow.picture(146)
        terrain_flooplain.picture(146)
        terrain_road.picture(147)
        terrain_bridge.picture(149, 170)
        terrain_wall.picture(150)
        terrain_canal.picture(151)
        terrain_dune.picture(211)
        terrain_teal.picture(149, 200)
        terrain_bright_teal.picture(149, 170)
        terrain_bright_blue.picture(149, 170)
        terrain_purple.picture(149, 175)
        terrain_light_yellow.picture(149, 180)
        terrain_lilac.picture(149, 195)
        terrain_orange.picture(149, 205)
    }
}
