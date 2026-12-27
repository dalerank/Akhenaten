module mitani_army

require enemy_units

[config_table]
function enemy_mitani(var army : enemy_properties_t) {
    army {
        figure_types = [
            FigureType.enemy_hittite_archer,
            FigureType.enemy_hittite_spearman,
            FigureType.enemy_hittite_chariot
        ]
        percentage_type1 = 50
        percentage_type2 = 50
        percentage_type3 = 0
        army_title = 31
        layout = FormationLayout.enemy_mob
        warship = FigureType.enemy_hittite_war_ship
        transport = FigureType.enemy_hittite_transport_ship
    }
}
