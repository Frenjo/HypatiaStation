// Procedures in this file: Opening and closing a Machine's chest or the cover over its optical sensors, and working on the organs inside.
// Damaged organs in the chest are mended in the same way as any other mechanical ones, see ribcage.dm.
//////////////////////////////////////////////////////////////////
//					MAINTENANCE HATCHES							//
//////////////////////////////////////////////////////////////////
// These come before the ribcage steps, which share some of the same tools.
/decl/surgery_step/hatch
	priority = 3

	var/open_stage = 0 // How far open the hatch has to be for this step: 0 is shut, 1 is unscrewed and 2 is wide open.

/decl/surgery_step/hatch/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	if(!hasorgans(target) || !target.runs_on_battery())
		return FALSE
	return get_open_stage(target, target_zone) == open_stage

// Returns how far open the hatch in the provided area is, or null if there isn't one there.
/decl/surgery_step/hatch/proc/get_open_stage(mob/living/carbon/human/target, target_zone)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	if(isnull(affected) || (affected.status & ORGAN_DESTROYED))
		return null
	switch(target_zone)
		if("chest")
			return affected.open
		if("eyes")
			return target.op_stage.eyes
	return null

/decl/surgery_step/hatch/proc/set_open_stage(mob/living/carbon/human/target, target_zone, new_stage)
	if(target_zone == "eyes")
		target.op_stage.eyes = new_stage
		return
	var/obj/item/organ/external/chest = target.get_organ(target_zone)
	chest.open = new_stage
	target.op_stage.ribcage = new_stage == 2 ? 2 : 0 // They don't have one, so there's nothing else in the way.

/decl/surgery_step/hatch/proc/get_hatch_name(mob/living/carbon/human/target, target_zone)
	return target_zone == "eyes" ? "the cover over [target]'s optical sensors" : "the hatch on [target]'s chest"

/decl/surgery_step/hatch/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_WARNING("[user]'s hand slips, denting [get_hatch_name(target, target_zone)] with \the [tool]!"),
		SPAN_WARNING("Your hand slips, denting [get_hatch_name(target, target_zone)] with \the [tool]!")
	)
	target.apply_damage(5, BRUTE, target_zone)


/decl/surgery_step/hatch/unscrew
	allowed_tools = list(
		/decl/tool/screwdriver = 100,
		/obj/item/coin = 50
	)

	min_duration = 30
	max_duration = 50

/decl/surgery_step/hatch/unscrew/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO("[user] starts to unscrew [get_hatch_name(target, target_zone)] with \the [tool]."),
		SPAN_INFO("You start to unscrew [get_hatch_name(target, target_zone)] with \the [tool].")
	)
	..()

/decl/surgery_step/hatch/unscrew/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO_B("[user] unscrews [get_hatch_name(target, target_zone)] with \the [tool]."),
		SPAN_INFO_B("You unscrew [get_hatch_name(target, target_zone)] with \the [tool].")
	)
	set_open_stage(target, target_zone, 1)


/decl/surgery_step/hatch/screw_shut
	allowed_tools = list(
		/decl/tool/screwdriver = 100,
		/obj/item/coin = 50
	)

	min_duration = 30
	max_duration = 50

	open_stage = 1

/decl/surgery_step/hatch/screw_shut/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO("[user] starts to screw [get_hatch_name(target, target_zone)] shut with \the [tool]."),
		SPAN_INFO("You start to screw [get_hatch_name(target, target_zone)] shut with \the [tool].")
	)
	..()

/decl/surgery_step/hatch/screw_shut/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO_B("[user] screws [get_hatch_name(target, target_zone)] shut with \the [tool]."),
		SPAN_INFO_B("You screw [get_hatch_name(target, target_zone)] shut with \the [tool].")
	)
	set_open_stage(target, target_zone, 0)


/decl/surgery_step/hatch/pry_open
	allowed_tools = list(
		/decl/tool/crowbar = 100,
		/obj/item/retractor = 75,
		/obj/item/kitchen/utensil/fork = 20
	)

	min_duration = 30
	max_duration = 40

	open_stage = 1

/decl/surgery_step/hatch/pry_open/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO("[user] starts to pry open [get_hatch_name(target, target_zone)] with \the [tool]."),
		SPAN_INFO("You start to pry open [get_hatch_name(target, target_zone)] with \the [tool].")
	)
	..()

/decl/surgery_step/hatch/pry_open/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO_B("[user] pries open [get_hatch_name(target, target_zone)] with \the [tool]."),
		SPAN_INFO_B("You pry open [get_hatch_name(target, target_zone)] with \the [tool].")
	)
	set_open_stage(target, target_zone, 2)


/decl/surgery_step/hatch/close
	allowed_tools = list(
		/decl/tool/crowbar = 100,
		/obj/item/retractor = 75,
		/obj/item/kitchen/utensil/fork = 20
	)

	min_duration = 20
	max_duration = 40

	open_stage = 2

/decl/surgery_step/hatch/close/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO("[user] starts to push [get_hatch_name(target, target_zone)] shut with \the [tool]."),
		SPAN_INFO("You start to push [get_hatch_name(target, target_zone)] shut with \the [tool].")
	)
	..()

/decl/surgery_step/hatch/close/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO_B("[user] pushes [get_hatch_name(target, target_zone)] shut with \the [tool]."),
		SPAN_INFO_B("You push [get_hatch_name(target, target_zone)] shut with \the [tool].")
	)
	set_open_stage(target, target_zone, 1)


// Organs in the chest have their own step for this, see ribcage.dm.
/decl/surgery_step/hatch/mend_sensors
	allowed_tools = list(
		/obj/item/stack/nanopaste = 100,
		/decl/tool/screwdriver = 70
	)

	min_duration = 70
	max_duration = 90

	open_stage = 2

/decl/surgery_step/hatch/mend_sensors/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	if(!..() || target_zone != "eyes")
		return FALSE
	var/obj/item/organ/internal/sensors = target.internal_organs_by_name["eyes"]
	return sensors?.damage > 0

/decl/surgery_step/hatch/mend_sensors/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO("[user] starts mending [target]'s optical sensors with \the [tool]."),
		SPAN_INFO("You start mending [target]'s optical sensors with \the [tool].")
	)
	..()

/decl/surgery_step/hatch/mend_sensors/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/internal/sensors = target.internal_organs_by_name["eyes"]
	if(isnull(sensors)) // Somebody's taken them out.
		return

	user.visible_message(
		SPAN_INFO_B("[user] mends [target]'s optical sensors with \the [tool]."),
		SPAN_INFO_B("You mend [target]'s optical sensors with \the [tool].")
	)
	sensors.damage = 0
	target.cure_trait(/decl/trait/nearsighted)
	target.cure_trait(/decl/trait/blind)

//////////////////////////////////////////////////////////////////
//						MACHINE ORGANS							//
//////////////////////////////////////////////////////////////////
// These are the same as for any other organ, but with an engineer's tools instead of a surgeon's.
/decl/surgery_step/organ/cut_away/machine
	allowed_tools = list(/decl/tool/multitool = 100)

	can_infect = 0
	blood_level = 0
	for_machines = TRUE

/decl/surgery_step/organ/cut_away/machine/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	slip_inside(user, target, target_zone, tool)


/decl/surgery_step/organ/remove/machine
	allowed_tools = list(
		/decl/tool/wirecutters = 100,
		/obj/item/hemostat = 75
	)

	can_infect = 0
	blood_level = 0
	for_machines = TRUE

/decl/surgery_step/organ/remove/machine/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	slip_inside(user, target, target_zone, tool)


/decl/surgery_step/organ/reattach/machine
	allowed_tools = list(
		/decl/tool/cable_coil = 100,
		/obj/item/FixOVein = 75
	)

	can_infect = 0
	blood_level = 0
	for_machines = TRUE

/decl/surgery_step/organ/reattach/machine/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	slip_inside(user, target, target_zone, tool)

/decl/surgery_step/organ/proc/slip_inside(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	target.op_stage.chosen_organs -= tool
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		SPAN_WARNING("[user]'s hand slips, scraping the inside of [target]'s [affected.display_name] with \the [tool]!"),
		SPAN_WARNING("Your hand slips, scraping the inside of [target]'s [affected.display_name] with \the [tool]!")
	)
	target.apply_damage(5, BRUTE, target_zone)