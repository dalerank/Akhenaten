module figure_sounds

[config_table]
function figure_sounds(var sounds : sound_figure_t) {
    with (sounds) {
        out_of_view_figures.set([
            FigureType.archer, FigureType.infantry, FigureType.fcharioteer, FigureType.bedouin,
            FigureType.transport_ship, FigureType.warship, FigureType.enemy_transport, FigureType.enemy_warship,
            FigureType.enemy_egyptian_warship, FigureType.enemy_egyptian_transport_ship,
            FigureType.enemy_egyptian_galera, FigureType.enemy_egyptian_archer, FigureType.enemy_egyptian_chariot,
            FigureType.enemy_kingdome_javelin, FigureType.enemy_kingdome_infantry,
            FigureType.enemy_kingdome_mounted, FigureType.enemy_barbarian_archer, FigureType.enemy_barbarian_sword,
            FigureType.enemy_egyptian_spear, FigureType.enemy_egyptian_sword, FigureType.enemy_egyptian_fast_sword,
            FigureType.enemy_egyptian_heavy_sword, FigureType.enemy_egyptian_axe, FigureType.enemy_assyrian_archer,
            FigureType.enemy_canaanite_archer, FigureType.enemy_hittite_archer, FigureType.enemy_hyksos_archer,
            FigureType.enemy_libian_archer, FigureType.enemy_nubian_archer, FigureType.enemy_persian_archer,
            FigureType.enemy_roman_archer, FigureType.enemy_seapeople_archer, FigureType.enemy_assyrian_sword,
            FigureType.enemy_canaanite_sword, FigureType.enemy_hyksos_swordman, FigureType.enemy_kushite_axeman,
            FigureType.enemy_libian_swordman, FigureType.enemy_nubian_axeman, FigureType.enemy_phoenician_swordman,
            FigureType.enemy_roman_legioner, FigureType.enemy_seapeople_swordman, FigureType.enemy_hittite_spearman,
            FigureType.enemy_kushite_spearman, FigureType.enemy_persian_spearman,
            FigureType.enemy_phoenician_spearman, FigureType.enemy_assyrian_chariot,
            FigureType.enemy_canaanite_chariot, FigureType.enemy_hittite_chariot, FigureType.enemy_hyksos_chariot,
            FigureType.enemy_kushite_chariot, FigureType.enemy_libian_chariot, FigureType.enemy_nubian_chariot,
            FigureType.enemy_persian_chariot, FigureType.enemy_phoenician_chariot, FigureType.enemy_roman_chariot,
            FigureType.enemy_seapeople_chariot, FigureType.enemy_barbarian_transport_ship,
            FigureType.enemy_assyrian_transport_ship, FigureType.enemy_canaanite_transport_ship,
            FigureType.enemy_hittite_transport_ship, FigureType.enemy_hyksos_transport_ship,
            FigureType.enemy_kushite_transport_ship, FigureType.enemy_libian_transport_ship,
            FigureType.enemy_nubian_transport_ship, FigureType.enemy_persian_transport_ship,
            FigureType.enemy_phoenician_transport_ship, FigureType.enemy_roman_transport_ship,
            FigureType.enemy_seapeople_transport_ship, FigureType.enemy_assyrian_war_ship,
            FigureType.enemy_canaanite_war_ship, FigureType.enemy_hittite_war_ship,
            FigureType.enemy_hyksos_war_ship, FigureType.enemy_kushite_war_ship, FigureType.enemy_libian_war_ship,
            FigureType.enemy_nubian_war_ship, FigureType.enemy_persian_war_ship,
            FigureType.enemy_phoenician_war_ship, FigureType.enemy_roman_war_ship,
            FigureType.enemy_seapeople_war_ship
        ])
        runs.add(first = FigureSound.citizen_1, count = 8)
        runs.add(first = FigureSound.market_trader_1, count = 4)
        groups.add(group = FigureSound.hyena, idle = "Wavs/hyena_r.wav", roam = "Wavs/hyenaroam.wav",
            attack = "Wavs/hyenaatk.wav", die = "Wavs/hyenadie.wav")
        groups.add(group = FigureSound.lion, idle = "Wavs/lion_r.wav", roam = "Wavs/lion_r.wav",
            attack = "Wavs/lion_r.wav", die = "Wavs/liondie.wav")
        groups.add(group = FigureSound.scorpion, idle = "Wavs/scorpion_r.wav", roam = "Wavs/scorpion_r.wav",
            attack = "Wavs/scorpion_r.wav", die = "Wavs/scorpiondie.wav")
        groups.add(group = FigureSound.asp, idle = "Wavs/asp_r.wav", roam = "Wavs/asp_r.wav",
            attack = "Wavs/asp_r.wav", die = "Wavs/aspdie.wav")
        groups.add(group = FigureSound.ostrich, idle = "Wavs/ostrich_r.wav", roam = "Wavs/ostrichroam.wav",
            die = "Wavs/ostrichdie.wav", run = "Wavs/ostrichrun.wav")
        groups.add(group = FigureSound.antelope, idle = "Wavs/antelop_r.wav", roam = "Wavs/anteloproam.wav",
            die = "Wavs/antelopdie.wav", run = "Wavs/anteloprun.wav")
        groups.add(group = FigureSound.hippo, idle = "Wavs/hippo_r.wav", attack = "Wavs/hippoatk.wav",
            die = "Wavs/hippodie.wav")
        groups.add(group = FigureSound.crocodile, idle = "Wavs/croc_r.wav", attack = "Wavs/crocatk.wav",
            die = "Wavs/crocdie.wav")
        groups.add(group = FigureSound.birds, idle = "Wavs/bird_r.wav", roam = "Wavs/birdroam.wav",
            die = "Wavs/birddie.wav")
        groups.add(group = FigureSound.tower_sentry, attack = "Wavs/sentry_atk.wav")
        groups.add(group = FigureSound.police, attack = "Wavs/police_atk.wav")
        groups.add(group = FigureSound.archer, attack = "Wavs/arch_atk.wav")
        groups.add(group = FigureSound.infantry, attack = "Wavs/spear_atk.wav")
        groups.add(group = FigureSound.chariot, attack = "Wavs/chariot_atk.wav", die = "Wavs/chariot_die.wav")
        groups.add(group = FigureSound.hunter_antelope, attack = "Wavs/hunt_ant_atk.wav")
        groups.add(group = FigureSound.hunter_ostrich, attack = "Wavs/hunt_ost_atk.wav")
        groups.add(group = FigureSound.hunter_birds, attack = "Wavs/hunt_bird_atk.wav")
        groups.add(group = FigureSound.ship, attack = "Wavs/ship_arrow.wav", die = "Wavs/ship_die.wav")
        groups.add(group = FigureSound.enemy_archer, attack = "Wavs/arch_atk.wav")
        groups.add(group = FigureSound.enemy_sword, attack = "Wavs/sword_atk.wav")
        groups.add(group = FigureSound.enemy_spear, attack = "Wavs/spear_atk.wav")
        groups.add(group = FigureSound.citizen_1, die = "Wavs/die1.wav")
        groups.add(group = FigureSound.citizen_2, die = "Wavs/die2.wav")
        groups.add(group = FigureSound.citizen_3, die = "Wavs/die3.wav")
        groups.add(group = FigureSound.citizen_4, die = "Wavs/die4.wav")
        groups.add(group = FigureSound.citizen_5, die = "Wavs/die5.wav")
        groups.add(group = FigureSound.citizen_6, die = "Wavs/die6.wav")
        groups.add(group = FigureSound.citizen_7, die = "Wavs/die7.wav")
        groups.add(group = FigureSound.citizen_8, die = "Wavs/die8.wav")
        groups.add(group = FigureSound.market_trader_1, die = "Wavs/dieg1.wav")
        groups.add(group = FigureSound.market_trader_2, die = "Wavs/dieg2.wav")
        groups.add(group = FigureSound.market_trader_3, die = "Wavs/dieg3.wav")
        groups.add(group = FigureSound.market_trader_4, die = "Wavs/dieg4.wav")
    }
}

[config_table]
function figure_sound_kinds(var kinds : figure_sound_kinds_t) {
    with (kinds) {
        default_die = FigureSound.citizen_1
        with (hunter_shot) {
            central = FigureSound.hunter_birds
            northern = FigureSound.hunter_antelope
            desert = FigureSound.hunter_ostrich
        }
        figures.add(types = [
            FigureType.archer, FigureType.enemy_kushite_spearman, FigureType.enemy_phoenician_spearman,
            FigureType.enemy_barbarian_archer, FigureType.enemy_assyrian_archer, FigureType.enemy_canaanite_archer,
            FigureType.enemy_hittite_archer, FigureType.enemy_hyksos_archer, FigureType.enemy_libian_archer,
            FigureType.enemy_nubian_archer, FigureType.enemy_persian_archer, FigureType.enemy_roman_archer,
            FigureType.enemy_seapeople_archer
        ], hit = FigureSound.archer)
        figures.add(types = [
            FigureType.enemy_egyptian_archer, FigureType.enemy_kingdome_javelin
        ], hit = FigureSound.archer, attack = FigureSound.archer)
        figures.add(types = [FigureType.infantry], hit = FigureSound.infantry)
        figures.add(types = [
            FigureType.enemy_kingdome_infantry, FigureType.enemy_egyptian_spear, FigureType.enemy_egyptian_sword,
            FigureType.enemy_egyptian_fast_sword, FigureType.enemy_egyptian_heavy_sword,
            FigureType.enemy_egyptian_axe
        ], hit = FigureSound.infantry, attack = FigureSound.infantry)
        figures.add(types = [
            FigureType.enemy_barbarian_sword, FigureType.enemy_assyrian_sword, FigureType.enemy_canaanite_sword,
            FigureType.enemy_hyksos_swordman, FigureType.enemy_kushite_axeman, FigureType.enemy_libian_swordman,
            FigureType.enemy_nubian_axeman, FigureType.enemy_phoenician_swordman, FigureType.enemy_roman_legioner,
            FigureType.enemy_seapeople_swordman, FigureType.enemy_hittite_spearman,
            FigureType.enemy_persian_spearman
        ], hit = FigureSound.infantry)
        figures.add(types = [
            FigureType.enemy_egyptian_chariot, FigureType.enemy_kingdome_mounted
        ], hit = FigureSound.chariot, die = FigureSound.chariot, attack = FigureSound.chariot)
        figures.add(types = [
            FigureType.fcharioteer, FigureType.enemy_assyrian_chariot, FigureType.enemy_canaanite_chariot,
            FigureType.enemy_hittite_chariot, FigureType.enemy_hyksos_chariot, FigureType.enemy_kushite_chariot,
            FigureType.enemy_libian_chariot, FigureType.enemy_nubian_chariot, FigureType.enemy_persian_chariot,
            FigureType.enemy_phoenician_chariot, FigureType.enemy_roman_chariot, FigureType.enemy_seapeople_chariot
        ], hit = FigureSound.chariot, die = FigureSound.chariot)
        figures.add(types = [FigureType.bedouin], hit = FigureSound.chariot, attack = FigureSound.police)
        figures.add(types = [FigureType.constable], attack = FigureSound.police)
        figures.add(types = [FigureType.tower_sentry], attack = FigureSound.tower_sentry)
        figures.add(types = [
            FigureType.warship, FigureType.enemy_warship, FigureType.enemy_egyptian_warship,
            FigureType.enemy_egyptian_galera, FigureType.enemy_assyrian_war_ship,
            FigureType.enemy_canaanite_war_ship, FigureType.enemy_hittite_war_ship,
            FigureType.enemy_hyksos_war_ship, FigureType.enemy_kushite_war_ship, FigureType.enemy_libian_war_ship,
            FigureType.enemy_nubian_war_ship, FigureType.enemy_persian_war_ship,
            FigureType.enemy_phoenician_war_ship, FigureType.enemy_roman_war_ship,
            FigureType.enemy_seapeople_war_ship
        ], hit = FigureSound.ship, die = FigureSound.ship)
        figures.add(types = [
            FigureType.transport_ship, FigureType.enemy_transport, FigureType.enemy_egyptian_transport_ship,
            FigureType.enemy_barbarian_transport_ship, FigureType.enemy_assyrian_transport_ship,
            FigureType.enemy_canaanite_transport_ship, FigureType.enemy_hittite_transport_ship,
            FigureType.enemy_hyksos_transport_ship, FigureType.enemy_kushite_transport_ship,
            FigureType.enemy_libian_transport_ship, FigureType.enemy_nubian_transport_ship,
            FigureType.enemy_persian_transport_ship, FigureType.enemy_phoenician_transport_ship,
            FigureType.enemy_roman_transport_ship, FigureType.enemy_seapeople_transport_ship
        ], die = FigureSound.ship)
        figures.add(types = [FigureType.market_trader], die = FigureSound.market_trader_1)
        figures.add(types = [FigureType.hyena], die = FigureSound.hyena, attack = FigureSound.hyena,
            click = FigureSound.hyena)
        figures.add(types = [FigureType.lion], die = FigureSound.lion, attack = FigureSound.lion,
            click = FigureSound.lion)
        figures.add(types = [FigureType.scorpion], die = FigureSound.scorpion, attack = FigureSound.scorpion,
            click = FigureSound.scorpion)
        figures.add(types = [FigureType.asp], die = FigureSound.asp, attack = FigureSound.asp, click = FigureSound.asp)
        figures.add(types = [FigureType.ostrich], die = FigureSound.ostrich, click = FigureSound.ostrich)
        figures.add(types = [FigureType.antelope], die = FigureSound.antelope, click = FigureSound.antelope)
        figures.add(types = [FigureType.hippo], die = FigureSound.hippo, attack = FigureSound.hippo,
            click = FigureSound.hippo)
        figures.add(types = [FigureType.crocodile], die = FigureSound.crocodile, attack = FigureSound.crocodile,
            click = FigureSound.crocodile)
        figures.add(types = [FigureType.birds], die = FigureSound.birds, click = FigureSound.birds)
    }
}
