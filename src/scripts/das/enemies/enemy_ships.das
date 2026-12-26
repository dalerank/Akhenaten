module enemy_ships

require enemy_units

function add_speed_cycle(var rules : enemy_warship_rules_t; ticks : array<int>) {
    var cycle & = unsafe(rules.speed_cycles.add())
    cycle.ticks.add_steps(ticks)
}

function add_ram_divisors(var rules : enemy_warship_rules_t; own : array<int>) {
    var row & = unsafe(rules.ram_divisors.add())
    for (divisor in own) {
        row.own.push(uint8(divisor))
    }
}

[config_table]
function enemy_transport_rules(var rules : enemy_transport_rules_t) {
    with (rules) {
        soldiers_per_ship = int16(16)
        launch_first_wait = int16(10)
        launch_wait_step = int16(40)
        landing_wait = int16(50)
        evade_wait = int16(100)
        evade_ticks = int16(75)
        evade_range = int16(18)
        damaged_percent = int16(15)
        reroute_ticks = int16(99)
        sinking_ticks = int16(32)
        escape_distance = int16(10)
    }
}

[config_table]
function enemy_warship_rules(var rules : enemy_warship_rules_t) {
    with (rules) {
        launch_first_wait = int16(10)
        launch_wait_step = int16(25)
        reroute_ticks = int16(99)
        damaged_percent = int16(15)
        sinking_ticks = int16(32)
        stay_months = int16(4)
        attack_ticks = int16(50)
        patrol_base_ticks = int16(75)
        patrol_random_ticks = int16(30)
        docked_target_reduction = int16(20)
        ram_cooldown = int16(15)
        evade_ticks = int16(75)
        evade_range = int16(18)
        escape_distance = int16(10)
        shoot_ticks = int16(100)
        fast_ram_percent = int16(20)
        slow_speed_percent = int16(40)
        full_speed_max = int16(18)
        mode_change_ticks = int16(200)
        score_land_enemy = int16(17)
        score_boat = int16(5)
        score_transport = int16(10)
        score_loaded_transport = int16(25)
        score_warship = int16(15)
    }
    rules.add_speed_cycle([0])
    rules.add_speed_cycle([0, 0, 0, 1])
    rules.add_speed_cycle([0, 0, 1])
    rules.add_speed_cycle([1, 0])
    rules.add_speed_cycle([1, 1, 0])
    rules.add_speed_cycle([1, 1, 1, 0])
    rules.add_speed_cycle([1])
    rules.add_speed_cycle([1, 1, 1, 2])
    rules.add_speed_cycle([1, 1, 2])
    rules.add_speed_cycle([1, 2])
    rules.add_speed_cycle([2, 2, 1])
    rules.add_speed_cycle([2, 2, 2, 1])
    rules.add_speed_cycle([2])
    rules.add_speed_cycle([2, 2, 2, 3])
    rules.add_speed_cycle([2, 2, 3])
    rules.add_speed_cycle([3, 2])
    rules.add_speed_cycle([3, 3, 2])
    rules.add_speed_cycle([3, 3, 3, 2])
    rules.add_speed_cycle([3])
    rules.add_ram_divisors([5, 3, 1, 2, 4, 2, 1, 3])
    rules.add_ram_divisors([3, 5, 3, 1, 2, 4, 2, 1])
    rules.add_ram_divisors([1, 3, 5, 3, 1, 2, 4, 2])
    rules.add_ram_divisors([2, 1, 3, 5, 3, 1, 2, 4])
    rules.add_ram_divisors([4, 2, 1, 3, 5, 3, 1, 2])
    rules.add_ram_divisors([2, 4, 2, 1, 3, 5, 3, 1])
    rules.add_ram_divisors([1, 2, 4, 2, 1, 3, 4, 3])
    rules.add_ram_divisors([3, 1, 2, 4, 3, 1, 3, 5])
}

[figure(type=enemy_transport)]
struct EnemyTransportGeneric : EnemyTransport {
    function config(var p : figure_enemy_transport_generic_static_params) {
        p.enemy_transport_config()
        with (p) {
            animations.swim = Anim(pack = Pack.enemy_hittite, id = 7, max_frames = 4)
            animations.death = Anim(pack = Pack.enemy_hittite, id = 8, max_frames = 11, duration = 3, loop = false)
            animations.idle = Anim(pack = Pack.enemy_hittite, id = 9, max_frames = 1)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 100
            missile_defense_value = int8(3)
            move_cycle.add_steps([1])
        }
    }
}

[figure(type=enemy_warship)]
struct EnemyWarshipGeneric : EnemyWarship {
    function config(var p : figure_enemy_warship_generic_static_params) {
        p.enemy_warship_config()
        with (p) {
            animations.swim = Anim(pack = Pack.enemy_hittite, id = 10, max_frames = 4)
            animations.death = Anim(pack = Pack.enemy_hittite, id = 11, max_frames = 11, duration = 3, loop = false)
            animations.idle = Anim(pack = Pack.enemy_hittite, id = 12, max_frames = 1)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 100
            hit_points = uint16(100)
            attack_value = 0
            missile_defense_value = int8(5)
            missile_attack_value = int8(5)
            missile_delay = int16(35)
            missile_range = int8(8)
            speed = uint8(6)
            ship_steps = uint8(3)
            ship_moves = uint16(750)
        }
    }
}
