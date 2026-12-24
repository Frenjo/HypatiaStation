// Procedures in this file: Brain extraction. Brain fixing.
//////////////////////////////////////////////////////////////////
//						BRAIN SURGERY							//
//////////////////////////////////////////////////////////////////
/decl/surgery_step/brain
	priority = 2
	blood_level = 1

/decl/surgery_step/brain/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	return target_zone == "head" && hasorgans(target)


/decl/surgery_step/brain/saw_skull
	allowed_tools = list(
		/obj/item/circular_saw = 100,
		/obj/item/hatchet = 75
	)

	min_duration = 50
	max_duration = 70

/decl/surgery_step/brain/saw_skull/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	return ..() && target_zone == "head" && target.brain_op_stage == 1

/decl/surgery_step/brain/saw_skull/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO("[user] begins to cut through [target]'s skull with \the [tool]."),
		SPAN_INFO("You begin to cut through [target]'s skull with \the [tool].")
	)
	..()

/decl/surgery_step/brain/saw_skull/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO_B("[user] cuts [target]'s skull open with \the [tool]."),
		SPAN_INFO_B("You cuts [target]'s skull open with \the [tool].")
	)
	target.brain_op_stage = 2

/decl/surgery_step/brain/saw_skull/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_WARNING("[user]'s hand slips, cracking [target]'s skull with \the [tool]!"),
		SPAN_WARNING("Your hand slips, cracking [target]'s skull with \the [tool]!")
	)
	target.apply_damage(max(10, tool.force), BRUTE, "head")


/decl/surgery_step/brain/cut_brain
	allowed_tools = list(
		/obj/item/scalpel = 100,
		/obj/item/kitchenknife = 75,
		/obj/item/shard = 50,
	)

	min_duration = 80
	max_duration = 100

/decl/surgery_step/brain/cut_brain/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	return ..() && target.brain_op_stage == 2

/decl/surgery_step/brain/cut_brain/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO("[user] starts separating connections to [target]'s brain with \the [tool]."),
		SPAN_INFO("You start separating connections to [target]'s brain with \the [tool].")
	)
	..()

/decl/surgery_step/brain/cut_brain/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO_B("[user] separates connections to [target]'s brain with \the [tool]."),
		SPAN_INFO_B("You separate connections to [target]'s brain with \the [tool].")
	)
	target.brain_op_stage = 3

/decl/surgery_step/brain/cut_brain/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_WARNING("[user]'s hand slips, cutting a vein in [target]'s brain with \the [tool]!"),
		SPAN_WARNING("Your hand slips, cutting a vein in [target]'s brain with \the [tool]!")
	)
	target.apply_damage(50, BRUTE, "head", 1, sharp = 1)


/decl/surgery_step/brain/saw_spine
	allowed_tools = list(
		/obj/item/circular_saw = 100,
		/obj/item/hatchet = 75
	)

	min_duration = 50
	max_duration = 70

/decl/surgery_step/brain/saw_spine/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	return ..() && target.brain_op_stage == 3

/decl/surgery_step/brain/saw_spine/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO("[user] starts separating [target]'s brain from \his spine with \the [tool]."),
		SPAN_INFO("You start separating [target]'s brain from spine with \the [tool].")
	)
	..()

/decl/surgery_step/brain/saw_spine/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO_B("[user] separates [target]'s brain from \his spine with \the [tool]."),
		SPAN_INFO_B("You separate [target]'s brain from spine with \the [tool].")
	)

	var/mob/living/simple/borer/borer = target.has_brain_worms()

	if(borer)
		borer.detatch() //Should remove borer if the brain is removed - RR

	user.attack_log += "\[[time_stamp()]\]<font color='red'> Debrained [target.name] ([target.ckey]) with [tool.name] (INTENT: [uppertext(user.a_intent)])</font>"
	target.attack_log += "\[[time_stamp()]\]<font color='orange'> Debrained by [user.name] ([user.ckey]) with [tool.name] (INTENT: [uppertext(user.a_intent)])</font>"
	msg_admin_attack("[user.name] ([user.ckey]) debrained [target.name] ([target.ckey]) with [tool.name] (INTENT: [uppertext(user.a_intent)]) (<A href='byond://?_src_=holder;adminplayerobservecoodjump=1;X=[user.x];Y=[user.y];Z=[user.z]'>JMP</a>)")

	var/obj/item/organ/internal/brain/sponge = target.take_brain(target.loc)
	sponge?.finish_removal(target)

	// Synthetic bodies keep running without a brain, the same as when they've lost their head.
	if(!HAS_SPECIES_FLAGS(target.species, SPECIES_FLAG_IS_SYNTHETIC))
		target.death()//You want them to die after the brain was transferred, so not to trigger client death() twice.

/decl/surgery_step/brain/saw_spine/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_WARNING("[user]'s hand slips, cutting a vein in [target]'s brain with \the [tool]!"),
		SPAN_WARNING("Your hand slips, cutting a vein in [target]'s brain with \the [tool]!")
	)
	target.apply_damage(30, BRUTE, "head", 1, sharp = 1)
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		H.bloody_body(target)
		H.bloody_hands(target, 0)


// This puts a synthetic brain back into a synthetic body, see /obj/item/organ/internal/brain/attack() for ordinary ones.
/decl/surgery_step/brain/insert_digital
	allowed_tools = list(/obj/item/mmi/digital = 100)
	blood_level = 0

	min_duration = 80
	max_duration = 100

/decl/surgery_step/brain/insert_digital/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	if(!..() || target.brain_op_stage != 4 || !target.species.has_digital_brain())
		return FALSE
	return target.has_organ("head") && !target.has_brain()

/decl/surgery_step/brain/insert_digital/prepare(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/mmi/digital/digital_brain = tool
	if(isnull(digital_brain.brainmob.mind))
		to_chat(user, SPAN_WARNING("\The [digital_brain] is completely inactive, so it wouldn't do anything."))
		return FALSE
	if(target.stat == DEAD)
		to_chat(user, SPAN_WARNING("[target]'s body has shut down for good, so \the [digital_brain] wouldn't do anything."))
		return FALSE
	return TRUE

/decl/surgery_step/brain/insert_digital/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO("[user] starts connecting \the [tool] inside of [target]'s head."),
		SPAN_INFO("You start connecting \the [tool] inside of [target]'s head.")
	)
	..()

/decl/surgery_step/brain/insert_digital/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	if(target.has_brain()) // Somebody else got there first.
		return
	user.visible_message(
		SPAN_INFO_B("[user] connects \the [tool] inside of [target]'s head."),
		SPAN_INFO_B("You connect \the [tool] inside of [target]'s head.")
	)

	var/obj/item/mmi/digital/digital_brain = tool
	user.drop_from_inventory(digital_brain)
	digital_brain.insert_into(target)

	user.attack_log += "\[[time_stamp()]\]<font color='red'> Put a brain into [target.name] ([target.ckey]) (INTENT: [uppertext(user.a_intent)])</font>"
	target.attack_log += "\[[time_stamp()]\]<font color='orange'> Had a brain put in by [user.name] ([user.ckey]) (INTENT: [uppertext(user.a_intent)])</font>"

/decl/surgery_step/brain/insert_digital/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_WARNING("[user]'s hand slips, bashing the inside of [target]'s head with \the [tool]!"),
		SPAN_WARNING("Your hand slips, bashing the inside of [target]'s head with \the [tool]!")
	)
	target.apply_damage(10, BRUTE, "head")


//////////////////////////////////////////////////////////////////
//				BRAIN DAMAGE FIXING								//
//////////////////////////////////////////////////////////////////
/decl/surgery_step/brain/bone_chips
	allowed_tools = list(
		/obj/item/hemostat = 100,
		/decl/tool/wirecutters = 75,
		/obj/item/kitchen/utensil/fork = 20
	)

	min_duration = 80
	max_duration = 100

/decl/surgery_step/brain/bone_chips/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	return ..() && target.brain_op_stage == 2

/decl/surgery_step/brain/bone_chips/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO("[user] starts taking bone chips out of [target]'s brain with \the [tool]."),
		SPAN_INFO("You start taking bone chips out of [target]'s brain with \the [tool].")
	)
	..()

/decl/surgery_step/brain/bone_chips/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO_B("[user] takes out all the bone chips in [target]'s brain with \the [tool]."),
		SPAN_INFO_B("You take out all the bone chips in [target]'s brain with \the [tool].")
	)
	target.brain_op_stage = 3

/decl/surgery_step/brain/bone_chips/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_WARNING("[user]'s hand slips, jabbing \the [tool] in [target]'s brain!"),
		SPAN_WARNING("Your hand slips, jabbing \the [tool] in [target]'s brain!")
	)
	target.apply_damage(30, BRUTE, "head", 1, sharp = 1)


/decl/surgery_step/brain/hematoma
	allowed_tools = list(
		/obj/item/FixOVein = 100,
		/decl/tool/cable_coil = 75
	)

	min_duration = 90
	max_duration = 110

/decl/surgery_step/brain/hematoma/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
		return ..() && target.brain_op_stage == 3

/decl/surgery_step/brain/hematoma/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO("[user] starts mending hematoma in [target]'s brain with \the [tool]."),
		SPAN_INFO("You start mending hematoma in [target]'s brain with \the [tool].")
	)
	..()

/decl/surgery_step/brain/hematoma/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_INFO_B("[user] mends hematoma in [target]'s brain with \the [tool]."),
		SPAN_INFO_B("You mend hematoma in [target]'s brain with \the [tool].")
	)
	var/obj/item/organ/internal/brain/sponge = target.internal_organs_by_name["brain"]
	if(sponge)
		sponge.damage = 0

/decl/surgery_step/brain/hematoma/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_WARNING("[user]'s hand slips, bruising [target]'s brain with \the [tool]!"),
		SPAN_WARNING("Your hand slips, bruising [target]'s brain with \the [tool]!")
	)
	target.apply_damage(20, BRUTE, "head", 1, sharp = 1)