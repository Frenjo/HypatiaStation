/datum/action/spell/targeted/area_teleport
	name = "Area teleport"
	desc = "This spell teleports you to a type of area of your selection."

	range = -1
	include_user = TRUE

	var/randomise_selection = FALSE // If this is TRUE then the area is picked at random, instead of by the caster.
	var/invocation_area = TRUE // Whether the caster also says the name of the area.

	var/area/chosen_area = null

/datum/action/spell/targeted/area_teleport/choose_targets(mob/living/user)
	. = ..()
	if(!length(.))
		return

	var/area_name = null
	if(randomise_selection)
		area_name = pick(GLOBL.teleportlocs)
	else
		area_name = input(user, "Area to teleport to", "Teleport") as null | anything in GLOBL.teleportlocs
	chosen_area = GLOBL.teleportlocs[area_name]
	if(isnull(chosen_area))
		return list()

/datum/action/spell/targeted/area_teleport/cast(list/targets, mob/living/user)
	for(var/mob/living/subject in targets)
		var/list/turf/turfs = list()
		for_no_type_check(var/turf/T, get_area_turfs(chosen_area.type))
			if(T.density)
				continue
			var/clear = TRUE
			for(var/obj/O in T)
				if(O.density)
					clear = FALSE
					break
			if(clear)
				turfs.Add(T)

		if(!length(turfs))
			to_chat(user, "The spell matrix was unable to locate a suitable teleport destination for an unknown reason. Sorry.")
			return

		subject.buckled?.unbuckle()

		var/turf/destination = null
		var/moved = FALSE
		while(!moved && length(turfs))
			destination = pick_n_take(turfs)
			moved = subject.Move(destination)
		if(!moved) // None of them let us in, so we're just put on the last one.
			subject.forceMove(destination)

/datum/action/spell/targeted/area_teleport/get_invocation()
	. = ..()
	if(invocation_area)
		. = "[.] [uppertext(chosen_area.name)]"