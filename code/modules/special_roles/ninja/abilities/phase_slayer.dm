/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<KAMIKAZE: PHASE SLAYER>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
*/

// Teleports the ninja up to five squares in a straight line, gibbing anything on the way. Seriously.
/datum/action/ninja/ability/phase_slayer
	name = "Phase Slayer"
	button_icon_state = "phase_slayer"
	background_icon = 'icons/hud/ninja_action.dmi'
	background_icon_state = "kamikaze_off"
	cooldown = 1 SECOND

/datum/action/ninja/ability/phase_slayer/use_ability(obj/item/clothing/suit/space/ninja/suit, mob/living/carbon/human/ninja, atom/chosen)
	var/turf/origin = GET_TURF(ninja)
	var/turf/destination = get_teleport_loc(ninja.loc, ninja, 5)
	if(isnull(destination) || !isturf(origin))
		to_chat(ninja, SPAN_WARNING("The VOID-shift device is malfunctioning, <B>teleportation failed</B>."))
		return FALSE

	ninja.say("Ai Satsugai!")
	phase_out(ninja, origin)
	for_no_type_check(var/turf/T, getline(origin, destination))
		spawn(0)
			T.kill_creatures(ninja)
		if(T != origin && T != destination)
			show_afterimage(ninja, T)

	teleport_grabbed(ninja, destination)
	ninja.forceMove(destination)
	phase_in(suit, ninja)
	return TRUE