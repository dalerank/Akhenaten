require tests/integral_test

// OG scenario_events.c scenario_event_process_invasion: an invasion is announced at its date, then 24, 12, 6 and 1 months
// before the attack, which comes `months` after the date and may start the event `ok`. Points from 9 on are sea points. The
// year, the size and the points (without the last one) are the ranges that the original rolls in; the year of an event that
// another one starts is a number of months after it.

let FIRST_SEA_POINT = 9
let MOST_MONTHS = 1200
let UNCOUNTED = -1
let ONLY_LINKED = -1

struct Raid {
    id : int
    year : int
    month : int
    months : int
    invader : EventInvader = EventInvader.enemy
    enemy : EnemyType
    size : int
    points : int2
    warships : int
    target : EventAttack
    chained : int
}

struct Refusal {
    mission : int
    year : int
    month : int
    tag : int
}

struct Invasion {
    id : int
    year : int2
    month : int = ONLY_LINKED
    months : int
    invader : EventInvader = EventInvader.enemy
    size : int2
    points : int2
    warships : int
    target : EventAttack
    ok : int = -1
}

struct Link {
    mission : int
    year : int
    month : int
    id : int
    cause : int
}

struct InvaderMessages {
    invader : EventInvader
    title : PhraseMessage
    attacked : PhraseMessage
}

let MESSAGES = fixed_array(
    InvaderMessages(invader = EventInvader.enemy, title = PhraseMessage.foreign_army_attacks_you_title,
        attacked = PhraseMessage.foreign_army_attacks_you_city_attacked_alert),
    InvaderMessages(invader = EventInvader.egypt, title = PhraseMessage.eg_city_attacks_you_title,
        attacked = PhraseMessage.eg_city_attacks_you_city_attacked_alert),
    InvaderMessages(invader = EventInvader.pharaoh, title = PhraseMessage.pharaoh_attacks_you_title,
        attacked = PhraseMessage.pharaoh_attacks_you_city_attacked_alert),
    InvaderMessages(invader = EventInvader.beduins, title = PhraseMessage.bedouin_attacks_you_title,
        attacked = PhraseMessage.bedouin_attacks_you_city_attacked_alert)
)

let MIGDOL = fixed_array(
    Raid(id = 6, year = 1, month = 4, months = 1, enemy = EnemyType.assyrian, size = 4, points = int2(1),
        target = EventAttack.troops),
    Raid(id = 7, year = 2, month = 8, months = 4, enemy = EnemyType.assyrian, size = 8, points = int2(1, 2),
        target = EventAttack.troops, chained = 1),
    Raid(id = 8, year = 4, month = 3, months = 4, enemy = EnemyType.assyrian, size = 15, points = int2(2, 3),
        target = EventAttack.food),
    Raid(id = 9, year = 5, month = 3, months = 5, enemy = EnemyType.assyrian, size = 25, points = int2(4, 5),
        target = EventAttack.best_buildings)
)

let TANIS = fixed_array(
    Raid(id = 0, year = 4, month = 0, months = 2, enemy = EnemyType.persian, size = 0, points = int2(9, 10), warships = 3),
    Raid(id = 5, year = 6, month = 2, months = 8, enemy = EnemyType.persian, size = 16, points = int2(11), warships = 5,
        target = EventAttack.best_buildings),
    Raid(id = 20, year = 7, month = 2, months = 2, enemy = EnemyType.persian, size = 0, points = int2(9, 10), warships = 3),
    Raid(id = 12, year = 8, month = 2, months = 10, enemy = EnemyType.persian, size = 12, points = int2(10, 12),
        warships = 4, target = EventAttack.random)
)

let ALEXANDRIA = fixed_array(
    Raid(id = 4, year = 3, month = 2, months = 8, enemy = EnemyType.phoenician, size = 7, points = int2(9, 11),
        warships = 3, target = EventAttack.random, chained = 1),
    Raid(id = 11, year = 8, month = 8, months = 6, enemy = EnemyType.phoenician, size = 0, points = int2(12, 13),
        warships = 3),
    Raid(id = 26, year = 9, month = 1, months = 6, invader = EventInvader.pharaoh, enemy = EnemyType.egyptian, size = 20,
        points = int2(1, 3), target = EventAttack.best_buildings, chained = 1)
)

let MARITIS = fixed_array(
    Raid(id = 3, year = 2, month = 7, months = 6, invader = EventInvader.egypt, enemy = EnemyType.egyptian, size = 30,
        points = int2(1, 5), target = EventAttack.troops),
    Raid(id = 4, year = 3, month = 2, months = 6, invader = EventInvader.egypt, enemy = EnemyType.egyptian, size = 25,
        points = int2(1, 5), target = EventAttack.troops, chained = 1),
    Raid(id = 13, year = 5, month = 3, months = 6, invader = EventInvader.egypt, enemy = EnemyType.egyptian, size = 26,
        points = int2(1, 5), target = EventAttack.random, chained = 1)
)

let ALEXANDRIA3 = fixed_array(
    Raid(id = 39, year = 5, month = 0, months = 12, enemy = EnemyType.roman, size = 0, points = int2(9, 10), warships = 2),
    Raid(id = 39, year = 6, month = 7, months = 12, enemy = EnemyType.roman, size = 0, points = int2(9, 10), warships = 2)
)

let TIMNA = fixed_array(
    Raid(id = 4, year = 2, month = 7, months = 12, invader = EventInvader.beduins, enemy = EnemyType.bedouin, size = 9,
        points = int2(2), target = EventAttack.random),
    Raid(id = 8, year = 3, month = 9, months = 9, invader = EventInvader.beduins, enemy = EnemyType.bedouin, size = 16,
        points = int2(1), target = EventAttack.vaults),
    Raid(id = 9, year = 5, month = 0, months = 7, invader = EventInvader.beduins, enemy = EnemyType.bedouin, size = 24,
        points = int2(1, 4), target = EventAttack.vaults)
)

let BEHDET = fixed_array(
    Raid(id = 9, year = 5, month = 1, months = 18, enemy = EnemyType.nubian, size = 5, points = int2(9), warships = 2,
        target = EventAttack.random),
    Raid(id = 13, year = 15, month = 0, months = 16, enemy = EnemyType.nubian, size = 16, points = int2(9), warships = 3,
        target = EventAttack.troops, chained = 2),
    Raid(id = 18, year = 19, month = 4, months = 16, enemy = EnemyType.nubian, size = 4, points = int2(9), warships = 2,
        target = EventAttack.best_buildings)
)

let ABYDOS = fixed_array(
    Raid(id = 13, year = 14, month = 9, months = 16, enemy = EnemyType.nubian, size = 3, points = int2(9), warships = 1,
        target = EventAttack.random)
)

let SELIMA = fixed_array(
    Raid(id = 5, year = 2, month = 4, months = 12, enemy = EnemyType.libian, size = 9, points = int2(2),
        target = EventAttack.troops, chained = 2),
    Raid(id = 25, year = 7, month = 0, months = 4, enemy = EnemyType.libian, size = 22, points = int2(2),
        target = EventAttack.troops, chained = UNCOUNTED)
)

let SERABIT = fixed_array(
    Invasion(id = 5, year = int2(1, 2), month = 4, months = 0, invader = EventInvader.beduins, size = int2(12, 19),
        points = int2(1, 4), target = EventAttack.random),
    Invasion(id = 6, year = int2(1), month = 10, months = 24, size = int2(8), points = int2(4),
        target = EventAttack.vaults),
    Invasion(id = 8, year = int2(3), month = 3, months = 12, size = int2(12), points = int2(3),
        target = EventAttack.best_buildings),
    Invasion(id = 9, year = int2(4), month = 8, months = 24, size = int2(20, 23), points = int2(4),
        target = EventAttack.food),
    Invasion(id = 12, year = int2(6), month = 0, months = 24, size = int2(24, 29), points = int2(1),
        target = EventAttack.vaults),
    Invasion(id = 14, year = int2(7, 8), month = 6, months = 18, size = int2(28), points = int2(2),
        target = EventAttack.random),
    Invasion(id = 15, year = int2(10), month = 1, months = 24, size = int2(32), points = int2(3, 4),
        target = EventAttack.best_buildings)
)

let MEIDUM = fixed_array(
    Invasion(id = 70, year = int2(4, 9), month = 6, months = 12, size = int2(16, 23), points = int2(1),
        target = EventAttack.random)
)

let NORTH_DAHSHUR = fixed_array(
    Invasion(id = 6, year = int2(4, 7), month = 8, months = 2, invader = EventInvader.beduins, size = int2(8, 11),
        points = int2(1, 3), target = EventAttack.random),
    Invasion(id = 7, year = int2(3), month = 11, months = 18, size = int2(3, 5), points = int2(1, 2),
        target = EventAttack.food, ok = 8),
    Invasion(id = 8, year = int2(36, 53), months = 24, size = int2(4, 7), points = int2(1, 2),
        target = EventAttack.best_buildings, ok = 9),
    Invasion(id = 9, year = int2(40, 59), months = 24, size = int2(6, 9), points = int2(1, 2), target = EventAttack.food,
        ok = 8),
    Invasion(id = 10, year = int2(20), month = 7, months = 24, size = int2(6, 11), points = int2(1, 2),
        target = EventAttack.vaults),
    Invasion(id = 30, year = int2(36), months = 30, size = int2(10, 15), points = int2(1, 2),
        target = EventAttack.best_buildings)
)

let IUNET = fixed_array(
    Invasion(id = 3, year = int2(2), month = 7, months = 9, size = int2(0), points = int2(9), warships = 1),
    Invasion(id = 8, year = int2(4), month = 0, months = 9, size = int2(10), points = int2(9), warships = 2,
        target = EventAttack.random),
    Invasion(id = 12, year = int2(5), month = 10, months = 9, size = int2(20), points = int2(9), warships = 4,
        target = EventAttack.random),
    Invasion(id = 13, year = int2(8), month = 0, months = 12, size = int2(32), points = int2(9), warships = 5,
        target = EventAttack.food),
    Invasion(id = 16, year = int2(2), months = 2, invader = EventInvader.egypt, size = int2(24), points = int2(10),
        warships = 6, target = EventAttack.food),
    Invasion(id = 17, year = int2(16), month = 10, months = 18, size = int2(48), points = int2(9), warships = 8,
        target = EventAttack.food, ok = 11)
)

let ROSTJA = fixed_array(
    Invasion(id = 26, year = int2(5), month = 7, months = 10, size = int2(6, 11), points = int2(1, 8),
        target = EventAttack.best_buildings),
    Invasion(id = 29, year = int2(6, 9), months = 6, size = int2(8, 15), points = int2(1, 8), target = EventAttack.vaults),
    Invasion(id = 35, year = int2(6, 8), months = 9, size = int2(8, 15), points = int2(1, 8), target = EventAttack.food,
        ok = 34),
    Invasion(id = 37, year = int2(22, 27), month = 10, months = 2, size = int2(8, 15), points = int2(1, 8),
        target = EventAttack.food, ok = 3)
)

let BAHARIYA = fixed_array(
    Invasion(id = 0, year = int2(5), month = 9, months = 0, size = int2(8), points = int2(1), target = EventAttack.random,
        ok = 1),
    Invasion(id = 1, year = int2(7), month = 4, months = 2, size = int2(16), points = int2(1), target = EventAttack.food,
        ok = 2),
    Invasion(id = 3, year = int2(8), month = 10, months = 2, invader = EventInvader.beduins, size = int2(16),
        points = int2(8), target = EventAttack.food),
    Invasion(id = 4, year = int2(9), month = 2, months = 12, size = int2(32), points = int2(3),
        target = EventAttack.vaults, ok = 2),
    Invasion(id = 5, year = int2(11), month = 6, months = 2, size = int2(64), points = int2(2),
        target = EventAttack.best_buildings),
    Invasion(id = 7, year = int2(12), month = 3, months = 2, invader = EventInvader.beduins, size = int2(32),
        points = int2(7), target = EventAttack.food),
    Invasion(id = 9, year = int2(14), month = 0, months = 2, invader = EventInvader.beduins, size = int2(64),
        points = int2(6, 8), target = EventAttack.food),
    Invasion(id = 11, year = int2(17), month = 4, months = 2, size = int2(80), points = int2(1, 4),
        target = EventAttack.troops),
    Invasion(id = 12, year = int2(17), month = 9, months = 2, invader = EventInvader.beduins, size = int2(32),
        points = int2(4, 8), target = EventAttack.food),
    Invasion(id = 13, year = int2(21), month = 2, months = 2, size = int2(96), points = int2(1, 4),
        target = EventAttack.vaults),
    Invasion(id = 14, year = int2(22), month = 1, months = 2, size = int2(48), points = int2(1, 4),
        target = EventAttack.best_buildings),
    Invasion(id = 15, year = int2(22), month = 6, months = 2, invader = EventInvader.beduins, size = int2(32),
        points = int2(4, 8), target = EventAttack.food),
    Invasion(id = 17, year = int2(26), month = 3, months = 2, size = int2(80), points = int2(1, 4),
        target = EventAttack.troops),
    Invasion(id = 18, year = int2(26), month = 10, months = 2, size = int2(48), points = int2(1, 4),
        target = EventAttack.food),
    Invasion(id = 19, year = int2(27), month = 3, months = 2, invader = EventInvader.beduins, size = int2(32),
        points = int2(4, 8), target = EventAttack.food),
    Invasion(id = 21, year = int2(31), month = 1, months = 2, size = int2(64), points = int2(1, 4),
        target = EventAttack.vaults),
    Invasion(id = 22, year = int2(31), month = 4, months = 2, size = int2(96), points = int2(1, 4),
        target = EventAttack.best_buildings),
    Invasion(id = 23, year = int2(31), month = 10, months = 2, invader = EventInvader.beduins, size = int2(48),
        points = int2(4, 8), target = EventAttack.food),
    Invasion(id = 24, year = int2(35, 69), month = 5, months = 6, size = int2(64), points = int2(1, 4),
        target = EventAttack.food),
    Invasion(id = 26, year = int2(2), month = 0, months = 12, size = int2(8, 11), points = int2(1, 8),
        target = EventAttack.best_buildings, ok = 27)
)

let DUNQUL = fixed_array(
    Invasion(id = 11, year = int2(1), month = 0, months = 6, invader = EventInvader.beduins, size = int2(5, 9),
        points = int2(8), target = EventAttack.random),
    Invasion(id = 12, year = int2(3, 4), month = 0, months = 3, invader = EventInvader.beduins, size = int2(10, 15),
        points = int2(1, 8), target = EventAttack.random, ok = 1),
    Invasion(id = 14, year = int2(4, 5), month = 4, months = 12, size = int2(16, 47), points = int2(3, 6),
        target = EventAttack.random, ok = 15)
)

let SAWU = fixed_array(
    Invasion(id = 23, year = int2(4), month = 10, months = 8, invader = EventInvader.beduins, size = int2(8, 9),
        points = int2(3), target = EventAttack.random),
    Invasion(id = 24, year = int2(12), month = 0, months = 12, size = int2(5), points = int2(9), warships = 2,
        target = EventAttack.troops),
    Invasion(id = 25, year = int2(20), month = 0, months = 8, invader = EventInvader.beduins, size = int2(8, 11),
        points = int2(1, 2), target = EventAttack.random),
    Invasion(id = 26, year = int2(23), month = 11, months = 12, size = int2(8, 11), points = int2(9), warships = 2,
        target = EventAttack.food),
    Invasion(id = 27, year = int2(30), month = 0, months = 8, invader = EventInvader.beduins, size = int2(8, 11),
        points = int2(1, 2), target = EventAttack.random),
    Invasion(id = 28, year = int2(45), month = 4, months = 12, size = int2(8, 11), points = int2(9), warships = 2,
        target = EventAttack.troops)
)

let HEH = fixed_array(
    Invasion(id = 18, year = int2(6), month = 11, months = 6, size = int2(16), points = int2(10), warships = 2,
        target = EventAttack.random),
    Invasion(id = 20, year = int2(8), month = 4, months = 9, size = int2(36, 47), points = int2(9), warships = 6,
        target = EventAttack.random),
    Invasion(id = 21, year = int2(10), month = 0, months = 9, size = int2(40), points = int2(9), warships = 4,
        target = EventAttack.random),
    Invasion(id = 22, year = int2(12), month = 6, months = 9, size = int2(40), points = int2(1, 3),
        target = EventAttack.random, ok = 23),
    Invasion(id = 23, year = int2(0), months = 0, size = int2(20), points = int2(9), warships = 2,
        target = EventAttack.random),
    Invasion(id = 24, year = int2(16), month = 0, months = 9, size = int2(60), points = int2(9), warships = 6,
        target = EventAttack.random),
    Invasion(id = 25, year = int2(19), month = 6, months = 12, size = int2(40), points = int2(1, 8),
        target = EventAttack.random),
    Invasion(id = 27, year = int2(21, 24), month = 0, months = 3, size = int2(16, 31), points = int2(8),
        target = EventAttack.random),
    Invasion(id = 28, year = int2(8, 14), month = 0, months = 6, size = int2(16, 23), points = int2(1, 8),
        target = EventAttack.random),
    Invasion(id = 29, year = int2(40), month = 0, months = 12, size = int2(72), points = int2(1, 8),
        target = EventAttack.random),
    Invasion(id = 30, year = int2(50), month = 7, months = 12, size = int2(72), points = int2(9), warships = 6,
        target = EventAttack.random),
    Invasion(id = 31, year = int2(60), month = 10, months = 12, size = int2(72), points = int2(9), warships = 7,
        target = EventAttack.random)
)

let BYBLOS = fixed_array(
    Invasion(id = 0, year = int2(2), month = 0, months = 6, size = int2(16, 31), points = int2(1, 4),
        target = EventAttack.best_buildings),
    Invasion(id = 4, year = int2(9, 14), months = 9, size = int2(64), points = int2(1, 4), target = EventAttack.food,
        ok = 2),
    Invasion(id = 5, year = int2(6), month = 4, months = 2, size = int2(64), points = int2(5, 8),
        target = EventAttack.food),
    Invasion(id = 12, year = int2(8), months = 2, size = int2(48, 71), points = int2(5, 8), target = EventAttack.food),
    Invasion(id = 24, year = int2(11, 12), month = 3, months = 6, invader = EventInvader.beduins, size = int2(72, 103),
        points = int2(1, 8), target = EventAttack.food),
    Invasion(id = 27, year = int2(12, 23), months = 2, size = int2(96, 143), points = int2(5, 8),
        target = EventAttack.food, ok = 45),
    Invasion(id = 29, year = int2(13, 16), month = 0, months = 6, size = int2(96, 143), points = int2(9, 13),
        warships = 12, target = EventAttack.random),
    Invasion(id = 33, year = int2(22), month = 8, months = 18, size = int2(112, 143), points = int2(1, 8),
        target = EventAttack.vaults),
    Invasion(id = 37, year = int2(28, 30), month = 8, months = 6, size = int2(112, 143), points = int2(9, 13),
        warships = 12, target = EventAttack.food)
)

let SUMUR = fixed_array(
    Invasion(id = 11, year = int2(0), months = 10, size = int2(40, 44), points = int2(1, 3), target = EventAttack.random),
    Invasion(id = 31, year = int2(11, 12), month = 3, months = 7, size = int2(30, 36), points = int2(5),
        target = EventAttack.best_buildings)
)

let QADESH = fixed_array(
    Invasion(id = 1, year = int2(1), month = 4, months = 12, size = int2(50), points = int2(1, 3),
        target = EventAttack.troops, ok = 19),
    Invasion(id = 19, year = int2(0), months = 0, size = int2(30), points = int2(4, 5), target = EventAttack.troops,
        ok = 22),
    Invasion(id = 22, year = int2(2), months = 0, size = int2(35), points = int2(1, 5), target = EventAttack.random)
)

let ABU_SIMBEL = fixed_array(
    Raid(id = 12, year = 5, month = 10, months = 6, enemy = EnemyType.nubian, size = 25, points = int2(1, 3),
        target = EventAttack.random),
    Raid(id = 20, year = 8, month = 1, months = 9, enemy = EnemyType.nubian, size = 27, points = int2(3),
        target = EventAttack.troops, chained = UNCOUNTED)
)

let PI_YER = fixed_array(
    Invasion(id = 4, year = int2(1), months = 8, size = int2(17, 23), points = int2(9), warships = 3,
        target = EventAttack.best_buildings, ok = 9),
    Invasion(id = 9, year = int2(1), months = 2, size = int2(11, 13), points = int2(1), target = EventAttack.food),
    Invasion(id = 29, year = int2(4, 5), months = 12, invader = EventInvader.pharaoh, size = int2(12, 15),
        points = int2(2), target = EventAttack.best_buildings),
    Invasion(id = 39, year = int2(9, 14), months = 6, size = int2(24, 27), points = int2(9), warships = 3,
        target = EventAttack.random)
)

let ACTIUM = fixed_array(
    Raid(id = 12, year = 4, month = 4, months = 4, enemy = EnemyType.roman, size = 19, points = int2(9, 11), warships = 5,
        target = EventAttack.troops),
    Raid(id = 17, year = 4, month = 10, months = 1, enemy = EnemyType.roman, size = 40, points = int2(9, 11), warships = 4,
        target = EventAttack.troops, chained = 1)
)

let ROWARTY = fixed_array(
    Raid(id = 8, year = 2, month = 8, months = 5, enemy = EnemyType.seapeople, size = 38, points = int2(9, 13),
        warships = 5, target = EventAttack.vaults, chained = UNCOUNTED),
    Raid(id = 0, year = 3, month = 1, months = 6, enemy = EnemyType.seapeople, size = 20, points = int2(9, 13),
        warships = 2, target = EventAttack.food),
    Raid(id = 1, year = 5, month = 8, months = 6, enemy = EnemyType.seapeople, size = 35, points = int2(9, 15),
        warships = 6, target = EventAttack.random),
    Raid(id = 5, year = 7, month = 1, months = 6, enemy = EnemyType.seapeople, size = 44, points = int2(9, 13),
        warships = 8, target = EventAttack.food),
    Raid(id = 11, year = 45, month = 10, months = 6, enemy = EnemyType.seapeople, size = 56, points = int2(9, 13),
        warships = 6, target = EventAttack.random),
    Raid(id = 56, year = 53, month = 1, months = 6, enemy = EnemyType.seapeople, size = 72, points = int2(9, 16),
        warships = 12, target = EventAttack.random)
)

let WASET = fixed_array(
    Invasion(id = 7, year = int2(3, 4), months = 2, invader = EventInvader.egypt, size = int2(4, 7), points = int2(9),
        warships = 1, target = EventAttack.vaults),
    Invasion(id = 21, year = int2(4, 5), months = 3, invader = EventInvader.egypt, size = int2(4, 7), points = int2(9),
        warships = 1, target = EventAttack.vaults)
)

let KEBET = fixed_array(
    Invasion(id = 19, year = int2(2), months = 6, invader = EventInvader.egypt, size = int2(60), points = int2(1),
        target = EventAttack.best_buildings, ok = 20),
    Invasion(id = 20, year = int2(0), months = 0, invader = EventInvader.egypt, size = int2(60), points = int2(8),
        target = EventAttack.best_buildings),
    Invasion(id = 24, year = int2(2), month = 4, months = 6, invader = EventInvader.egypt, size = int2(16, 19),
        points = int2(1), target = EventAttack.best_buildings),
    Invasion(id = 25, year = int2(5), month = 1, months = 6, invader = EventInvader.egypt, size = int2(32, 39),
        points = int2(1), target = EventAttack.best_buildings),
    Invasion(id = 26, year = int2(7), month = 9, months = 6, invader = EventInvader.egypt, size = int2(50, 63),
        points = int2(3), target = EventAttack.random),
    Invasion(id = 27, year = int2(10), month = 0, months = 6, invader = EventInvader.egypt, size = int2(64, 71),
        points = int2(1, 3), target = EventAttack.random, ok = 28),
    Invasion(id = 28, year = int2(0), months = 0, invader = EventInvader.egypt, size = int2(0), points = int2(9),
        warships = 5)
)

let ITJTAWY = fixed_array(
    Invasion(id = 3, year = int2(5, 7), months = 5, invader = EventInvader.egypt, size = int2(5, 10), points = int2(1, 5),
        target = EventAttack.random, ok = 5),
    Invasion(id = 22, year = int2(6, 7), months = 8, invader = EventInvader.egypt, size = int2(5, 9), points = int2(1, 5),
        target = EventAttack.random, ok = 23),
    Invasion(id = 34, year = int2(8, 9), months = 8, invader = EventInvader.egypt, size = int2(10, 14),
        points = int2(1, 5), target = EventAttack.random, ok = 41),
    Invasion(id = 64, year = int2(5, 7), months = 8, invader = EventInvader.egypt, size = int2(5, 7), points = int2(1, 5),
        target = EventAttack.random, ok = 65),
    Invasion(id = 76, year = int2(3, 5), months = 6, invader = EventInvader.egypt, size = int2(6, 9), points = int2(1, 5),
        target = EventAttack.food, ok = 77)
)

let IKEN = fixed_array(
    Invasion(id = 5, year = int2(6), months = 6, invader = EventInvader.egypt, size = int2(64), points = int2(4),
        target = EventAttack.best_buildings),
    Invasion(id = 6, year = int2(2), month = 8, months = 6, invader = EventInvader.beduins, size = int2(12),
        points = int2(3), target = EventAttack.random),
    Invasion(id = 7, year = int2(10), month = 7, months = 4, size = int2(12), points = int2(9), warships = 2,
        target = EventAttack.random),
    Invasion(id = 18, year = int2(6), months = 9, size = int2(32), points = int2(9), warships = 5,
        target = EventAttack.random, ok = 19),
    Invasion(id = 19, year = int2(3), months = 12, size = int2(64), points = int2(1, 3), target = EventAttack.food,
        ok = 21),
    Invasion(id = 21, year = int2(3), months = 12, size = int2(72), points = int2(3), target = EventAttack.troops, ok = 22),
    Invasion(id = 22, year = int2(9), months = 9, size = int2(24), points = int2(9), warships = 6,
        target = EventAttack.food, ok = 23),
    Invasion(id = 23, year = int2(2), months = 4, size = int2(96), points = int2(3), target = EventAttack.random, ok = 25),
    Invasion(id = 36, year = int2(12), month = 9, months = 6, invader = EventInvader.beduins, size = int2(64),
        points = int2(1, 8), target = EventAttack.random),
    Invasion(id = 37, year = int2(15), month = 3, months = 6, invader = EventInvader.beduins, size = int2(64),
        points = int2(1, 8), target = EventAttack.random),
    Invasion(id = 38, year = int2(20), month = 10, months = 4, invader = EventInvader.beduins, size = int2(64),
        points = int2(1, 8), target = EventAttack.random),
    Invasion(id = 39, year = int2(23), month = 7, months = 6, invader = EventInvader.beduins, size = int2(96),
        points = int2(1, 8), target = EventAttack.random),
    Invasion(id = 40, year = int2(27), month = 0, months = 4, invader = EventInvader.beduins, size = int2(96),
        points = int2(1, 8), target = EventAttack.random)
)

let KHMUN = fixed_array(
    Invasion(id = 4, year = int2(12), months = 9, size = int2(16), points = int2(1), target = EventAttack.best_buildings,
        ok = 5),
    Invasion(id = 10, year = int2(3, 5), months = 3, size = int2(32), points = int2(2),
        target = EventAttack.best_buildings, ok = 8),
    Invasion(id = 13, year = int2(6, 8), months = 6, size = int2(48), points = int2(2),
        target = EventAttack.best_buildings, ok = 14),
    Invasion(id = 18, year = int2(6, 23), months = 6, size = int2(16, 47), points = int2(2), target = EventAttack.random,
        ok = 19),
    Invasion(id = 19, year = int2(6, 23), months = 6, size = int2(16, 47), points = int2(2), target = EventAttack.random,
        ok = 18)
)

let THINIS = fixed_array(
    Invasion(id = 19, year = int2(1), months = 4, invader = EventInvader.egypt, size = int2(32, 47), points = int2(1),
        target = EventAttack.random, ok = 27),
    Invasion(id = 20, year = int2(7), month = 0, months = 10, size = int2(24, 31), points = int2(10), warships = 1,
        target = EventAttack.random, ok = 28),
    Invasion(id = 38, year = int2(1), months = 4, size = int2(16, 31), points = int2(10), warships = 2,
        target = EventAttack.random, ok = 43),
    Invasion(id = 40, year = int2(3), months = 2, invader = EventInvader.egypt, size = int2(72), points = int2(10),
        warships = 4, target = EventAttack.random, ok = 42),
    Invasion(id = 43, year = int2(1), months = 4, invader = EventInvader.egypt, size = int2(32, 47), points = int2(9),
        warships = 4, target = EventAttack.random, ok = 44),
    Invasion(id = 47, year = int2(4), months = 1, invader = EventInvader.egypt, size = int2(32), points = int2(2),
        target = EventAttack.random, ok = 48),
    Invasion(id = 48, year = int2(1), months = 2, size = int2(48), points = int2(10), warships = 3,
        target = EventAttack.random, ok = 49),
    Invasion(id = 51, year = int2(1), months = 2, invader = EventInvader.egypt, size = int2(72), points = int2(9),
        warships = 5, target = EventAttack.random, ok = 52),
    Invasion(id = 52, year = int2(1), months = 2, size = int2(48), points = int2(13), warships = 3,
        target = EventAttack.random, ok = 53),
    Invasion(id = 61, year = int2(5), month = 0, months = 5, size = int2(16, 31), points = int2(3, 4),
        target = EventAttack.random)
)

let BUHEN = fixed_array(
    Invasion(id = 9, year = int2(6), month = 5, months = 24, size = int2(8), points = int2(1),
        target = EventAttack.best_buildings),
    Invasion(id = 14, year = int2(10), month = 6, months = 24, size = int2(16), points = int2(2),
        target = EventAttack.best_buildings),
    Invasion(id = 16, year = int2(12), month = 8, months = 24, size = int2(16), points = int2(3),
        target = EventAttack.random),
    Invasion(id = 17, year = int2(13), month = 3, months = 24, size = int2(24), points = int2(2),
        target = EventAttack.random),
    Invasion(id = 18, year = int2(15), month = 5, months = 24, size = int2(24), points = int2(1),
        target = EventAttack.vaults),
    Invasion(id = 19, year = int2(17), month = 1, months = 24, size = int2(32), points = int2(3),
        target = EventAttack.food),
    Invasion(id = 20, year = int2(18), month = 1, months = 24, size = int2(32), points = int2(2),
        target = EventAttack.best_buildings),
    Invasion(id = 21, year = int2(20), month = 8, months = 18, size = int2(36), points = int2(1, 3),
        target = EventAttack.random)
)

let REFUSALS = fixed_array(
    Refusal(mission = 48, year = 8, month = 9, tag = 1023),
    Refusal(mission = 50, year = 5, month = 1, tag = 1009),
    Refusal(mission = 51, year = 4, month = 6, tag = 1005),
    Refusal(mission = 51, year = 6, month = 1, tag = 1005),
    Refusal(mission = 51, year = 6, month = 2, tag = 4242),
    Refusal(mission = 43, year = 5, month = 9, tag = 2010),
    Refusal(mission = 36, year = 52, month = 4, tag = 54)
)

let LINKS = fixed_array(
    Link(mission = 15, year = 2, month = 3, id = 30, cause = 13),
    Link(mission = 16, year = 10, month = 6, id = 16, cause = 18),
    Link(mission = 18, year = 7, month = 1, id = 29, cause = 27),
    Link(mission = 18, year = 9, month = 0, id = 35, cause = 30),
    Link(mission = 34, year = 4, month = 1, id = 4, cause = 1),
    Link(mission = 34, year = 7, month = 2, id = 12, cause = 9),
    Link(mission = 34, year = 13, month = 5, id = 27, cause = 25),
    Link(mission = 41, year = 5, month = 2, id = 11, cause = 12),
    Link(mission = 45, year = 1, month = 3, id = 4, cause = 11),
    Link(mission = 45, year = 8, month = 6, id = 39, cause = 37),
    Link(mission = 45, year = 13, month = 6, id = 29, cause = 28),
    Link(mission = 24, year = 4, month = 10, id = 7, cause = 4),
    Link(mission = 24, year = 11, month = 4, id = 21, cause = 18),
    Link(mission = 25, year = 11, month = 2, id = 19, cause = 15),
    Link(mission = 27, year = 2, month = 10, id = 3, cause = 2),
    Link(mission = 27, year = 5, month = 7, id = 22, cause = 21),
    Link(mission = 27, year = 7, month = 4, id = 34, cause = 33),
    Link(mission = 27, year = 8, month = 3, id = 64, cause = 63),
    Link(mission = 27, year = 9, month = 1, id = 76, cause = 74),
    Link(mission = 28, year = 1, month = 2, id = 18, cause = 17),
    Link(mission = 28, year = 2, month = 0, id = 5, cause = 3),
    Link(mission = 32, year = 2, month = 1, id = 4, cause = 3),
    Link(mission = 32, year = 5, month = 3, id = 10, cause = 8),
    Link(mission = 32, year = 6, month = 0, id = 13, cause = 12),
    Link(mission = 32, year = 6, month = 11, id = 18, cause = 17),
    Link(mission = 23, year = 6, month = 1, id = 19, cause = 10),
    Link(mission = 23, year = 9, month = 2, id = 38, cause = 37),
    Link(mission = 23, year = 10, month = 4, id = 40, cause = 39),
    Link(mission = 23, year = 12, month = 1, id = 47, cause = 46),
    Link(mission = 23, year = 14, month = 6, id = 51, cause = 50)
)

struct CityCounts {
    attacks : int
    messages : int
    warships : int
    events : int
}

function count_city() : CityCounts {
    return CityCounts(attacks = test_last_invasion_seq(), messages = city_message_count(),
        warships = test_count_enemy_warships(), events = test_events_count())
}

struct MonthReport {
    attacked : array<int>
    warned : array<int>
    warships : int
    events : int
    attacks : int
}

function add_attack(var month : MonthReport; invader : EventInvader; points : int2; warships : int) {
    month.attacks++
    month.attacked.push(int(invader))
    month.warships += points.x >= FIRST_SEA_POINT ? warships : 0
}

function add_warning(var month : MonthReport; invader : EventInvader; date, attack, now : int) {
    let left = attack - now
    if (now == date || (now > date && (left == 24 || left == 12 || left == 6 || left == 1))) {
        month.warned.push(int(invader))
    }
}

function describe(var month : MonthReport) : string {
    sort(month.attacked)
    sort(month.warned)
    let invaders = "attacked by {month.attacked}, warned of {month.warned}"
    return "{invaders}, attacks {month.attacks}, warships {month.warships}, events {month.events}"
}

function count_month(before : CityCounts) : MonthReport {
    let now = count_city()
    var month <- MonthReport(attacks = now.attacks - before.attacks, warships = now.warships - before.warships,
        events = now.events - before.events)
    for (i in range(before.messages, now.messages)) {
        for (message in MESSAGES) {
            if (city_message_eventmsg_title_id(i) != int(message.title)) {
                continue
            }
            if (city_message_eventmsg_body_id(i) == int(message.attacked)) {
                month.attacked.push(int(message.invader))
            } else {
                month.warned.push(int(message.invader))
            }
        }
    }
    return <- month
}

function check_attack_line(points : int2; seq_before : int; what : string; line : block<(point : int) : string>) {
    var found = false
    for (seq in range(seq_before + 1, test_last_invasion_seq() + 1)) {
        for (point in range(points.x, max(points.y, points.x + 1))) {
            found ||= test_find_inlog("{invoke(line, point)} seq={seq}")
        }
    }
    check(found, "{what} comes with its size from its point")
}

function start_month(now : int) {
    test_simtime_set(now / 12, now % 12)
    test_clear_enemy_formations()
}

function date(raid : Raid) : int {
    return raid.year * 12 + raid.month
}

function attack(raid : Raid) : int {
    return raid.date() + raid.months
}

function check_raid(raid : Raid; seq_before : int; when : string) {
    let what = "{when}: raid {raid.id}"
    let warships = raid.points.x >= FIRST_SEA_POINT ? raid.warships : 0
    check_attack_line(raid.points, seq_before, what) $(point) {
        return "id={raid.id} enemy={int(raid.enemy)} size={raid.size} location={point} warships={warships}"
    }
    if (raid.size > 0) {
        check_equal(test_invasion_target(raid.id), int(raid.target), "the target of {what}")
    }
}

function run_raids(name : string; id : int; raids : Raid[]) {
    game_load_mission(id, 1)
    var last = 0
    for (raid in raids) {
        last = max(last, raid.attack())
    }
    for (now in range(last + 1)) {
        let when = "{name} year {now / 12} month {now % 12}"
        start_month(now)
        for (refusal in REFUSALS) {
            if (refusal.mission == id && refusal.year * 12 + refusal.month == now) {
                test_mission_request_cleared(refusal.tag, 0, 0)
            }
        }
        var want : MonthReport
        var events_counted = test_mission_events_due(id, now / 12, now % 12) == 0
        for (raid in raids) {
            if (raid.attack() == now) {
                want.add_attack(raid.invader, raid.points, raid.warships)
                want.events += raid.chained
                events_counted &&= raid.chained != UNCOUNTED
            } elif (raid.attack() > now) {
                want.add_warning(raid.invader, raid.date(), raid.attack(), now)
            }
        }
        let before = count_city()
        test_mission_advance_month(now / 12, now % 12)
        var got <- count_month(before)
        if (!events_counted) {
            want.events = got.events
        }
        if (!check_equal(describe(got), describe(want), when)) {
            return
        }
        for (raid in raids) {
            if (raid.attack() == now) {
                check_raid(raid, before.attacks, when)
            }
        }
    }
}

struct Run {
    invasion : Invasion = Invasion()
    event : int
    date : int
}

function start_run(invasion : Invasion; event, since, months_in_year : int; when : string) : Run {
    let first = since + invasion.year.x * months_in_year
    let last = since + max(invasion.year.x, invasion.year.y) * months_in_year
    let date = test_event_date(event)
    let in_range = date >= first && date <= last && (date - first) % months_in_year == 0
    check(in_range, "{when}: invasion {invasion.id} in the month {date}, from {first} to {last}")
    return Run(invasion = invasion, event = event, date = date)
}

function start_linked_run(invasion : Invasion; event, now : int; when : string) : Run {
    return start_run(invasion, event, now, 1, when)
}

function start_calendar_run(invasion : Invasion; event, now : int; when : string) : Run {
    return start_run(invasion, event, now - now % 12 + invasion.month, 12, when)
}

function find_invasion(invasions : Invasion[]; id : int) : int {
    for (invasion, i in invasions, count()) {
        if (invasion.id == id) {
            return i
        }
    }
    return -1
}

function linked_event(cause : int) : int {
    var id = test_events_count() - 1
    while (id >= 0 && test_event_parent(id) != cause) {
        id--
    }
    return id
}

function check_invasion(run : Run; seq_before : int; when : string) {
    let what = "{when}: invasion {run.invasion.id}"
    let size = test_invasion_event_amount(run.event)
    let sizes = run.invasion.size
    check(size >= sizes.x && size <= max(sizes.x, sizes.y), "{what} with {size} men, {sizes}")
    check_attack_line(run.invasion.points, seq_before, what) $(point) {
        return "attack event={run.event} invader={int(run.invasion.invader)} size={size} route={point}"
    }
    if (size > 0) {
        check_equal(test_invasion_target(run.event), int(run.invasion.target), "the target of {what}")
    }
}

function run_invasions(name : string; id : int; invasions : Invasion[]) {
    game_load_mission(id, 1)
    var runs : array<Run>
    for (invasion in invasions) {
        if (invasion.month != ONLY_LINKED) {
            runs.push(start_calendar_run(invasion, invasion.id, 0, name))
        }
    }
    var attacked : table<int>
    var now = 0
    while (now < MOST_MONTHS && length(attacked) < length(invasions)) {
        let when = "{name} year {now / 12} month {now % 12}"
        start_month(now)
        let before = count_city()
        var want : MonthReport
        for (link in LINKS) {
            if (link.mission == id && link.year * 12 + link.month == now) {
                let event = test_event_chain(link.id, link.cause)
                runs.push(start_linked_run(invasions[find_invasion(invasions, link.id)], event, now, when))
                want.events++
            }
        }
        test_process_invasions()
        var i = 0
        while (i < length(runs)) {
            let run = runs[i]
            let attack = run.date + run.invasion.months
            if (now == attack) {
                attacked.insert(run.invasion.id)
                want.add_attack(run.invasion.invader, run.invasion.points, run.invasion.warships)
                check_invasion(run, before.attacks, when)
                want.events += run.invasion.ok >= 0 ? 1 : 0
                let next = find_invasion(invasions, run.invasion.ok)
                if (next >= 0) {
                    runs.push(start_linked_run(invasions[next], linked_event(run.event), now, when))
                }
            } elif (now < attack) {
                want.add_warning(run.invasion.invader, run.date, attack, now)
            } elif (test_event_date(run.event) != run.date) {
                runs[i] = start_calendar_run(run.invasion, run.event, now, when)
            }
            i++
        }
        var got <- count_month(before)
        if (!check_equal(describe(got), describe(want), when)) {
            return
        }
        now++
    }
    check_equal(length(attacked), length(invasions), "the invasions of {name} that attacked")
}

[export]
function run_test() {
    run_raids("migdol", 46, MIGDOL)
    run_raids("tanis", 47, TANIS)
    run_raids("alexandria", 48, ALEXANDRIA)
    run_raids("maritis", 50, MARITIS)
    run_raids("alexandria3", 51, ALEXANDRIA3)
    run_raids("timna", 5, TIMNA)
    run_raids("behdet", 6, BEHDET)
    run_raids("abydos", 7, ABYDOS)
    run_raids("selima", 8, SELIMA)
    run_invasions("serabit", 11, SERABIT)
    run_invasions("meidum", 12, MEIDUM)
    run_invasions("north_dahshur", 15, NORTH_DAHSHUR)
    run_invasions("iunet", 16, IUNET)
    run_invasions("rostja", 18, ROSTJA)
    run_invasions("bahariya", 19, BAHARIYA)
    run_invasions("dunqul", 21, DUNQUL)
    run_invasions("sawu", 29, SAWU)
    run_invasions("heh", 30, HEH)
    run_invasions("byblos", 34, BYBLOS)
    run_invasions("sumur", 41, SUMUR)
    run_invasions("qadesh", 42, QADESH)
    run_raids("abu_simbel", 43, ABU_SIMBEL)
    run_invasions("pi_yer", 45, PI_YER)
    run_raids("actium", 52, ACTIUM)
    run_raids("rowarty", 36, ROWARTY)
    run_invasions("waset", 24, WASET)
    run_invasions("kebet", 25, KEBET)
    run_invasions("itjtawy", 27, ITJTAWY)
    run_invasions("iken", 28, IKEN)
    run_invasions("khmun", 32, KHMUN)
    run_invasions("thinis", 23, THINIS)
    run_invasions("buhen", 13, BUHEN)
}
