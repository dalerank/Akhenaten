module ui_images

[config_table]
function resource_icons(var icons : image_desc) {
    icons.set(Pack.expansion, 3, 0)
}

[config_table]
function arrow_button_images(var images : arrow_button_images_t) {
    with (images) {
        arrow_button_tiny_down.set(Pack.general, 212, 0)
        arrow_button_tiny_up.set(Pack.general, 212, 3)
        arrow_button_down.set(Pack.unloaded, 0, 18)
        arrow_button_up.set(Pack.unloaded, 0, 16)
    }
}
