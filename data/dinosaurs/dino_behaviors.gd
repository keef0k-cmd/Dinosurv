extends RefCounted

const AGGRESSION_ENABLED: bool = false

func get_behaviors() -> Dictionary:
	return {
		"herd": {
			"aggressive": false,
			"leader": true,
			"gather_radius": 18.0,
			"gather_interval": 4.0,
			"flee_radius": 9.0,
			"flee_speed_mult": 1.35,
			"follow_speed_mult": 1.05,
			"danger_radius_mult": 0.6,
			"wander_radius": 22.0,
			"wander_interval": 5.0,
		},
		"predator": {
			"aggressive": false,
			"notice_radius": 16.0,
			"lose_radius": 28.0,
			"attack_range": 2.2,
			"attack_interval": 1.8,
			"chase_speed_mult": 1.15,
			"watch_mult": 0.45,
			"watch_stop": 0.25,
			"wander_radius": 26.0,
			"wander_interval": 6.0,
			"peaceful_radius": 40.0,
		},
		"scavenger": {
			"aggressive": false,
			"carcass_radius": 28.0,
			"carcass_interval": 3.0,
			"eat_time": 4.0,
			"eat_radius": 1.8,
			"approach_speed_mult": 1.1,
			"flee_radius": 7.0,
			"wander_radius": 20.0,
			"wander_interval": 4.5,
		},
		"flyer": {
			"aggressive": false,
			"cruise_height": 14.0,
			"land_height": 0.8,
			"circle_radius": 30.0,
			"land_interval": 12.0,
			"takeoff_radius": 8.0,
			"fly_speed_mult": 1.2,
			"climb_gain": 1.15,
			"climb_speed": 2.6,
			"climb_accel": 6.5,
			"wander_radius": 40.0,
		},
	}
