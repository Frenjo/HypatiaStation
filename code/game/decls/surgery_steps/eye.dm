// Procedures in this file: Eye mending surgery
//////////////////////////////////////////////////////////////////
//						EYE SURGERY							//
//////////////////////////////////////////////////////////////////
/decl/surgery_step/eye
	priority = 2
	can_infect = 1

/decl/surgery_step/eye/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	if(!hasorgans(target) || target.runs_on_battery()) // Machines have their own steps, see machine.dm.
		return FALSE
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	if(!affected)
		return FALSE
	return target_zone == "eyes"


/decl/surgery_step/eye/cut_open
	allowed_tools = list(
		/obj/item/scalpel = 100,
		/obj/item/kitchenknife = 75,
		/obj/item/shard = 50,
	)

	min_duration = 90
	max_duration = 110

/decl/surgery_step/eye/cut_open/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	return ..() && target.op_stage.eyes == 0 && isnotnull(target.internal_organs_by_name["eyes"])

/decl/surgery_step/eye/cut_open/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO("[user] starts to separate the corneas on [target]'s eyes with \the [tool]."),
		SPAN_INFO("You start to separate the corneas on [target]'s eyes with \the [tool].")
	)
	..()

/decl/surgery_step/eye/cut_open/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO_B("[user] separates the corneas on [target]'s eyes with \the [tool]."),
		SPAN_INFO_B("You separate the corneas on [target]'s eyes with \the [tool].")
	)
	target.op_stage.eyes = 1
	target.blinded += 1.5

/decl/surgery_step/eye/cut_open/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/internal/eyes/eyes = target.internal_organs_by_name["eyes"]
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		SPAN_WARNING("[user]'s hand slips, slicing [target]'s eyes wth \the [tool]!"),
		SPAN_WARNING("Your hand slips, slicing [target]'s eyes wth \the [tool]!")
	)
	affected.createwound(CUT, 10)
	eyes?.take_damage(5, 0)


/decl/surgery_step/eye/lift_eyes
	allowed_tools = list(
		/obj/item/retractor = 100,
		/obj/item/kitchen/utensil/fork = 50
	)

	min_duration = 30
	max_duration = 40

/decl/surgery_step/eye/lift_eyes/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	return ..() && target.op_stage.eyes == 1 && isnotnull(target.internal_organs_by_name["eyes"])

/decl/surgery_step/eye/lift_eyes/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO("[user] starts lifting corneas from [target]'s eyes with \the [tool]."),
		SPAN_INFO("You start lifting corneas from [target]'s eyes with \the [tool].")
	)
	..()

/decl/surgery_step/eye/lift_eyes/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO_B("[user] lifts the corneas from [target]'s eyes from with \the [tool]."),
		SPAN_INFO_B("You lift the corneas from [target]'s eyes from with \the [tool].")
	)
	target.op_stage.eyes = 2

/decl/surgery_step/eye/lift_eyes/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/internal/eyes/eyes = target.internal_organs_by_name["eyes"]
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		SPAN_WARNING("[user]'s hand slips, damaging [target]'s eyes with \the [tool]!"),
		SPAN_WARNING("Your hand slips, damaging [target]'s eyes with \the [tool]!")
	)
	target.apply_damage(10, BRUTE, affected)
	eyes?.take_damage(5, 0)


/decl/surgery_step/eye/mend_eyes
	allowed_tools = list(
		/obj/item/hemostat = 100,
		/decl/tool/cable_coil = 75,
		/obj/item/assembly/mousetrap = 10	//I don't know. Don't ask me. But I'm leaving it because hilarity.
	)

	min_duration = 80
	max_duration = 100

/decl/surgery_step/eye/mend_eyes/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	return ..() && target.op_stage.eyes == 2 && !target.lacks_organ_function(/decl/organ_function/sight)

/decl/surgery_step/eye/mend_eyes/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO("[user] starts mending the nerves and lenses in [target]'s eyes with \the [tool]."),
		SPAN_INFO("You start mending the nerves and lenses in [target]'s eyes with \the [tool].")
	)
	..()

/decl/surgery_step/eye/mend_eyes/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO_B("[user] mends the nerves and lenses in [target]'s with \the [tool]."),
		SPAN_INFO_B("You mend the nerves and lenses in [target]'s with \the [tool].")
	)
	target.op_stage.eyes = 3

/decl/surgery_step/eye/mend_eyes/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/internal/eyes/eyes = target.internal_organs_by_name["eyes"]
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		SPAN_WARNING("[user]'s hand slips, stabbing \the [tool] into [target]'s eye!"),
		SPAN_WARNING("Your hand slips, stabbing \the [tool] into [target]'s eye!")
	)
	target.apply_damage(10, BRUTE, affected, sharp = 1)
	eyes?.take_damage(5, 0)


/decl/surgery_step/eye/cauterize
	allowed_tools = list(
		/obj/item/cautery = 100,
		/obj/item/clothing/mask/cigarette = 75,
		/obj/item/lighter = 50,
		/decl/tool/welder = 25
	)

	min_duration = 70
	max_duration = 100

/decl/surgery_step/eye/cauterize/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	return ..() && (target.op_stage.eyes > 0 || isnotnull(target.internal_organs_by_name["eyes"])) // Empty eye sockets can still be closed up.

/decl/surgery_step/eye/cauterize/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO("[user] begins to cauterize the incision around [target]'s eyes with \the [tool]."),
		SPAN_INFO("You begin to cauterize the incision around [target]'s eyes with \the [tool].")
	)

/decl/surgery_step/eye/cauterize/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/internal/eyes/eyes = target.internal_organs_by_name["eyes"]
	user.visible_message(
		SPAN_INFO_B("[user] cauterizes the incision around [target]'s eyes with \the [tool]."),
		SPAN_INFO_B("You cauterize the incision around [target]'s eyes with \the [tool].")
	)
	if(target.op_stage.eyes == 3 && isnotnull(eyes))
		target.cure_trait(/decl/trait/nearsighted)
		target.cure_trait(/decl/trait/blind)
		eyes.damage = 0
	target.op_stage.eyes = 0

/decl/surgery_step/eye/cauterize/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/internal/eyes/eyes = target.internal_organs_by_name["eyes"]
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		SPAN_WARNING("[user]'s hand slips, searing [target]'s eyes with \the [tool]!"),
		SPAN_WARNING("Your hand slips, searing [target]'s eyes with \the [tool]!")
	)
	target.apply_damage(5, BURN, affected)
	eyes?.take_damage(5, 0)