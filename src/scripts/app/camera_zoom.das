module camera_zoom

[config_table]
function camera_zoom(var config : zoom_config_t) {
    with (config) {
        zoom_default = 100.0
        zoom_min = 25.0
        zoom_max = 250.0
        zoom_epsilon = 0.05
        zoom_lerp_coeff = 0.55
        zoom_speed = 26.0
    }
}
