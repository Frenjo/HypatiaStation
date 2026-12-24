/proc/spread_germs_to_organ(obj/item/organ/external/E, mob/living/carbon/human/user)
	if(!istype(user) || !istype(E))
		return

	var/germ_level = user.germ_level
	if(user.gloves)
		germ_level = user.gloves.germ_level

	E.germ_level = max(germ_level, E.germ_level) //as funny as scrubbing microbes out with clean gloves is - no.

// Returns every surgery step, with the ones that have the highest priority first.
// Many of them share the same tools, so the more specific ones have to be tried first.
/proc/get_surgery_steps()
	RETURN_TYPE(/list/decl/surgery_step)

	var/static/list/decl/surgery_step/steps = null
	if(isnull(steps))
		steps = list()
		for_no_type_check(var/decl/surgery_step/step, GET_DECL_SUBTYPE_INSTANCES(/decl/surgery_step))
			var/index = 1
			for_no_type_check(var/decl/surgery_step/other, steps)
				if(other.priority < step.priority)
					break
				index++
			steps.Insert(index, step)
	return steps

/proc/do_surgery(mob/living/M, mob/living/user, obj/item/tool)
	if(!iscarbon(M))
		return FALSE
	if(user.a_intent == INTENT_HARM) //check for Hippocratic Oath
		return FALSE
	var/target_zone = user.get_target_zone() // This is kept so that choosing another area halfway through doesn't move the surgery there.
	for_no_type_check(var/decl/surgery_step/S, get_surgery_steps())
		//check if tool is right or close enough and if this step is possible
		if(S.tool_quality(tool) && S.can_use(user, M, target_zone, tool) && S.is_valid_species(M))
			if(!S.prepare(user, M, target_zone, tool))
				return TRUE
			S.begin_step(user, M, target_zone, tool)		//start on it
			//We had proper tools! (or RNG smiled.) and User did not move or change hands.
			if(prob(S.tool_quality(tool)) &&  do_mob(user, M, rand(S.min_duration, S.max_duration)))
				S.end_step(user, M, target_zone, tool)		//finish successfully
			else														//or
				S.fail_step(user, M, target_zone, tool)		//malpractice~
			return TRUE	  												//don't want to do weapony things after surgery
	return FALSE

/datum/surgery_status
	var/eyes	=	0
	var/face	=	0
	var/ribcage =	0
	var/list/chosen_organs = list() // The organs that are being operated on at the moment, by the tool that's being used.