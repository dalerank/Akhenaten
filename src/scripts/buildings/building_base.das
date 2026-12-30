module building_base

struct BuildingBase {
    b : Building?

    function config(var p : building_static_params) {
    }

    function on_create(value : int) {
        b.base_on_create(value)
    }

    function on_place(orientation, style : int) {
        b.base_on_place(orientation, style)
    }

    function on_post_load() {
        b.base_on_post_load()
    }

    function on_place_checks() {
        b.base_on_place_checks()
    }

    function on_before_collapse() {
        b.base_on_before_collapse()
    }

    function on_place_update_tiles(orientation, style : int) {
        b.base_on_place_update_tiles(orientation, style)
    }

    function on_undo() {
    }

    function on_tick(refresh_only : int) {
        b.base_on_tick(refresh_only)
    }

    function on_destroy() {
        b.base_on_destroy()
    }

    function on_before_flooded() {
        b.base_on_before_flooded()
    }

    function spawn_figure() {
        b.base_spawn_figure()
    }

    function update_day() {
        b.base_update_day()
    }

    function update_month() {
        b.base_update_month()
    }

    function update_year() {
        b.base_update_year()
    }

    function update_count() {
        b.base_update_count()
    }

    function update_map_orientation(orientation : int) {
    }

    function highlight_waypoints() {
        b.base_highlight_waypoints()
    }

    function update_animation() {
        b.base_update_animation()
    }

    function update_graphic() {
        b.base_update_graphic()
    }

    function update_preproduction() {
    }

    function input_consumed(resource : int) : int {
        return b.base_input_consumed(resource)
    }

    function update_production() {
        b.base_update_production()
    }

    function produce_uptick_per_day() {
        b.base_produce_uptick_per_day()
    }

    function planner_needs(var needs : building_planner_need_rule) {
    }

    function fire_risk(value : int) : int {
        return b.base_fire_risk(value)
    }

    function add_resource(resource : int; amount : int) {
        b.base_add_resource(resource, amount)
    }
}
