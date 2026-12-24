log_info("akhenaten: figures info started")

import figure.prototype
import figure.figure_params
import figure.phrase
import figure.phrase_speech
import figure.bubbles
import figure.enemy_chariot
import figure.enemy_archer
import figure.enemy_fast_sword
import figure.enemy_spearman
import figure.enemy_transport
import figure.enemy_warship
import figure.flotsam
import figure.frog

figure_ostrich {
	herd_size : 7
	animations {
		_pack { pack:PACK_SPR_MAIN }
		walk { id:156, max_frames:12 }
		death { id:157, max_frames:8, duration:3, loop:false }
		attack { id:158, max_frames:7 }
		eating { id:159, max_frames:8 }
		idle { id:160, max_frames:8 }
		big_image { pack:PACK_UNLOADED, id:25, offset:FIGURE_OSTRICH }
	}

	category: figure_category_animal
	max_damage: 100
	terrain_usage : TERRAIN_USAGE_ANIMAL
	speed_mult: 1
}

figure_hyena {
	herd_size : 7
	animations {
		_pack { pack:PACK_SPR_MAIN }
		walk { id:161, max_frames:12 }
		attack { id:162, max_frames:6 }
		death { id:163, max_frames:8, duration:3, loop:false }
		idle { id:164, max_frames:6 }
		eating { id:165, max_frames:6 } // OG HYENA_REST
		big_image { pack:PACK_UNLOADED, id:25, offset:FIGURE_HYENA }
	}

	category: figure_category_hostile
	max_damage: 100
	attack_value: 6
	missile_defense_value: 0
	terrain_usage : TERRAIN_USAGE_ANIMAL
	speed_mult: 1
	// wild_predators hyena + climate desert_predator_0 hunt.
	rest_base_ticks: 150
	rest_random_ticks: 100
	no_tile_wait_ticks: 100
	dying_ticks: 500
	hunt_delay: 16
	hunt_radius: 10
	chase_ticks_per_ring: 18
	prowl_speed_factor: 2
	forbidden_prey: [
		FIGURE_FISHING_BOAT, FIGURE_TRADE_SHIP, FIGURE_FERRY_BOAT,
		FIGURE_TRANSPORT_SHIP, FIGURE_WARSHIP, FIGURE_SHIPWRECK,
		FIGURE_ENEMY_TRANSPORT, FIGURE_ENEMY_WARSHIP,
		FIGURE_ENEMY_EGYPTIAN_TRANSPORT_SHIP, FIGURE_ENEMY_EGYPTIAN_WARSHIP
	]
}

figure_asp {
	// OG scenario_climate.c CENTRAL_PREDATOR_1: max_figures 6
	herd_size : 6
	animations {
		walk { pack:PACK_EXPANSION_SPR, id:0, max_frames:12 } // OG IMAGE_GROUP_FIGURE_ASP
		attack { pack:PACK_EXPANSION_SPR, id:1, max_frames:6 } // OG IMAGE_GROUP_FIGURE_ASP_ATTACK
		death { pack:PACK_EXPANSION_SPR, id:3, max_frames:6, loop:false } // OG IMAGE_GROUP_FIGURE_ASP_DEATH
		idle { pack:PACK_EXPANSION_SPR, id:4, max_frames:6 } // OG IMAGE_GROUP_FIGURE_ASP_REST
		choose { pack:PACK_EXPANSION_SPR, id:0, max_frames:1 }
		return { pack:PACK_EXPANSION_SPR, id:0, max_frames:1 }
		look { pack:PACK_EXPANSION_SPR, id:4, max_frames:1 }
		spawned { pack:PACK_EXPANSION_SPR, id:0, max_frames:8 }
		big_image { pack:PACK_EXPANSION, id:1, offset:4 }
	}

	// OG Figure_model row 102: category 7 (predator), hit points 10, attack 5, armor 0, speed 7
	category: figure_category_hostile
	is_predator: true
	max_damage: 10
	attack_value: 5
	defense_value: 0
	missile_defense_value: 0
	terrain_usage: TERRAIN_USAGE_ANIMAL
	speed_mult: 1
	// OG figure_movement_move_ticks walk ticks per call, cycled: speed 7 and PROWL speed 14
	move_cycle: [1, 1, 1, 2]
	prowl_cycle: [2, 2, 3]

	reset_frame_on_walk: true
	death_has_directions: false

	rest_base_ticks: 50
	rest_random_ticks: 100
	arrival_rest_base_ticks: 0
	no_tile_wait_ticks: 0
	no_tile_wait_random_ticks: 100
	dying_ticks: 500
	chase_ticks_per_ring: 18
	// OG climate record: hunt_delay, hunt_radius
	hunt_delay: 30
	hunt_radius: 6
	forbidden_prey: [
		FIGURE_FISHING_BOAT, FIGURE_TRADE_SHIP, FIGURE_FERRY_BOAT,
		FIGURE_TRANSPORT_SHIP, FIGURE_WARSHIP, FIGURE_SHIPWRECK,
		FIGURE_ENEMY_TRANSPORT, FIGURE_ENEMY_WARSHIP,
		FIGURE_ENEMY_EGYPTIAN_TRANSPORT_SHIP, FIGURE_ENEMY_EGYPTIAN_WARSHIP
	]
	// OG effect.c figure_binds group 3: variant 2 (attack), variant 3 (death)

	// OG herds.c update_predators with the climate record: spawn_delay 16, move_delay 30, roam_radius 2
	herd_spawn_delay: 16
	herd_move_delay: 30
	herd_roam_radius: 2
	herd_spawn_only_when_present: false
	// OG animals_wild.c: HERD_SPAWN_WAIT_RANGE 25, PREDATOR_SPAWN_WAIT_FACTOR 4; herds.h HERD_SPAWNED_WAIT_TICKS 10
	herd_spawn_wait_range: 25
	herd_spawn_wait_factor: 4
	herd_new_animal_wait: 10
	herd_allowed_terrain: []
	herd_blocked_terrain: [
		TERRAIN_ROCK, TERRAIN_GARDEN, TERRAIN_RUBBLE, TERRAIN_WALL, TERRAIN_GATEHOUSE, TERRAIN_DIKE,
		TERRAIN_ORE, TERRAIN_UNK_02, TERRAIN_ROCK_NEAR_MONUMENT
	]
	herd_special_terrain: [
		TERRAIN_TREE, TERRAIN_ROCK, TERRAIN_WATER, TERRAIN_SHRUB, TERRAIN_GARDEN, TERRAIN_ROAD,
		TERRAIN_ELEVATION, TERRAIN_RUBBLE, TERRAIN_FLOODPLAIN, TERRAIN_MARSHLAND, TERRAIN_ORE,
		TERRAIN_UNK_02, TERRAIN_DUNE, TERRAIN_DEEPWATER, TERRAIN_ROCK_NEAR_MONUMENT
	]

	// Seth curse raid (gameplay_seth_asp_raid), not in OG
	raid_hunt_distance: 40
	raid_chase_speed_mult: 2
	raid_non_targets: [
		FIGURE_ASP, FIGURE_SCORPION, FIGURE_LION, FIGURE_HYENA, FIGURE_HIPPO, FIGURE_CROCODILE,
		FIGURE_ANTELOPE, FIGURE_OSTRICH, FIGURE_FROG, FIGURE_LOCUST, FIGURE_BIRDS, FIGURE_EXPLOSION,
		FIGURE_STANDARD_BEARER, FIGURE_TRADE_SHIP, FIGURE_FISHING_BOAT, FIGURE_MAP_FLAG, FIGURE_FLOTSAM,
		FIGURE_BUBBLES, FIGURE_SHIPWRECK, FIGURE_INDIGENOUS_NATIVE, FIGURE_TOWER_SENTRY, FIGURE_NATIVE_TRADER,
		FIGURE_ARROW, FIGURE_JAVELIN, FIGURE_BOLT, FIGURE_BALLISTA, FIGURE_CREATURE
	]
}

figure_lion {
	herd_size : 4
	animations {
		walk { pack:PACK_EXPANSION_SPR, id:5, max_frames:11 }
		attack { pack:PACK_EXPANSION_SPR, id:6, max_frames:11 }
		death { pack:PACK_EXPANSION_SPR, id:7, max_frames:6, loop:false }
		rest { pack:PACK_EXPANSION_SPR, id:8, max_frames:10 }
		idle { pack:PACK_EXPANSION_SPR, id:9, max_frames:4, duration:2 }
		choose { pack:PACK_EXPANSION_SPR, id:5, max_frames:1 }
		arrival_idle { pack:PACK_EXPANSION_SPR, id:9, max_frames:4 }
		big_image { pack:PACK_EXPANSION, id:1, offset:5 }
	}

	category: figure_category_hostile
	is_predator: true
	max_damage: 12
	attack_value: 10
	defense_value: 0
	missile_defense_value: 0
	terrain_usage: TERRAIN_USAGE_ANIMAL
	speed_mult: 1
	move_cycle: [1, 1, 1, 2]
	prowl_cycle: [2, 2, 3]

	reset_frame_on_walk: false
	death_has_directions: true

	rest_base_ticks: 150
	rest_random_ticks: 200
	arrival_rest_base_ticks: 150
	no_tile_wait_ticks: 200
	no_tile_wait_random_ticks: 0
	dying_ticks: 500
	chase_ticks_per_ring: 18
	hunt_delay: 18
	hunt_radius: 14
	forbidden_prey: [
		FIGURE_FISHING_BOAT, FIGURE_TRADE_SHIP, FIGURE_FERRY_BOAT,
		FIGURE_TRANSPORT_SHIP, FIGURE_WARSHIP, FIGURE_SHIPWRECK,
		FIGURE_ENEMY_TRANSPORT, FIGURE_ENEMY_WARSHIP,
		FIGURE_ENEMY_EGYPTIAN_TRANSPORT_SHIP, FIGURE_ENEMY_EGYPTIAN_WARSHIP
	]

	herd_spawn_delay: 12
	herd_move_delay: 18
	herd_roam_radius: 10
	herd_spawn_only_when_present: true
	herd_spawn_wait_range: 25
	herd_spawn_wait_factor: 4
	herd_new_animal_wait: 10
	herd_allowed_terrain: []
	herd_blocked_terrain: [
		TERRAIN_ROCK, TERRAIN_GARDEN, TERRAIN_RUBBLE, TERRAIN_WALL, TERRAIN_GATEHOUSE, TERRAIN_DIKE,
		TERRAIN_ORE, TERRAIN_UNK_02, TERRAIN_ROCK_NEAR_MONUMENT
	]
	herd_special_terrain: [
		TERRAIN_TREE, TERRAIN_ROCK, TERRAIN_WATER, TERRAIN_SHRUB, TERRAIN_GARDEN, TERRAIN_ROAD,
		TERRAIN_ELEVATION, TERRAIN_RUBBLE, TERRAIN_FLOODPLAIN, TERRAIN_MARSHLAND, TERRAIN_ORE,
		TERRAIN_UNK_02, TERRAIN_DUNE, TERRAIN_DEEPWATER, TERRAIN_ROCK_NEAR_MONUMENT
	]

	raid_hunt_distance: 40
	raid_chase_speed_mult: 2
	raid_non_targets: [
		FIGURE_ASP, FIGURE_SCORPION, FIGURE_LION, FIGURE_HYENA, FIGURE_HIPPO, FIGURE_CROCODILE,
		FIGURE_ANTELOPE, FIGURE_OSTRICH, FIGURE_FROG, FIGURE_LOCUST, FIGURE_BIRDS, FIGURE_EXPLOSION,
		FIGURE_STANDARD_BEARER, FIGURE_TRADE_SHIP, FIGURE_FISHING_BOAT, FIGURE_MAP_FLAG, FIGURE_FLOTSAM,
		FIGURE_BUBBLES, FIGURE_SHIPWRECK, FIGURE_INDIGENOUS_NATIVE, FIGURE_TOWER_SENTRY, FIGURE_NATIVE_TRADER,
		FIGURE_ARROW, FIGURE_JAVELIN, FIGURE_BOLT, FIGURE_BALLISTA, FIGURE_CREATURE
	]
}

figure_scorpion {
	herd_size : 2
	animations {
		walk { pack:PACK_EXPANSION_SPR, id:10, max_frames:12 }
		attack { pack:PACK_EXPANSION_SPR, id:11, max_frames:6 }
		death { pack:PACK_EXPANSION_SPR, id:13, max_frames:6, loop:false }
		idle { pack:PACK_EXPANSION_SPR, id:14, max_frames:6 }
		choose { pack:PACK_EXPANSION_SPR, id:10, max_frames:1 }
		return { pack:PACK_EXPANSION_SPR, id:10, max_frames:1 }
		look { pack:PACK_EXPANSION_SPR, id:14, max_frames:1 }
		spawned { pack:PACK_EXPANSION_SPR, id:10, max_frames:8 }
		big_image { pack:PACK_EXPANSION, id:1, offset:2 }
	}

	category: figure_category_hostile
	is_predator: true
	max_damage: 7
	attack_value: 4
	defense_value: 0
	missile_defense_value: 0
	terrain_usage: TERRAIN_USAGE_ANIMAL
	speed_mult: 1
	move_cycle: [1]
	prowl_cycle: [2]

	reset_frame_on_walk: true
	death_has_directions: false

	rest_base_ticks: 0
	rest_random_ticks: 100
	arrival_rest_base_ticks: 0
	no_tile_wait_ticks: 0
	no_tile_wait_random_ticks: 100
	dying_ticks: 500
	chase_ticks_per_ring: 18
	hunt_delay: 20
	hunt_radius: 6
	forbidden_prey: [
		FIGURE_FISHING_BOAT, FIGURE_TRADE_SHIP, FIGURE_FERRY_BOAT,
		FIGURE_TRANSPORT_SHIP, FIGURE_WARSHIP, FIGURE_SHIPWRECK,
		FIGURE_ENEMY_TRANSPORT, FIGURE_ENEMY_WARSHIP,
		FIGURE_ENEMY_EGYPTIAN_TRANSPORT_SHIP, FIGURE_ENEMY_EGYPTIAN_WARSHIP
	]

	herd_spawn_delay: 20
	herd_move_delay: 20
	herd_roam_radius: 7
	herd_spawn_only_when_present: false
	herd_spawn_wait_range: 25
	herd_spawn_wait_factor: 4
	herd_new_animal_wait: 10
	herd_allowed_terrain: []
	herd_blocked_terrain: [
		TERRAIN_ROCK, TERRAIN_GARDEN, TERRAIN_RUBBLE, TERRAIN_WALL, TERRAIN_GATEHOUSE, TERRAIN_DIKE,
		TERRAIN_ORE, TERRAIN_UNK_02, TERRAIN_ROCK_NEAR_MONUMENT
	]
	herd_special_terrain: [
		TERRAIN_TREE, TERRAIN_ROCK, TERRAIN_WATER, TERRAIN_SHRUB, TERRAIN_GARDEN, TERRAIN_ROAD,
		TERRAIN_ELEVATION, TERRAIN_RUBBLE, TERRAIN_FLOODPLAIN, TERRAIN_MARSHLAND, TERRAIN_ORE,
		TERRAIN_UNK_02, TERRAIN_DUNE, TERRAIN_DEEPWATER, TERRAIN_ROCK_NEAR_MONUMENT
	]

	raid_hunt_distance: 40
	raid_chase_speed_mult: 2
	raid_non_targets: [
		FIGURE_ASP, FIGURE_SCORPION, FIGURE_LION, FIGURE_HYENA, FIGURE_HIPPO, FIGURE_CROCODILE,
		FIGURE_ANTELOPE, FIGURE_OSTRICH, FIGURE_FROG, FIGURE_LOCUST, FIGURE_BIRDS, FIGURE_EXPLOSION,
		FIGURE_STANDARD_BEARER, FIGURE_TRADE_SHIP, FIGURE_FISHING_BOAT, FIGURE_MAP_FLAG, FIGURE_FLOTSAM,
		FIGURE_BUBBLES, FIGURE_SHIPWRECK, FIGURE_INDIGENOUS_NATIVE, FIGURE_TOWER_SENTRY, FIGURE_NATIVE_TRADER,
		FIGURE_ARROW, FIGURE_JAVELIN, FIGURE_BOLT, FIGURE_BALLISTA, FIGURE_CREATURE
	]
}

figure_antelope {
	herd_size : 7
	// OG ANTELOPE…FLEE (SprAmbient 30–35); flee uses run; rest=idle, graze=eating.
	animations {
		_pack { pack:PACK_SPR_AMBIENT }
		walk { id:30, max_frames:12 }
		death { id:31, max_frames:8, duration:3, loop:false }
		attack { id:32, max_frames:7 }
		eating { id:33, max_frames:8 }
		idle { id:34, max_frames:8 }
		run { id:35, max_frames:8 }
		big_image { pack:PACK_UNLOADED, id:25, offset:FIGURE_ANTELOPE }
	}

	category: figure_category_animal
	max_damage: 100
	terrain_usage : TERRAIN_USAGE_ANIMAL
	speed_mult: 1
	scared_ticks: 128
	rest_base_ticks: 150
	rest_random_ticks: 150
	no_tile_wait_ticks: 100
	dying_ticks: 500
	alert_ticks: 20
}

figure_horses = {
	animations : {
		walk : { pack:PACK_SPR_AMBIENT, id:113, max_frames:12 }
	}

	category: figure_category_citizen
	max_damage: 10
	terrain_usage : TERRAIN_USAGE_ANIMAL,
}

figure_birds = {
	herd_size : 7
	// OG IMAGE_GROUP_FIGURE_BIRDS/_DEATH (SprMain 114/115); flock is non-directional (frame>>1).
	animations : {
		walk : { pack:PACK_SPR_MAIN, id:114, max_frames:25, loop:true }
		death : { pack:PACK_SPR_MAIN, id:115, max_frames:25, loop:false }
		big_image : { pack:PACK_UNLOADED, id:25, offset:FIGURE_BIRDS }
	}

	category: figure_category_animal
	max_damage: 100
	terrain_usage : TERRAIN_USAGE_ANIMAL
	speed_mult: 1
	scared_ticks: 128
	rest_base_ticks: 150
	rest_random_ticks: 150
	no_tile_wait_ticks: 100
	dying_ticks: 500
}

figure_crocodile = {
  herd_size : 1
  animations : {
		walk : { pack:PACK_SPR_MAIN, id:23, max_frames:12 }
		death : { pack:PACK_SPR_MAIN, id:24, max_frames:8, duration:3, loop:false }
		bubbles : { pack:PACK_SPR_AMBIENT, id:11, max_frames:23, duration:1, loop:false }
		attack : { pack:PACK_SPR_MAIN, id:25, max_frames:6 }
		swim : { pack:PACK_SPR_MAIN, id:26, max_frames:11 }
		idle : { pack:PACK_SPR_MAIN, id:23, max_frames:1, loop: false }
		swim_idle : { pack:PACK_SPR_MAIN, id:27, max_frames:11 }
		big_image : { pack:PACK_UNLOADED, id:25, offset:FIGURE_CROCODILE }
	}

	category: figure_category_hostile
	max_damage: 200
	attack_value: 7
	terrain_usage : TERRAIN_USAGE_AMPHIBIA
	speed_mult: 1
	// climate_animals northern_predator_0 + animal_rules predator rests.
	rest_base_ticks: 250
	rest_random_ticks: 100
	no_tile_wait_ticks: 100
	dying_ticks: 500
	hunt_delay: 50
	hunt_radius: 2
	chase_ticks_per_ring: 18
	// animal_choices % for GO_TO_WATER vs REST.
	water_chance_idle: 50
	water_chance_in_water: 90
	water_chance_other: 25
	// OG figure_is_boat skip.
	forbidden_prey: [
		FIGURE_FISHING_BOAT, FIGURE_TRADE_SHIP, FIGURE_FERRY_BOAT,
		FIGURE_TRANSPORT_SHIP, FIGURE_WARSHIP, FIGURE_SHIPWRECK,
		FIGURE_ENEMY_TRANSPORT, FIGURE_ENEMY_WARSHIP,
		FIGURE_ENEMY_EGYPTIAN_TRANSPORT_SHIP, FIGURE_ENEMY_EGYPTIAN_WARSHIP
	]
}

figure_hippo = {
  herd_size : 3
  animations : {
		walk : { pack:PACK_SPR_AMBIENT, id:22, max_frames:12 }
		idle : { pack:PACK_SPR_AMBIENT, id:22, max_frames:1 }
		death : { pack:PACK_SPR_AMBIENT, id:23, max_frames:8, duration:3, loop:false }
		attack : { pack:PACK_SPR_AMBIENT, id:24, max_frames:7 }
		swim : { pack:PACK_SPR_AMBIENT, id:25, max_frames:12 }
		swim_animate : { pack:PACK_SPR_AMBIENT, id:26, max_frames:12 }
		swim_idle : { pack:PACK_SPR_AMBIENT, id:27, max_frames:12 }
		eating : { pack:PACK_SPR_AMBIENT, id:28, max_frames:12 } // OG HIPPO_REST
		bubbles : { pack:PACK_SPR_AMBIENT, id:11, max_frames:23, duration:1, loop:false }
		big_image : { pack:PACK_UNLOADED, id:25, offset:FIGURE_HIPPO }
	}

	category: figure_category_hostile
	max_damage: 250
	attack_value: 12
	terrain_usage : TERRAIN_USAGE_AMPHIBIA
	speed_mult: 1
}

figure_native = {
	animations : {
		// OG draws from the scenario enemy infantry strip; barbarian infantry is the closest standalone pack.
		walk : { pack:PACK_ENEMY_BARBARIAN, id:3, max_frames:12 }
		death : { pack:PACK_ENEMY_BARBARIAN, id:4, max_frames:8, loop:false }
		attack : { pack:PACK_ENEMY_BARBARIAN, id:5, max_frames:12, loop:false }
		cart: { pack:PACK_SPR_MAIN, id:52, max_frames:1 }
		big_image { pack:PACK_UNLOADED, id:25, offset:FIGURE_INDIGENOUS_NATIVE }
	}

	category: figure_category_native
	max_damage: 10
	max_roam_length: 800
	terrain_usage: TERRAIN_USAGE_ANY
}

figure_native_trader = {
	animations : {
		walk : { pack:PACK_SPR_MAIN, id:45, max_frames:12 }
		body : { pack:PACK_SPR_MAIN, id:43 }
		corpse : { pack:PACK_SPR_MAIN, id:44 }
		cart: { pack:PACK_SPR_MAIN, id:52, max_frames:1 }
	}

	category: figure_category_native
	max_damage: 10
}

figure_locust {
	animations {
		walk { pack:PACK_EXPANSION_SPR, id:30, max_frames:6 }
		eating { pack:PACK_EXPANSION_SPR, id:32, max_frames:6 }
		big_image { pack:PACK_EXPANSION, id:1, offset:7 }
	}

	category: figure_category_inactive
	max_damage: 10
	attack_value: 0
	terrain_usage: TERRAIN_USAGE_ANYWHERE

	countdown_after_plague: 2632
	countdown_fly_off: 1000
	months_before_flood: 2
	locusts_per_farm: 9
	square_side: 3
	max_start_delay: 300
	happiness_loss: 15
}

// OG FIG_SHIPWRECK: 36 animation frames then gone; settle to open water once (wait=1000).
figure_shipwreck = {
	animations : {
		walk : { pack:PACK_SPR_AMBIENT, id:0, max_frames:36 }
		big_image : { pack:PACK_UNLOADED, id:25, offset:FIGURE_SHIPWRECK }
	}

	category: figure_category_inactive
	max_damage: 10
	terrain_usage : TERRAIN_USAGE_ANY,
}

figure_seagulls {
	animations {
		big_image { pack:PACK_UNLOADED, id:25, offset:FIGURE_SEAGULLS }
	}

	category: figure_category_inactive
	max_damage: 0
	terrain_usage : TERRAIN_USAGE_ANY
}

figure_fishing_point {
	animations {
		point { pack:PACK_SPR_AMBIENT, id:8, max_frames:22, duration:4 }
		bubbles { pack:PACK_SPR_AMBIENT, id:11, max_frames: 22, duration:4}
		big_image { pack:PACK_UNLOADED, id:25, offset:95 } // OG FIG_JUMPING_FISH
	}

	category: figure_category_inactive
	max_damage: 100
	terrain_usage : TERRAIN_USAGE_ANY,
	render_on_flat_tiles : true
}

figure_explosion = {
	animations : {
		poof : { pack:PACK_SPR_AMBIENT, id:12, max_frames:12 },
		big_image : { pack:PACK_UNLOADED, id:25, offset:FIGURE_EXPLOSION }
	}

	category: figure_category_inactive
	max_damage : 0
	terrain_usage : TERRAIN_USAGE_ANY,
}

figure_map_flag = {
	animations : {
		big_image : { pack:PACK_UNLOADED, id:25, offset:FIGURE_MAP_FLAG }
	}

	category: figure_category_inactive
	max_damage : 0
	terrain_usage : TERRAIN_USAGE_ANY,
}
