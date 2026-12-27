/datum/action/spell/aoe_turf/knock
	name = "Knock"
	button_icon_state = "knock"
	desc = "This spell opens nearby doors and does not require wizard garb."

	school = "transmutation"
	cooldown_time = 10 SECONDS
	clothes_req = FALSE
	invocation = "AULIE OXIN FIERA"
	invocation_type = "whisper"
	range = 3

/datum/action/spell/aoe_turf/knock/cast(list/targets, mob/living/user)
	for(var/turf/T in targets)
		for(var/obj/machinery/door/door in T.contents)
			spawn(1)
				if(istype(door, /obj/machinery/door/airlock))
					var/obj/machinery/door/airlock/airlock = door
					airlock.locked = FALSE
				door.open()