// Procedures in this file: Generic ribcage opening steps, Removing alien embryo, Fixing internal organs.
//////////////////////////////////////////////////////////////////
//				GENERIC	RIBCAGE SURGERY							//
//////////////////////////////////////////////////////////////////
/decl/surgery_step/ribcage
	priority = 2
	can_infect = 1
	blood_level = 1

/decl/surgery_step/ribcage/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	return target_zone == "chest"


/decl/surgery_step/ribcage/saw_ribcage
	allowed_tools = list(
		/obj/item/circular_saw = 100,
		/obj/item/hatchet = 75
	)

	min_duration = 50
	max_duration = 70

/decl/surgery_step/ribcage/saw_ribcage/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	if(!istype(target))
		return
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	return ..() && target.op_stage.ribcage == 0 && affected.open >= 2

/decl/surgery_step/ribcage/saw_ribcage/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO("[user] begins to cut through [target]'s ribcage with \the [tool]."),
		SPAN_INFO("You begin to cut through [target]'s ribcage with \the [tool].")
	)
	target.custom_pain("Something hurts horribly in your chest!",1)
	..()

/decl/surgery_step/ribcage/saw_ribcage/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO_B("[user] cuts [target]'s ribcage open with \the [tool]."),
		SPAN_INFO_B("You cut [target]'s ribcage open with \the [tool].")
	)
	target.op_stage.ribcage = 1

/decl/surgery_step/ribcage/saw_ribcage/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_WARNING("[user]'s hand slips, cracking [target]'s ribcage with \the [tool]!"),
		SPAN_WARNING("Your hand slips, cracking [target]'s ribcage with \the [tool]!")
	)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	affected.createwound(CUT, 20)
	affected.fracture()


/decl/surgery_step/ribcage/retract_ribcage
	allowed_tools = list(
		/obj/item/retractor = 100,
		/decl/tool/crowbar = 75,
		/obj/item/kitchen/utensil/fork = 20
	)

	min_duration = 30
	max_duration = 40

/decl/surgery_step/ribcage/retract_ribcage/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	return ..() && target.op_stage.ribcage == 1

/decl/surgery_step/ribcage/retract_ribcage/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO("[user] starts to force open the ribcage in [target]'s torso with \the [tool]."),
		SPAN_INFO("You start to force open the ribcage in [target]'s torso with \the [tool].")
	)
	target.custom_pain("Something hurts horribly in your chest!", 1)
	..()

/decl/surgery_step/ribcage/retract_ribcage/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO_B("[user] forces open [target]'s ribcage with \the [tool]."),
		SPAN_INFO_B("You force open [target]'s ribcage with \the [tool].")
	)
	target.op_stage.ribcage = 2

	// Whoops!
	if(prob(10))
		var/obj/item/organ/external/affected = target.get_organ(target_zone)
		affected.fracture()

/decl/surgery_step/ribcage/retract_ribcage/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_WARNING("[user]'s hand slips, breaking [target]'s ribcage!"),
		SPAN_WARNING("Your hand slips, breaking [target]'s ribcage!")
	)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	affected.createwound(BRUISE, 20)
	affected.fracture()


/decl/surgery_step/ribcage/close_ribcage
	allowed_tools = list(
		/obj/item/retractor = 100,
		/decl/tool/crowbar = 75,
		/obj/item/kitchen/utensil/fork = 20
	)

	min_duration = 20
	max_duration = 40

/decl/surgery_step/ribcage/close_ribcage/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
		return ..() && target.op_stage.ribcage == 2

/decl/surgery_step/ribcage/close_ribcage/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO("[user] starts bending [target]'s ribcage back into place with \the [tool]."),
		SPAN_INFO("You start bending [target]'s ribcage back into place with \the [tool].")
	)
	target.custom_pain("Something hurts horribly in your chest!", 1)
	..()

/decl/surgery_step/ribcage/close_ribcage/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO_B("[user] bends [target]'s ribcage back into place with \the [tool]."),
		SPAN_INFO_B("You bend [target]'s ribcage back into place with \the [tool].")
	)

	target.op_stage.ribcage = 1

/decl/surgery_step/ribcage/close_ribcage/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_WARNING("[user]'s hand slips, bending [target]'s ribs the wrong way!"),
		SPAN_WARNING("Your hand slips, bending [target]'s ribs the wrong way!")
	)
	var/obj/item/organ/external/chest/affected = target.get_organ("chest")
	affected.createwound(BRUISE, 20)
	affected.fracture()
	if(prob(40))
		user.visible_message(SPAN_WARNING("A rib pierces the lung!"))
		target.rupture_lung()


/decl/surgery_step/ribcage/mend_ribcage
	allowed_tools = list(
		/obj/item/bonegel = 100,
		/decl/tool/screwdriver = 75
	)

	min_duration = 20
	max_duration = 40

/decl/surgery_step/ribcage/mend_ribcage/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
		return ..() && target.op_stage.ribcage == 1

/decl/surgery_step/ribcage/mend_ribcage/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO("[user] starts applying \the [tool] to [target]'s ribcage."),
		SPAN_INFO("You start applying \the [tool] to [target]'s ribcage.")
	)
	target.custom_pain("Something hurts horribly in your chest!", 1)
	..()

/decl/surgery_step/ribcage/mend_ribcage/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO_B("[user] applies \the [tool] to [target]'s ribcage."),
		SPAN_INFO_B("You apply \the [tool] to [target]'s ribcage.")
	)

	target.op_stage.ribcage = 0

//////////////////////////////////////////////////////////////////
//					ALIEN EMBRYO SURGERY						//
//////////////////////////////////////////////////////////////////
/decl/surgery_step/ribcage/remove_embryo
	allowed_tools = list(
		/obj/item/hemostat = 100,
		/decl/tool/wirecutters = 75,
		/obj/item/kitchen/utensil/fork = 20
	)
	blood_level = 2

	min_duration = 80
	max_duration = 100

/decl/surgery_step/ribcage/remove_embryo/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/embryo = 0
	for(var/obj/item/alien_embryo/A in target)
		embryo = 1
		break
	return ..() && embryo && target.op_stage.ribcage == 2

/decl/surgery_step/ribcage/remove_embryo/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO("[user] starts to pull something out from [target]'s ribcage with \the [tool]."),
		SPAN_INFO("You start to pull something out from [target]'s ribcage with \the [tool].")
	)
	target.custom_pain("Something hurts horribly in your chest!", 1)
	..()

/decl/surgery_step/ribcage/remove_embryo/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_DANGER("[user] rips the larva out of [target]'s ribcage!"),
		SPAN_DANGER("You rip the larva out of [target]'s ribcage!")
	)

	for(var/obj/item/alien_embryo/A in target)
		A.forceMove(GET_TURF(target))

//////////////////////////////////////////////////////////////////
//				CHEST INTERNAL ORGAN SURGERY					//
//////////////////////////////////////////////////////////////////
/decl/surgery_step/ribcage/fix_chest_internal
	allowed_tools = list(
		/obj/item/stack/medical/advanced/bruise_pack = 100,
		/obj/item/stack/medical/bruise_pack = 20,
		/obj/item/stack/medical/bruise_pack/tajaran = 70,
	)

	min_duration = 70
	max_duration = 90

/decl/surgery_step/ribcage/fix_chest_internal/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/is_chest_organ_damaged = 0
	var/obj/item/organ/external/chest/chest = target.get_organ("chest")
	for(var/obj/item/organ/internal/I in chest.internal_organs) if(I.damage > 0)
		is_chest_organ_damaged = 1
		break
	return ..() && is_chest_organ_damaged && target.op_stage.ribcage == 2

/decl/surgery_step/ribcage/fix_chest_internal/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/tool_name = "\the [tool]"
	if(istype(tool, /obj/item/stack/medical/advanced/bruise_pack))
		tool_name = "regenerative membrane"
	if(istype(tool, /obj/item/stack/medical/bruise_pack))
		if(istype(tool, /obj/item/stack/medical/bruise_pack/tajaran))
			tool_name = "the poultice"
		else
			tool_name = "the bandaid"
	var/obj/item/organ/external/chest/chest = target.get_organ("chest")
	for(var/obj/item/organ/internal/I in chest.internal_organs)
		if(I && I.damage > 0)
			if(I.robotic < 2)
				user.visible_message(
					SPAN_INFO("[user] starts treating damage to [target]'s [I.name] with [tool_name]."),
					SPAN_INFO("You start treating damage to [target]'s [I.name] with [tool_name].")
				)
			else
				user.visible_message(
					SPAN_INFO("[user] attempts to repair [target]'s [I.name] with [tool_name]..."),
					SPAN_INFO("You attempt to repair [target]'s [I.name] with [tool_name]...")
				)

	target.custom_pain("The pain in your chest is living hell!", 1)
	..()

/decl/surgery_step/ribcage/fix_chest_internal/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/tool_name = "\the [tool]"
	if(istype(tool, /obj/item/stack/medical/advanced/bruise_pack))
		tool_name = "regenerative membrane"
	if(istype(tool, /obj/item/stack/medical/bruise_pack))
		if(istype(tool, /obj/item/stack/medical/bruise_pack/tajaran))
			tool_name = "the poultice"
		else
			tool_name = "the bandaid"
	var/obj/item/organ/external/chest/chest = target.get_organ("chest")
	for(var/obj/item/organ/internal/I in chest.internal_organs)
		if(I && I.damage > 0)
			if(I.robotic < 2)
				user.visible_message(
					SPAN_INFO_B("[user] treats damage to [target]'s [I.name] with [tool_name]."),
					SPAN_INFO_B("You treat damage to [target]'s [I.name] with [tool_name].")
				)
				I.damage = 0
			else
				user.visible_message(
					SPAN_INFO_B("[user] pokes [target]'s [I.name] with [tool_name]..."),
					SPAN_INFO_B("You poke [target]'s [I.name] with [tool_name]...") + SPAN_DANGER(" For no effect, since it's robotic.")
				)

/decl/surgery_step/ribcage/fix_chest_internal/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/external/chest/affected = target.get_organ("chest")
	user.visible_message(
		SPAN_WARNING("[user]'s hand slips, getting mess and tearing the inside of [target]'s chest with \the [tool]!"),
		SPAN_WARNING("Your hand slips, getting mess and tearing the inside of [target]'s chest with \the [tool]!")
	)
	var/dam_amt = 2

	if(istype(tool, /obj/item/stack/medical/advanced/bruise_pack))
		target.adjustToxLoss(5)

	else if(istype(tool, /obj/item/stack/medical/bruise_pack))
		if(istype(tool, /obj/item/stack/medical/bruise_pack/tajaran))
			target.adjustToxLoss(7)
		else
			dam_amt = 5
			target.adjustToxLoss(10)
			affected.createwound(CUT, 5)

	for(var/obj/item/organ/internal/I in affected.internal_organs)
		if(I && I.damage > 0)
			I.take_damage(dam_amt, 0)


/decl/surgery_step/ribcage/fix_chest_internal_robot //For artificial organs
	allowed_tools = list(
		/obj/item/stack/nanopaste = 100,
		/obj/item/bonegel = 30,
		/decl/tool/screwdriver = 70,
	)

	min_duration = 70
	max_duration = 90

/decl/surgery_step/ribcage/fix_chest_internal_robot/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	return ..() && target.op_stage.ribcage == 2 && length(get_damaged_organs(target))

// Returns every mechanical organ in the provided person's chest that needs repairing.
/decl/surgery_step/ribcage/fix_chest_internal_robot/proc/get_damaged_organs(mob/living/carbon/human/target)
	. = list()
	var/obj/item/organ/external/chest/chest = target.get_organ("chest")
	for(var/obj/item/organ/internal/organ in chest.internal_organs)
		if(organ.robotic == 2 && organ.damage > 0)
			. += organ

/decl/surgery_step/ribcage/fix_chest_internal_robot/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	for(var/obj/item/organ/internal/organ in get_damaged_organs(target))
		user.visible_message(
			SPAN_INFO("[user] starts mending the mechanisms on [target]'s [organ.name] with \the [tool]."),
			SPAN_INFO("You start mending the mechanisms on [target]'s [organ.name] with \the [tool].")
		)
	target.custom_pain("The pain in your chest is living hell!", 1)
	..()

/decl/surgery_step/ribcage/fix_chest_internal_robot/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	for(var/obj/item/organ/internal/organ in get_damaged_organs(target))
		user.visible_message(
			SPAN_INFO_B("[user] repairs [target]'s [organ.name] with \the [tool]."),
			SPAN_INFO_B("You repair [target]'s [organ.name] with \the [tool].")
		)
		organ.damage = 0

/decl/surgery_step/ribcage/fix_chest_internal_robot/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	for(var/obj/item/organ/internal/organ in get_damaged_organs(target))
		user.visible_message(
			SPAN_WARNING("[user]'s hand slips, smearing [tool] in the incision in [target]'s [organ.name], gumming it up!"),
			SPAN_WARNING("Your hand slips, smearing [tool] in the incision in [target]'s [organ.name], gumming it up!")
		)
		organ.take_damage(5, 0)
	target.adjustToxLoss(5)

//////////////////////////////////////////////////////////////////
//						HEART SURGERY							//
//////////////////////////////////////////////////////////////////
/*
// To be finished after some tests.
// /decl/surgery_step/ribcage/heart/cut
//	allowed_tools = list(
//	/obj/item/scalpel = 100,		\
//	/obj/item/kitchenknife = 75,	\
//	/obj/item/shard = 50, 		\
//	)

//	min_duration = 30
//	max_duration = 40

//	can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
//		return ..() && target.op_stage.ribcage == 2
*/