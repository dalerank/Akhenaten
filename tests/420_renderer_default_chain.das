require tests/integral_test
require daslib/strings_boost

let ALL = "direct3d,direct3d11,opengl,opengles2,software"
let LAST_RESORT = "software"

function renderers(of_player, of_build : string) : array<string> {
    return <- split(test_render_backend_order(of_player, of_build), ",")
}

[export]
function run_test() {
    let platform <- renderers("", ALL)
    check_equal(platform[length(platform) - 1], LAST_RESORT, "the last renderer")
    if (platform_is_windows()) {
        check_equal(platform[0], "opengl", "the first renderer on Windows")
    }

    let player <- renderers("opengles2", ALL)
    check_equal(player[0], "opengles2", "the first renderer of the player")
    check(has_value(player, LAST_RESORT), "the player has a last resort")
    for (name, i in player, count()) {
        check_equal(find_index(player, name), i, "the place of {name}, that is tried once")
    }

    let missing <- renderers("metal", "opengl,software")
    check(!has_value(missing, "metal"), "metal is not in the build")
    check(!has_value(missing, "direct3d11"), "direct3d11 is not in the build")
    check(has_value(missing, LAST_RESORT), "a last resort without the renderer of the player")
}
