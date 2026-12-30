module clouds

[config_table]
function clouds_config(var config : clouds_t_config_t) {
    with (config) {
        num_cloud_ellipses = 180
        cloud_alpha_increase = 16
        cloud_columns = 4
        cloud_rows = 4
        cloud_width = 64
        cloud_height = 64
        cloud_size_ratio = 0.05
        cloud_scale = 12
        cloud_min_creation_timeout = 200
        cloud_max_creation_timeout = 2400
        pause_min_frames = 2
    }
}
