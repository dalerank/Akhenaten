log_info("akhenaten: missions started")

function get_mission_config(scenario_id) {
    return __js_global("mission" + scenario_id)
}

// OG invasion.c invasion_land_point: invasion_points_land[location - 1] or the next point set after it,
// else the map exit.
function mission_raid_land_tile(config, location) {
	var lands = config.invasion_points_land || []
	for (var i = 0; i < 8; i++) {
		var p = lands[(location - 1 + i) % 8]
		if (p) {
			return p
		}
	}
	return config.exit_point || [-1, -1]
}

// The attack, vs OG invasion.c scenario_invasion_start: location 9 and up sails from sea point location - 9 with
// `warships`, the Persians always land by the map entry, others at mission_raid_land_tile. Returns the sequence.
function mission_start_raid(config, raid, location) {
	var opts = {
		invasion_id: raid.invasion_id,
		invader: raid.invader,
		enemy: raid.enemy,
		size: raid.amount,
		months_initial: raid.months_initial,
		location: location,
		invasion_attack_target: raid.attack_target
	}
	if (location >= 9) {
		opts.via_sea = 1
		opts.sea_point = location - 9
		opts.warships = raid.warships || 0
	} else if (raid.enemy != ENEMY_11_PERSIAN) {
		var tile = mission_raid_land_tile(config, location)
		opts.tilex = tile[0]
		opts.tiley = tile[1]
	}
	var seq = city.start_foreign_army_invasion(opts)
	log_info("akhenaten: mission raid " + raid.key + " id=" + raid.invasion_id + " enemy=" + raid.enemy
		+ " size=" + raid.amount + " location=" + location + " warships=" + (opts.warships || 0) + " seq=" + seq)
	return seq
}
