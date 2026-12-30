module figure_enemy_windows

require figure_info_window

function add_enemies(var ui : WindowParams; enemies : FigureType[]) {
    for (enemy in enemies) {
        ui.add_related(enemy)
    }
}

struct FigureEnemyInfoWindow : FigureInfoWindow {
    function portrait_image(f : Figure) : int {
        return f.portrait
    }

    function draw_background() {
        self.show_figure()
    }
}

[window(kind=figure_enemy_info_window)]
struct FigureEnemyBarbarianInfoWindow : FigureEnemyInfoWindow {
    function config(var ui : WindowParams) {
        self.add_figure_window(ui)
        ui.add_enemies(fixed_array(
            FigureType.enemy_barbarian_archer, FigureType.enemy_barbarian_sword,
            FigureType.enemy_barbarian_transport_ship
        ))
    }
}

[window(kind=figure_enemy_info_window)]
struct FigureEnemyAssyrianInfoWindow : FigureEnemyInfoWindow {
    function config(var ui : WindowParams) {
        self.add_figure_window(ui)
        ui.add_enemies(fixed_array(
            FigureType.enemy_assyrian_archer, FigureType.enemy_assyrian_sword,
            FigureType.enemy_assyrian_transport_ship, FigureType.enemy_assyrian_war_ship,
            FigureType.enemy_assyrian_chariot
        ))
    }
}

[window(kind=figure_enemy_info_window)]
struct FigureEnemyCanaaniteInfoWindow : FigureEnemyInfoWindow {
    function config(var ui : WindowParams) {
        self.add_figure_window(ui)
        ui.add_enemies(fixed_array(
            FigureType.enemy_canaanite_archer, FigureType.enemy_canaanite_sword,
            FigureType.enemy_canaanite_transport_ship, FigureType.enemy_canaanite_war_ship,
            FigureType.enemy_canaanite_chariot
        ))
    }
}

[window(kind=figure_enemy_info_window)]
struct FigureEnemyEgyptianInfoWindow : FigureEnemyInfoWindow {
    function config(var ui : WindowParams) {
        self.add_figure_window(ui)
        ui.add_enemies(fixed_array(
            FigureType.enemy_egyptian_spear, FigureType.enemy_egyptian_archer,
            FigureType.enemy_egyptian_fast_sword, FigureType.enemy_egyptian_camel,
            FigureType.enemy_egyptian_elephant, FigureType.enemy_egyptian_chariot, FigureType.enemy_egyptian_sword,
            FigureType.enemy_egyptian_heavy_sword, FigureType.enemy_egyptian_transport_ship,
            FigureType.enemy_egyptian_mounted_archer, FigureType.enemy_egyptian_axe,
            FigureType.enemy_egyptian_warship, FigureType.enemy_egyptian_galera
        ))
    }
}

[window(kind=figure_enemy_info_window)]
struct FigureEnemyKingdomeInfoWindow : FigureEnemyInfoWindow {
    function config(var ui : WindowParams) {
        self.add_figure_window(ui)
        ui.add_enemies(fixed_array(
            FigureType.enemy_kingdome_javelin, FigureType.enemy_kingdome_mounted,
            FigureType.enemy_kingdome_infantry
        ))
    }
}

[window(kind=figure_enemy_info_window)]
struct FigureEnemyHittiteInfoWindow : FigureEnemyInfoWindow {
    function config(var ui : WindowParams) {
        self.add_figure_window(ui)
        ui.add_enemies(fixed_array(
            FigureType.enemy_hittite_archer, FigureType.enemy_hittite_spearman,
            FigureType.enemy_hittite_transport_ship, FigureType.enemy_hittite_war_ship,
            FigureType.enemy_hittite_chariot
        ))
    }
}

[window(kind=figure_enemy_info_window)]
struct FigureEnemyHyksosInfoWindow : FigureEnemyInfoWindow {
    function config(var ui : WindowParams) {
        self.add_figure_window(ui)
        ui.add_enemies(fixed_array(
            FigureType.enemy_hyksos_archer, FigureType.enemy_hyksos_swordman,
            FigureType.enemy_hyksos_transport_ship, FigureType.enemy_hyksos_war_ship,
            FigureType.enemy_hyksos_chariot
        ))
    }
}

[window(kind=figure_enemy_info_window)]
struct FigureEnemyKushiteInfoWindow : FigureEnemyInfoWindow {
    function config(var ui : WindowParams) {
        self.add_figure_window(ui)
        ui.add_enemies(fixed_array(
            FigureType.enemy_kushite_spearman, FigureType.enemy_kushite_axeman,
            FigureType.enemy_kushite_transport_ship, FigureType.enemy_kushite_war_ship,
            FigureType.enemy_kushite_chariot
        ))
    }
}

[window(kind=figure_enemy_info_window)]
struct FigureEnemyLibianInfoWindow : FigureEnemyInfoWindow {
    function config(var ui : WindowParams) {
        self.add_figure_window(ui)
        ui.add_enemies(fixed_array(
            FigureType.enemy_libian_archer, FigureType.enemy_libian_swordman,
            FigureType.enemy_libian_transport_ship, FigureType.enemy_libian_war_ship,
            FigureType.enemy_libian_chariot
        ))
    }
}

[window(kind=figure_enemy_info_window)]
struct FigureEnemyNubianInfoWindow : FigureEnemyInfoWindow {
    function config(var ui : WindowParams) {
        self.add_figure_window(ui)
        ui.add_enemies(fixed_array(
            FigureType.enemy_nubian_archer, FigureType.enemy_nubian_axeman, FigureType.enemy_nubian_transport_ship,
            FigureType.enemy_nubian_war_ship, FigureType.enemy_nubian_chariot
        ))
    }
}

[window(kind=figure_enemy_info_window)]
struct FigureEnemyPersianInfoWindow : FigureEnemyInfoWindow {
    function config(var ui : WindowParams) {
        self.add_figure_window(ui)
        ui.add_enemies(fixed_array(
            FigureType.enemy_persian_archer, FigureType.enemy_persian_spearman,
            FigureType.enemy_persian_transport_ship, FigureType.enemy_persian_war_ship,
            FigureType.enemy_persian_chariot
        ))
    }
}

[window(kind=figure_enemy_info_window)]
struct FigureEnemyPhoenicianInfoWindow : FigureEnemyInfoWindow {
    function config(var ui : WindowParams) {
        self.add_figure_window(ui)
        ui.add_enemies(fixed_array(
            FigureType.enemy_phoenician_spearman, FigureType.enemy_phoenician_swordman,
            FigureType.enemy_phoenician_transport_ship, FigureType.enemy_phoenician_war_ship,
            FigureType.enemy_phoenician_chariot
        ))
    }
}

[window(kind=figure_enemy_info_window)]
struct FigureEnemyRomanInfoWindow : FigureEnemyInfoWindow {
    function config(var ui : WindowParams) {
        self.add_figure_window(ui)
        ui.add_enemies(fixed_array(
            FigureType.enemy_roman_archer, FigureType.enemy_roman_legioner, FigureType.enemy_roman_transport_ship,
            FigureType.enemy_roman_war_ship, FigureType.enemy_roman_chariot
        ))
    }
}

[window(kind=figure_enemy_info_window)]
struct FigureEnemySeapeopleInfoWindow : FigureEnemyInfoWindow {
    function config(var ui : WindowParams) {
        self.add_figure_window(ui)
        ui.add_enemies(fixed_array(
            FigureType.enemy_seapeople_archer, FigureType.enemy_seapeople_swordman,
            FigureType.enemy_seapeople_transport_ship, FigureType.enemy_seapeople_war_ship,
            FigureType.enemy_seapeople_chariot
        ))
    }
}

[window(kind=figure_enemy_info_window)]
struct FigureEnemyBedouinInfoWindow : FigureEnemyInfoWindow {
    function config(var ui : WindowParams) {
        self.add_figure_window(ui)
        ui.add_enemies(fixed_array(FigureType.bedouin))
    }
}

[window(kind=figure_enemy_info_window)]
struct FigureEnemyNavalInfoWindow : FigureEnemyInfoWindow {
    function config(var ui : WindowParams) {
        self.add_figure_window(ui)
        ui.add_enemies(fixed_array(FigureType.enemy_transport, FigureType.enemy_warship))
    }
}

[window(kind=figure_enemy_info_window)]
struct FigureEnemyMummyInfoWindow : FigureEnemyInfoWindow {
    function config(var ui : WindowParams) {
        self.add_figure_window(ui)
        ui.add_enemies(fixed_array(FigureType.mummy))
    }
}
