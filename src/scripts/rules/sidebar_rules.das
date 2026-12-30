module sidebar_rules

[config_table]
function sidebar_layouts(var t : sidebar_layouts_t) {
    t.menu_image.set(Pack.general, 117, 1)

    t.expanded.extra_block.set(Pack.general, 121, 2)
    t.expanded.relief_block.set(Pack.general, 121, 4)
    t.expanded.extra_block_x = -24
    t.expanded.width = 186
    t.expanded.slide.deceleration_offset_x = 125
    t.expanded.slide.acceleration_millis = 65
    t.expanded.slide.speed_x = 7

    t.collapsed.extra_block.set(Pack.general, 121, 2)
    t.collapsed.relief_block.set(Pack.general, 121, 5)
    t.collapsed.extra_block_x = -24
    t.collapsed.width = 66
    t.collapsed.slide.deceleration_offset_x = 5
    t.collapsed.slide.acceleration_millis = 65
    t.collapsed.slide.speed_x = 7
}
