log_info("akhenaten: city desirability started")

desirability = {
	env_influence : {
		plaza : { size:1, value: 4, step:1, step_size:-2, radius:2 },
		earthquake : { size:1, value:-2, step:1, step_size:1, radius:3},
		garden : { size:1, value:3, step:1, step_size:-1, radius:3},
		rubble : { size:1, value:-2, step:1, step_size:-1, radius:2}
	}
}
