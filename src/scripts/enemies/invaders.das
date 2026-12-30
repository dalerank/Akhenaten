module invaders

[config_table]
function invader_enemy(var invader : invader_properties_t) {
    invader {
        phrases {
            title = PhraseMessage.foreign_army_attacks_you_title
            warnings = [
                PhraseMessage.foreign_army_attacks_you_initial_announcement,
                PhraseMessage.foreign_army_attacks_you_2year_reminder,
                PhraseMessage.foreign_army_attacks_you_1year_reminder,
                PhraseMessage.foreign_army_attacks_you_6month_warning,
                PhraseMessage.foreign_army_attacks_you_1month_warning
            ]
            city_attacked = PhraseMessage.foreign_army_attacks_you_city_attacked_alert
            no_reason = PhraseMessage.foreign_army_attacks_you_no_reason_a
            low_kingdom = PhraseMessage.foreign_army_attacks_you_no_reason_a
            disembarked = int(PhraseMessage.foreign_army_attacks_you_disembarked_alert)
        }
    }
}

[config_table]
function invader_egypt(var invader : invader_properties_t) {
    invader {
        phrases {
            title = PhraseMessage.eg_city_attacks_you_title
            warnings = [
                PhraseMessage.eg_city_attacks_you_initial_announcement,
                PhraseMessage.eg_city_attacks_you_2year_reminder,
                PhraseMessage.eg_city_attacks_you_1year_reminder,
                PhraseMessage.eg_city_attacks_you_6month_warning,
                PhraseMessage.eg_city_attacks_you_1month_warning
            ]
            city_attacked = PhraseMessage.eg_city_attacks_you_city_attacked_alert
            no_reason = PhraseMessage.eg_city_attacks_you_no_reason_a
            low_kingdom = PhraseMessage.eg_city_attacks_you_because_of_low_kingdom
            disembarked = int(PhraseMessage.eg_city_attacks_you_disembarked_alert)
        }
    }
}

[config_table]
function invader_pharaoh(var invader : invader_properties_t) {
    invader {
        phrases {
            title = PhraseMessage.pharaoh_attacks_you_title
            warnings = [
                PhraseMessage.pharaoh_attacks_you_initial_announcement,
                PhraseMessage.pharaoh_attacks_you_2year_reminder,
                PhraseMessage.pharaoh_attacks_you_1year_reminder,
                PhraseMessage.pharaoh_attacks_you_6month_warning,
                PhraseMessage.pharaoh_attacks_you_1month_warning
            ]
            city_attacked = PhraseMessage.pharaoh_attacks_you_city_attacked_alert
            no_reason = PhraseMessage.pharaoh_attacks_you_no_reason_a
            low_kingdom = PhraseMessage.pharaoh_attacks_you_because_of_low_kingdom
            disembarked = -1
        }
    }
}

[config_table]
function invader_bedouins(var invader : invader_properties_t) {
    invader {
        phrases {
            title = PhraseMessage.bedouin_attacks_you_title
            warnings = [
                PhraseMessage.bedouin_attacks_you_initial_announcement,
                PhraseMessage.bedouin_attacks_you_2year_reminder,
                PhraseMessage.bedouin_attacks_you_1year_reminder,
                PhraseMessage.bedouin_attacks_you_6month_warning,
                PhraseMessage.bedouin_attacks_you_1month_warning
            ]
            city_attacked = PhraseMessage.bedouin_attacks_you_city_attacked_alert
            no_reason = PhraseMessage.bedouin_attacks_you_no_reason_a
            low_kingdom = PhraseMessage.bedouin_attacks_you_no_reason_a
            disembarked = int(PhraseMessage.bedouin_attacks_you_disembarked_alert)
        }
    }
}

[config_table]
function invasion_limits(var limits : invasion_limits_t) {
    limits {
        min_amount = 1
        max_amount = 150
    }
}
