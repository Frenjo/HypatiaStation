/datum/round_event/grid_check	//NOTE: Times are measured in master controller ticks!
	announce_when = 5

/decl/random_event/grid_check
	event_type = /datum/round_event/grid_check
	base_weight = 25
	role_weights = list(EVENT_ROLE_ENGINEER = 10)

/datum/round_event/grid_check/setup()
	end_when = rand(30, 120)

/datum/round_event/grid_check/start()
	power_failure(0)

/datum/round_event/grid_check/announce()
	priority_announce(
		"Abnormal activity detected in [station_name()]'s powernet. As a precautionary measure, the station's power will be shut off for an indeterminate duration.",
		"Automated Grid Check", 'sound/AI/poweroff.ogg'
	)

/datum/round_event/grid_check/end()
	power_restore()