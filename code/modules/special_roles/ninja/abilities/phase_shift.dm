/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<PHASE SHIFT>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
*/

// Teleports the ninja to a turf that they can see.
/datum/action/ninja/ability/targeted/phase_shift
	name = "Phase Shift"
	button_icon_state = "phase_shift"
	energy_cost = 400
	cancels_stealth = TRUE
	instructions = "Click where you want to go with an empty hand."
	target_description = "destinations"

/datum/action/ninja/ability/targeted/phase_shift/get_target(atom/clicked)
	var/turf/destination = GET_TURF(clicked)
	return (destination in oview(owner)) ? destination : null

/datum/action/ninja/ability/targeted/phase_shift/get_nearby_targets()
	. = list()
	for(var/turf/nearby in oview(5, owner))
		. += nearby

/datum/action/ninja/ability/targeted/phase_shift/use_ability(obj/item/clothing/suit/space/ninja/suit, mob/living/carbon/human/ninja, turf/chosen)
	var/turf/origin = GET_TURF(ninja)
	if(chosen.density || !isturf(origin))
		to_chat(ninja, SPAN_WARNING("You cannot teleport into solid walls or from solid matter."))
		return FALSE

	phase_out(ninja, origin, 'sound/effects/sparks/sparks4.ogg')
	teleport_grabbed(ninja, chosen)
	ninja.forceMove(chosen)
	phase_in(suit, ninja, 'sound/effects/sparks/sparks2.ogg')
	return TRUE