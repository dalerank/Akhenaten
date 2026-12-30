module m_900_akh_test_mod

require mission_base

[mission(id = 900)]
struct AkhTestMod : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "mod title"
    }
}
