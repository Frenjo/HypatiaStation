/datum/objective/heist

/datum/objective/heist/proc/choose_target()
	return

/datum/objective/heist/kidnap

/datum/objective/heist/kidnap/choose_target()
	var/list/roles = list(
		/datum/job/chief_engineer, /datum/job/rd, /datum/job/roboticist,
		/datum/job/chemist, /datum/job/engineer
	)
	var/list/possible_targets = list()
	var/list/priority_targets = list()

	for_no_type_check(var/datum/mind/possible_target, global.PCticker.minds)
		if(possible_target != owner && possible_target.current?.is_person() && possible_target.current.stat != DEAD && isnotnull(possible_target.assigned_job))
			possible_targets.Add(possible_target)
			for(var/job_type in roles)
				if(istype(possible_target.assigned_job, job_type))
					priority_targets.Add(possible_target)
					break

	if(length(priority_targets))
		target = pick(priority_targets)
	else if(length(possible_targets))
		target = pick(possible_targets)

	if(target && target.current)
		explanation_text = "The Shoal has a need for [target.current.real_name], the [target.assigned_job.title]. Take them alive."
	else
		explanation_text = "Free Objective"
	return target

/datum/objective/heist/kidnap/check_completion()
	if(isnotnull(target?.current))
		if(target.current.stat == DEAD)
			return FALSE // They're dead. Fail.
		//if (!target.current.restrained())
		//	return 0 // They're loose. Close but no cigar.

		var/area/shuttle/vox/start/A = locate()
		for(var/mob/living/carbon/human/M in A)
			if(target.current == M)
				return TRUE //They're restrained on the shuttle. Success.
	else
		return FALSE

/datum/objective/heist/loot

/datum/objective/heist/loot/choose_target()
	var/loot = "an object"
	switch(rand(1, 8))
		if(1)
			target = /obj/structure/particle_accelerator
			target_amount = 6
			loot = "a complete particle accelerator"
		if(2)
			target = /obj/machinery/singularity_generator
			target_amount = 1
			loot = "a gravitational generator"
		if(3)
			target = /obj/machinery/power/emitter
			target_amount = 4
			loot = "four emitters"
		if(4)
			target = /obj/machinery/nuclearbomb
			target_amount = 1
			loot = "a nuclear bomb"
		if(5)
			target = /obj/item/gun
			target_amount = 6
			loot = "six guns"
		if(6)
			target = /obj/item/gun/energy
			target_amount = 4
			loot = "four energy guns"
		if(7)
			target = /obj/item/gun/energy/laser
			target_amount = 2
			loot = "two laser guns"
		if(8)
			target = /obj/item/gun/energy/ion
			target_amount = 1
			loot = "an ion gun"

	explanation_text = "We are lacking in hardware. Steal [loot]."

/datum/objective/heist/loot/check_completion()
	var/total_amount = 0
	for(var/obj/O in locate(/area/shuttle/vox/start))
		if(istype(O, target))
			total_amount++
		for(var/obj/I in O.contents)
			if(istype(I, target))
				total_amount++
		if(total_amount >= target_amount)
			return TRUE

	for_no_type_check(var/datum/mind/raider, get_antagonists(/decl/special_role/raider))
		if(isnotnull(raider.current))
			for(var/obj/O in raider.current.get_contents())
				if(istype(O, target))
					total_amount++
				if(total_amount >= target_amount)
					return TRUE

	return FALSE

/datum/objective/heist/salvage

/datum/objective/heist/salvage/choose_target()
	switch(rand(1, 8))
		if(1)
			target = /decl/material/steel
			target_amount = 300
		if(2)
			target = /decl/material/glass
			target_amount = 200
		if(3)
			target = /decl/material/plasteel
			target_amount = 100
		if(4)
			target = /decl/material/plasma
			target_amount = 100
		if(5)
			target = /decl/material/silver
			target_amount = 50
		if(6)
			target = /decl/material/gold
			target_amount = 20
		if(7)
			target = /decl/material/uranium
			target_amount = 20
		if(8)
			target = /decl/material/diamond
			target_amount = 20

	var/decl/material/target_material = GET_DECL_INSTANCE(target)
	explanation_text = "Ransack the station and escape with [target_amount] [lowertext(target_material.name)]."

/datum/objective/heist/salvage/check_completion()
	var/total_amount = 0

	for(var/obj/item/O in locate(/area/shuttle/vox/start))
		if(istype(O, /obj/item/stack/sheet))
			var/obj/item/stack/sheet/S = O
			if(S.material.type == target)
				total_amount += S.amount
		for(var/obj/I in O.contents)
			if(istype(I, /obj/item/stack/sheet))
				var/obj/item/stack/sheet/S = I
				if(S.material.type == target)
					total_amount += S.amount

	for_no_type_check(var/datum/mind/raider, get_antagonists(/decl/special_role/raider))
		if(raider.current)
			for(var/obj/item/O in raider.current.get_contents())
				if(istype(O, /obj/item/stack/sheet))
					var/obj/item/stack/sheet/S = O
					if(S.material.type == target)
						total_amount += S.amount

	if(total_amount >= target_amount)
		return TRUE
	return FALSE

/datum/objective/heist/inviolate_crew
	explanation_text = "Do not leave any Vox behind, alive or dead."

/datum/objective/heist/inviolate_crew/check_completion()
	var/decl/special_role/raider/raider_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	return raider_role.is_everybody_safe()

#define MAX_VOX_KILLS 10 //Number of kills during the round before the Inviolate is broken.
						 //Would be nice to use vox-specific kills but is currently not feasible.
GLOBAL_GLOBL_INIT(vox_kills, 0) //Used to check the Inviolate.

/datum/objective/heist/inviolate_death
	explanation_text = "Follow the Inviolate. Minimise death and loss of resources."

/datum/objective/heist/inviolate_death/check_completion()
	if(GLOBL.vox_kills > MAX_VOX_KILLS)
		return FALSE
	return TRUE
#undef MAX_VOX_KILLS