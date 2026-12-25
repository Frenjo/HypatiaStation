// Procedures in this file: Opening and closing a machine's chest, and working on the organs inside of it.
// Damaged ones are mended in the same way as any other mechanical organ, see ribcage.dm.
//////////////////////////////////////////////////////////////////
//					MAINTENANCE HATCHES							//
//////////////////////////////////////////////////////////////////
// These come before the ribcage steps, which share some of the same tools.
/decl/surgery_step/hatch
	priority = 3

	var/open_stage = 0 // How far open the chest has to be for this step: 0 is shut, 1 is unscrewed and 2 is wide open.

/decl/surgery_step/hatch/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	if(target_zone != "chest" || !hasorgans(target) || !target.runs_on_battery())
		return FALSE
	var/obj/item/organ/external/chest = target.get_organ(target_zone)
	return chest.open == open_stage

/decl/surgery_step/hatch/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_WARNING("[user]'s hand slips, denting [target]'s chest with \the [tool]!"),
		SPAN_WARNING("Your hand slips, denting [target]'s chest with \the [tool]!")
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
		SPAN_INFO("[user] starts to unscrew the hatch on [target]'s chest with \the [tool]."),
		SPAN_INFO("You start to unscrew the hatch on [target]'s chest with \the [tool].")
	)
	..()

/decl/surgery_step/hatch/unscrew/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO_B("[user] unscrews the hatch on [target]'s chest with \the [tool]."),
		SPAN_INFO_B("You unscrew the hatch on [target]'s chest with \the [tool].")
	)
	var/obj/item/organ/external/chest = target.get_organ(target_zone)
	chest.open = 1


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
		SPAN_INFO("[user] starts to screw the hatch on [target]'s chest shut with \the [tool]."),
		SPAN_INFO("You start to screw the hatch on [target]'s chest shut with \the [tool].")
	)
	..()

/decl/surgery_step/hatch/screw_shut/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO_B("[user] screws the hatch on [target]'s chest shut with \the [tool]."),
		SPAN_INFO_B("You screw the hatch on [target]'s chest shut with \the [tool].")
	)
	var/obj/item/organ/external/chest = target.get_organ(target_zone)
	chest.open = 0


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
		SPAN_INFO("[user] starts to pry open the hatch on [target]'s chest with \the [tool]."),
		SPAN_INFO("You start to pry open the hatch on [target]'s chest with \the [tool].")
	)
	..()

/decl/surgery_step/hatch/pry_open/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO_B("[user] pries open the hatch on [target]'s chest with \the [tool]."),
		SPAN_INFO_B("You pry open the hatch on [target]'s chest with \the [tool].")
	)
	var/obj/item/organ/external/chest = target.get_organ(target_zone)
	chest.open = 2
	target.op_stage.ribcage = 2 // They don't have one, so there's nothing else in the way.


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
		SPAN_INFO("[user] starts to push the hatch on [target]'s chest shut with \the [tool]."),
		SPAN_INFO("You start to push the hatch on [target]'s chest shut with \the [tool].")
	)
	..()

/decl/surgery_step/hatch/close/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO_B("[user] pushes the hatch on [target]'s chest shut with \the [tool]."),
		SPAN_INFO_B("You push the hatch on [target]'s chest shut with \the [tool].")
	)
	var/obj/item/organ/external/chest = target.get_organ(target_zone)
	chest.open = 1
	target.op_stage.ribcage = 0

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