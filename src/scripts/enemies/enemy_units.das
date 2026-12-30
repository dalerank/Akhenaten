module enemy_units

require ../figures/service_walker.das public
require ../figures/figure_config.das public

let archer_quotes = fixed_array("shooting", "marching", "waiting", "leaving", "city_will_fall", "arrows_ready", "for_glory")
let spearman_quotes = fixed_array("shooting", "marching", "waiting", "leaving", "city_will_fall", "spears_ready", "for_glory")
let chariot_quotes = fixed_array("attacking", "marching", "waiting", "leaving", "city_will_fall", "no_match", "for_glory")
let sword_quotes = fixed_array("attacking", "marching", "waiting", "leaving")
let transport_quotes = fixed_array("created", "sailing", "disembarking", "idle")
let warship_quotes = fixed_array("created", "idle", "pursuing", "attacking")
let city_quotes = fixed_array("no_army", "no_food", "disease", "need_workers", "gods_angry", "city_is_bad",
    "low_entertainment", "city_is_good", "city_is_amazing", "for_glory")

let archer_taunts = fixed_array("enemy_archer_city_will_fall", "enemy_archer_arrows_ready", "enemy_archer_for_glory")
let spearman_taunts = fixed_array("enemy_spearman_city_will_fall", "enemy_spearman_spears_ready", "enemy_spearman_for_glory")
let chariot_taunts = fixed_array("enemy_chariot_city_will_fall", "enemy_chariot_no_match", "enemy_chariot_for_glory")

function enemy_config(var p : auto) {
    p {
        overlay = Overlay.enemies
        category = FigureCategory.hostile
        terrain_usage = TerrainUsage.any
        is_enemy = true
    }
}

function enemy_archer_config(var p : auto) {
    p.enemy_config()
    p {
        sounds.add_quotes("enemy_archer", archer_quotes)

        missile_type = FigureType.spear
        attack_distance = 5
    }
}

function enemy_spearman_config(var p : auto) {
    p.enemy_config()
    p {
        sounds.add_quotes("enemy_spearman", spearman_quotes)

        missile_type = FigureType.spear
        attack_distance = 3
    }
}

function enemy_sword_config(var p : auto) {
    p.enemy_config()
    p {
        sounds.add_quotes("enemy_sword", sword_quotes)
        sounds.add_quotes("enemy_sword", city_quotes)
    }
}

function enemy_chariot_config(var p : auto) {
    p.enemy_config()
    p {
        animations {
            Anim cart { pack = Pack.spr_main; id = 113 }
        }

        sounds.add_quotes("enemy_chariot", chariot_quotes)
    }
}

function enemy_transport_config(var p : auto) {
    p.enemy_config()
    p {
        animations {
            Anim bubbles { pack = Pack.spr_ambient; id = 11; max_frames = 23; loop = false }
        }

        sounds.add_quotes("enemy_transport", transport_quotes)
        sounds.add_quotes("enemy_transport", city_quotes)
    }
}

function enemy_warship_config(var p : auto) {
    p.enemy_config()
    p {
        animations {
            Anim bubbles { pack = Pack.spr_ambient; id = 11; max_frames = 23; loop = false }
        }

        sounds.add_quotes("enemy_warship", warship_quotes)
        sounds.add_quotes("enemy_warship", city_quotes)
    }
}

function pick_taunt(taunts : string[]) : string {
    return taunts[crt_random(length(taunts))]
}

function half_the_time() : bool {
    return crt_random(2) == 0
}

function enemy_city_phrase(prefix, idle : string) : string {
    var keys : array<string>
    let sentiment = city().sentiment
    keys.add_if(no_army(), "{prefix}_no_army")
    keys.add_if(mood_is(LowMoodReason.no_food), "{prefix}_no_food")
    keys.add_if(city().health < 30, "{prefix}_disease")
    keys.add_if(need_workers(), "{prefix}_need_workers")
    keys.add_if(gods_are_angry(), "{prefix}_gods_angry")
    keys.add_if(low_reputation(), "{prefix}_city_is_bad")
    keys.add_if(low_entertainment(), "{prefix}_low_entertainment")
    if (sentiment > 90) {
        keys.push("{prefix}_city_is_amazing")
    } elif (sentiment > 50) {
        keys.push("{prefix}_city_is_good")
    }
    keys.push("{prefix}_for_glory")
    keys.push("{prefix}_{idle}")
    return keys.pick("")
}

struct EnemyArcher : ServiceWalker {
    function phrase_key() : string {
        let action = int(f.action_state)
        if (action == int(ActionEnemyArcher.attacking)) {
            return "enemy_archer_arrows_ready"
        } elif (action == int(ActionEnemyArcher.marching)) {
            return "enemy_archer_marching"
        } elif (action == int(ActionEnemyArcher.leaving)) {
            return "enemy_archer_leaving"
        } elif (action == int(ActionEnemyArcher.initial) && int(f.attack_image_offset) != 0) {
            return "enemy_archer_shooting"
        } elif (action == int(ActionEnemyArcher.initial) || action == int(ActionEnemyArcher.waiting)) {
            return "enemy_archer_waiting"
        }
        return pick_taunt(archer_taunts)
    }
}

struct EnemySpearman : ServiceWalker {
    function phrase_key() : string {
        let action = int(f.action_state)
        if (action == int(ActionEnemySpearman.shoot_missile)) {
            return "enemy_spearman_shooting"
        } elif (action == int(ActionEnemySpearman.reload)) {
            return "enemy_spearman_spears_ready"
        } elif (action == int(ActionEnemySpearman.marching)) {
            return "enemy_spearman_marching"
        } elif (action == int(ActionEnemySpearman.leaving)) {
            return "enemy_spearman_leaving"
        } elif (action == int(ActionEnemySpearman.initial) || action == int(ActionEnemySpearman.waiting)) {
            return "enemy_spearman_waiting"
        }
        return pick_taunt(spearman_taunts)
    }
}

struct EnemySwordsman : ServiceWalker {
    function phrase_key() : string {
        let action = int(f.action_state)
        if (action == int(ActionEnemyFastSword.attack)) {
            return "enemy_sword_attacking"
        } elif (action == int(ActionEnemyFastSword.leaving)) {
            return "enemy_sword_leaving"
        } elif (action == int(ActionEnemyFastSword.marching) && half_the_time()) {
            return "enemy_sword_marching"
        }
        return enemy_city_phrase("enemy_sword", "waiting")
    }
}

struct EnemyChariot : ServiceWalker {
    function phrase_key() : string {
        let action = int(f.action_state)
        if (action == int(ActionEnemyFastSword.attack)) {
            return "enemy_chariot_attacking"
        } elif (action == int(ActionEnemyFastSword.marching)) {
            return "enemy_chariot_marching"
        } elif (action == int(ActionEnemyFastSword.leaving)) {
            return "enemy_chariot_leaving"
        } elif (action == int(ActionEnemyFastSword.initial) || action == int(ActionEnemyFastSword.waiting)) {
            return "enemy_chariot_waiting"
        }
        return pick_taunt(chariot_taunts)
    }
}

struct EnemyTransport : ServiceWalker {
    function phrase_key() : string {
        let action = int(f.action_state)
        if (action == int(ActionEnemyTransport.going_to_landing) && half_the_time()) {
            return "enemy_transport_sailing"
        } elif (action == int(ActionEnemyTransport.waiting)) {
            return "enemy_transport_created"
        } elif (action == int(ActionEnemyTransport.leaving)) {
            return "enemy_transport_disembarking"
        }
        return enemy_city_phrase("enemy_transport", "idle")
    }
}

struct EnemyWarship : ServiceWalker {
    function phrase_key() : string {
        let action = int(f.action_state)
        if (action == int(ActionEnemyWarship.ramming) || action == int(ActionEnemyWarship.attacking)) {
            return "enemy_warship_attacking"
        } elif (action == int(ActionEnemyWarship.patrolling) && half_the_time()) {
            return "enemy_warship_pursuing"
        } elif (action == int(ActionEnemyWarship.waiting)) {
            return "enemy_warship_created"
        } elif (action == int(ActionEnemyWarship.leaving)) {
            return "enemy_warship_idle"
        }
        return enemy_city_phrase("enemy_warship", "idle")
    }
}
