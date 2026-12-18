/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<KAMIKAZE: SPIDER MIRAGE>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
*/

// Teleports the ninja behind somebody random, while a few decoys appear elsewhere.
// This is so anime it hurts. But that's the point.
/datum/action/ninja/ability/spider_mirage
	name = "Spider Mirage"
	button_icon_state = "spider_mirage"
	background_icon = 'icons/hud/ninja_action.dmi'
	background_icon_state = "kamikaze_off"
	cooldown = 1 SECOND

/datum/action/ninja/ability/spider_mirage/use_ability(obj/item/clothing/suit/space/ninja/suit, mob/living/carbon/human/ninja, atom/chosen)
	var/list/mob/living/targets = list()
	for(var/mob/living/nearby in oview(6, ninja))
		if(nearby.stat == CONSCIOUS)
			targets.Add(nearby)
	if(!length(targets))
		to_chat(ninja, SPAN_WARNING("There are no targets in view."))
		return FALSE

	var/mob/living/victim = pick(targets)
	var/turf/destination = get_step(GET_TURF(victim), turn(victim.dir, 180))
	if(isnull(destination)) // They're at the edge of the map.
		to_chat(ninja, SPAN_WARNING("The VOID-shift device is malfunctioning, <B>teleportation failed</B>."))
		return FALSE

	ninja.say("Kumo no Shinkiro!")
	phase_out(ninja, GET_TURF(ninja))
	var/decoys = 4
	for(var/turf/T in oview(5, ninja))
		if(decoys <= 0)
			break
		if(prob(20))
			show_afterimage(ninja, T)
			decoys--

	teleport_grabbed(ninja, destination)
	ninja.forceMove(destination)
	ninja.set_dir(victim.dir)
	phase_in(suit, ninja)
	return TRUE