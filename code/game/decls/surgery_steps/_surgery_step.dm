/* SURGERY STEPS */
/decl/surgery_step
	var/priority = 0	//steps with higher priority would be attempted first

	// type paths of the items and /decl/tool types that can be used for this step, and how well they are suited for it
	var/list/allowed_tools = null
	// Typepaths of the species that this step applies to.
	var/list/allowed_species = null
	var/list/disallowed_species = null

	// duration of the step
	var/min_duration = 0
	var/max_duration = 0

	// evil infection stuff that will make everyone hate me
	var/can_infect = 0
	//How much blood this step can get on surgeon. 1 - hands, 2 - full body.
	var/blood_level = 0

//returns how well tool is suited for this step
/decl/surgery_step/proc/tool_quality(obj/item/tool)
	for(var/T in allowed_tools)
		if(is_tool_or_type(tool, T))
			return allowed_tools[T]
	return 0

// Checks if this step applies to the species of the target.
/decl/surgery_step/proc/is_valid_species(mob/living/carbon/human/target)
	if(allowed_species)
		for(var/species in allowed_species)
			if(target.species.type == species)
				return TRUE

	if(disallowed_species)
		for(var/species in disallowed_species)
			if(target.species.type == species)
				return FALSE

	return TRUE

// checks whether this step can be applied with the given user and target
/decl/surgery_step/proc/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	return FALSE

// Called just before the step begins, for anything that has to be asked or explained to the user.
// Returns FALSE if the step shouldn't go ahead.
/decl/surgery_step/proc/prepare(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	return TRUE

// does stuff to begin the step, usually just printing messages. Moved germs transfering and bloodying here too
/decl/surgery_step/proc/begin_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	if(can_infect && affected)
		spread_germs_to_organ(affected, user)
	if(ishuman(user) && prob(60))
		var/mob/living/carbon/human/H = user
		if(blood_level)
			H.bloody_hands(target, 0)
		if(blood_level > 1)
			H.bloody_body(target, 0)
	return

// does stuff to end the step, which is normally print a message + do whatever this step changes
/decl/surgery_step/proc/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	return

// stuff that happens when the step fails
/decl/surgery_step/proc/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	return null