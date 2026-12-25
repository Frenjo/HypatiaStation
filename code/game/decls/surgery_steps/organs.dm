// Procedures in this file: Cutting away, removing, inserting and reattaching internal organs.
// Brains have their own surgery, see brain.dm. Machines use different tools, see machine.dm.
//////////////////////////////////////////////////////////////////
//						ORGAN SURGERY							//
//////////////////////////////////////////////////////////////////
/decl/surgery_step/organ
	priority = 2
	can_infect = 1
	blood_level = 1

	var/uses_cut_away = FALSE // Whether this is for organs which have already been cut away, or ones which haven't.
	var/for_machines = FALSE // Whether this is for Machines, or for everybody else. See machine.dm for the first kind.

/decl/surgery_step/organ/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	return can_reach(target, target_zone) && target.runs_on_battery() == for_machines && length(get_organs(target, target_zone))

// Returns TRUE if somebody's opened up enough for the organs in the provided area to be reached.
/decl/surgery_step/organ/proc/can_reach(mob/living/carbon/human/target, target_zone)
	if(!hasorgans(target))
		return FALSE
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	if(isnull(affected) || (affected.status & ORGAN_DESTROYED))
		return FALSE

	switch(target_zone)
		if("chest")
			return target.op_stage.ribcage == 2
		if("groin")
			return affected.open >= 2
		if("eyes") // Empty eye sockets don't need opening up.
			return target.op_stage.eyes == 2 || isnull(target.internal_organs_by_name["eyes"])
	return FALSE

// Returns the organs in the provided area that this step can be used on.
/decl/surgery_step/organ/proc/get_organs(mob/living/carbon/human/target, target_zone)
	. = list()
	for(var/obj/item/organ/internal/organ in target.internal_organs)
		if(organ.cut_away == uses_cut_away && organ.get_surgery_zone() == target_zone)
			. += organ

// Lets the user pick an organ from a radial menu, unless there's only one that it could be.
/decl/surgery_step/organ/prepare(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/list/organs = get_organs(target, target_zone)
	var/obj/item/organ/internal/chosen = organs[1]
	if(length(organs) > 1)
		var/list/organs_by_name = list()
		var/list/choices = list()
		for(var/obj/item/organ/internal/organ in organs)
			organs_by_name[organ.name] = organ
			choices[organ.name] = image(icon = organ.icon, icon_state = organ.icon_state)

		var/chosen_name = show_radial_menu(user, target, choices, held_item = tool)
		if(isnull(chosen_name)) // They closed the menu.
			return FALSE
		chosen = organs_by_name[chosen_name]
		// Somebody could have moved, or got to it first, while the menu was open.
		if(!user.Adjacent(target) || !can_reach(target, target_zone) || !(chosen in get_organs(target, target_zone)))
			return FALSE

	target.op_stage.chosen_organs[tool] = chosen
	return TRUE

// Returns the organ that was being operated on and forgets about it, or returns null if it's not there any more.
/decl/surgery_step/organ/proc/take_chosen(mob/living/carbon/human/target, obj/item/tool)
	RETURN_TYPE(/obj/item/organ/internal)

	var/obj/item/organ/internal/chosen = target.op_stage.chosen_organs[tool]
	target.op_stage.chosen_organs -= tool
	return chosen?.owner == target ? chosen : null

/decl/surgery_step/organ/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	target.op_stage.chosen_organs -= tool


/decl/surgery_step/organ/cut_away
	allowed_tools = list(
		/obj/item/scalpel = 100,
		/obj/item/kitchenknife = 75,
		/obj/item/shard = 50,
	)

	min_duration = 90
	max_duration = 110

/decl/surgery_step/organ/cut_away/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	var/obj/item/organ/internal/organ = target.op_stage.chosen_organs[tool]
	user.visible_message(
		SPAN_INFO("[user] starts to separate [target]'s [organ.name] with \the [tool]."),
		SPAN_INFO("You start to separate [target]'s [organ.name] with \the [tool].")
	)
	target.custom_pain("The pain in your [affected.display_name] is living hell!", 1)
	..()

/decl/surgery_step/organ/cut_away/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/internal/organ = take_chosen(target, tool)
	if(isnull(organ))
		return

	user.visible_message(
		SPAN_INFO_B("[user] separates [target]'s [organ.name] with \the [tool]."),
		SPAN_INFO_B("You separate [target]'s [organ.name] with \the [tool].")
	)
	organ.cut_away = TRUE

	user.attack_log += "\[[time_stamp()]\]<font color='red'> Cut away the [organ.name] of [target.name] ([target.ckey]) with [tool.name] (INTENT: [uppertext(user.a_intent)])</font>"
	target.attack_log += "\[[time_stamp()]\]<font color='orange'> Had their [organ.name] cut away by [user.name] ([user.ckey]) with [tool.name] (INTENT: [uppertext(user.a_intent)])</font>"
	msg_admin_attack("[user.name] ([user.ckey]) cut away the [organ.name] of [target.name] ([target.ckey]) with [tool.name] (INTENT: [uppertext(user.a_intent)]) (<A href='byond://?_src_=holder;adminplayerobservecoodjump=1;X=[user.x];Y=[user.y];Z=[user.z]'>JMP</a>)")

/decl/surgery_step/organ/cut_away/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	..()
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		SPAN_WARNING("[user]'s hand slips, slicing an artery inside [target]'s [affected.display_name] with \the [tool]!"),
		SPAN_WARNING("Your hand slips, slicing an artery inside [target]'s [affected.display_name] with \the [tool]!")
	)
	affected.createwound(CUT, rand(30, 50), 1)


/decl/surgery_step/organ/remove
	allowed_tools = list(
		/obj/item/hemostat = 100,
		/decl/tool/wirecutters = 75,
		/obj/item/kitchen/utensil/fork = 20
	)

	min_duration = 60
	max_duration = 80

	uses_cut_away = TRUE

/decl/surgery_step/organ/remove/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/internal/organ = target.op_stage.chosen_organs[tool]
	user.visible_message(
		SPAN_INFO("[user] starts removing [target]'s [organ.name] with \the [tool]."),
		SPAN_INFO("You start removing [target]'s [organ.name] with \the [tool].")
	)
	target.custom_pain("Someone's ripping out your [organ.name]!", 1)
	..()

/decl/surgery_step/organ/remove/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/internal/organ = take_chosen(target, tool)
	if(isnull(organ))
		return

	user.visible_message(
		SPAN_INFO_B("[user] removes [target]'s [organ.name] with \the [tool]."),
		SPAN_INFO_B("You remove [target]'s [organ.name] with \the [tool].")
	)
	organ.remove()
	organ.forceMove(GET_TURF(target))
	organ.on_taken_out()

/decl/surgery_step/organ/remove/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	..()
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		SPAN_WARNING("[user]'s hand slips, damaging [target]'s [affected.display_name] with \the [tool]!"),
		SPAN_WARNING("Your hand slips, damaging [target]'s [affected.display_name] with \the [tool]!")
	)
	affected.createwound(BRUISE, 20)


/decl/surgery_step/organ/reattach
	allowed_tools = list(
		/obj/item/FixOVein = 100,
		/decl/tool/cable_coil = 75
	)

	min_duration = 100
	max_duration = 120

	uses_cut_away = TRUE

/decl/surgery_step/organ/reattach/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/internal/organ = target.op_stage.chosen_organs[tool]
	user.visible_message(
		SPAN_INFO("[user] starts reattaching [target]'s [organ.name] with \the [tool]."),
		SPAN_INFO("You start reattaching [target]'s [organ.name] with \the [tool].")
	)
	target.custom_pain("Someone's digging needles into your [organ.name]!", 1)
	..()

/decl/surgery_step/organ/reattach/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/internal/organ = take_chosen(target, tool)
	if(isnull(organ))
		return

	user.visible_message(
		SPAN_INFO_B("[user] reattaches [target]'s [organ.name] with \the [tool]."),
		SPAN_INFO_B("You reattach [target]'s [organ.name] with \the [tool].")
	)
	organ.cut_away = FALSE

/decl/surgery_step/organ/reattach/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	..()
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		SPAN_WARNING("[user]'s hand slips, damaging the flesh in [target]'s [affected.display_name] with \the [tool]!"),
		SPAN_WARNING("Your hand slips, damaging the flesh in [target]'s [affected.display_name] with \the [tool]!")
	)
	affected.createwound(BRUISE, 20)


/decl/surgery_step/organ/insert
	allowed_tools = list(/obj/item/organ/internal = 100)

	min_duration = 60
	max_duration = 80

// Organs can still be hidden in a cavity like anything else.
/decl/surgery_step/organ/insert/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	if(!can_reach(target, target_zone))
		return FALSE
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	return !affected.cavity

/decl/surgery_step/organ/insert/prepare(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/internal/organ = tool
	if(isnull(target.species.organ_types_by_tag[organ.organ_tag]))
		to_chat(user, SPAN_WARNING("There's nowhere for \the [organ] to go inside of [target]."))
		return FALSE
	if(organ.get_surgery_zone() != target_zone)
		to_chat(user, SPAN_WARNING("That's not where \the [organ] should go."))
		return FALSE
	if(organ.is_rotten())
		to_chat(user, SPAN_WARNING("\The [organ] is too far gone to be any use."))
		return FALSE
	if(isnotnull(target.internal_organs_by_name[organ.organ_tag]))
		to_chat(user, SPAN_WARNING("[target]'s old [organ.organ_tag] would need to come out first."))
		return FALSE
	return TRUE

/decl/surgery_step/organ/insert/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		SPAN_INFO("[user] starts transplanting \the [tool] into [target]'s [affected.display_name]."),
		SPAN_INFO("You start transplanting \the [tool] into [target]'s [affected.display_name].")
	)
	target.custom_pain("Someone's rooting around in your [affected.display_name]!", 1)
	..()

// It still has to be attached before it'll work.
/decl/surgery_step/organ/insert/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	var/obj/item/organ/internal/organ = tool
	if(isnotnull(target.internal_organs_by_name[organ.organ_tag])) // Somebody else got there first.
		return

	user.visible_message(
		SPAN_INFO_B("[user] transplants \the [organ] into [target]'s [affected.display_name]."),
		SPAN_INFO_B("You transplant \the [organ] into [target]'s [affected.display_name].")
	)
	user.drop_from_inventory(organ)
	organ.insert_into(target)
	organ.cut_away = TRUE
	if(target_zone == "eyes")
		target.op_stage.eyes = 2

/decl/surgery_step/organ/insert/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/internal/organ = tool
	user.visible_message(
		SPAN_WARNING("[user]'s hand slips, damaging \the [organ]!"),
		SPAN_WARNING("Your hand slips, damaging \the [organ]!")
	)
	organ.take_damage(rand(3, 5), 0)