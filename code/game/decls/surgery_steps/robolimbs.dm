// Procedures in this file: Robotic limbs attachment, real limbs reattachment
//////////////////////////////////////////////////////////////////
//						LIMB SURGERY							//
//////////////////////////////////////////////////////////////////
/decl/surgery_step/limb
	can_infect = 0

/decl/surgery_step/limb/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	if(!hasorgans(target))
		return FALSE
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	if(!affected)
		return FALSE
	if(!(affected.status & ORGAN_DESTROYED))
		return FALSE
	if(affected.parent)
		if(affected.parent.status & ORGAN_DESTROYED)
			return FALSE
	return affected.organ_tag != "head"


/decl/surgery_step/limb/cut
	allowed_tools = list(
		/obj/item/scalpel = 100,
		/obj/item/kitchenknife = 75,
		/obj/item/shard = 50,
	)

	min_duration = 80
	max_duration = 100

/decl/surgery_step/limb/cut/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	return ..() && !(affected.status & ORGAN_CUT_AWAY)

/decl/surgery_step/limb/cut/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		SPAN_INFO("[user] starts cutting away flesh where [target]'s [affected.display_name] used to be with \the [tool]."),
		SPAN_INFO("You start cutting away flesh where [target]'s [affected.display_name] used to be with \the [tool].")
	)
	..()

/decl/surgery_step/limb/cut/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		SPAN_INFO_B("[user] cuts away flesh where [target]'s [affected.display_name] used to be with \the [tool]."),
		SPAN_INFO_B("You cut away flesh where [target]'s [affected.display_name] used to be with \the [tool].")
	)
	affected.status |= ORGAN_CUT_AWAY

/decl/surgery_step/limb/cut/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	if(affected.parent)
		affected = affected.parent
		user.visible_message(
			SPAN_WARNING("[user]'s hand slips, cutting [target]'s [affected.display_name] open!"),
			SPAN_WARNING("Your hand slips, cutting [target]'s [affected.display_name] open!")
		)
		affected.createwound(CUT, 10)


/decl/surgery_step/limb/mend
	allowed_tools = list(
		/obj/item/retractor = 100,
		/decl/tool/crowbar = 75,
		/obj/item/kitchen/utensil/fork = 50
	)

	min_duration = 80
	max_duration = 100

/decl/surgery_step/limb/mend/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	return ..() && affected.status & ORGAN_CUT_AWAY && affected.open < 3 && !(affected.status & ORGAN_ATTACHABLE)

/decl/surgery_step/limb/mend/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		SPAN_INFO("[user] begins to reposition flesh and nerve endings where where [target]'s [affected.display_name] used to be with \the [tool]."),
		SPAN_INFO("You begin repositioning flesh and nerve endings where [target]'s [affected.display_name] used to be with \the [tool].")
	)
	..()

/decl/surgery_step/limb/mend/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		SPAN_INFO_B("[user] finishes repositioning flesh and nerve endings where [target]'s [affected.display_name] used to be with \the [tool]."),
		SPAN_INFO_B("You finish repositioning flesh and nerve endings where [target]'s [affected.display_name] used to be with \the [tool].")
	)
	affected.open = 3

/decl/surgery_step/limb/mend/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	if(affected.parent)
		affected = affected.parent
		user.visible_message(
			SPAN_WARNING("[user]'s hand slips, tearing flesh on [target]'s [affected.display_name]!"),
			SPAN_WARNING("Your hand slips, tearing flesh on [target]'s [affected.display_name]!")
		)
		target.apply_damage(10, BRUTE, affected, sharp = 1)


/decl/surgery_step/limb/prepare
	allowed_tools = list(
		/obj/item/cautery = 100,
		/obj/item/clothing/mask/cigarette = 75,
		/obj/item/lighter = 50,
		/decl/tool/welder = 25
	)

	min_duration = 60
	max_duration = 70

/decl/surgery_step/limb/prepare/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	return ..() && affected.open == 3

/decl/surgery_step/limb/prepare/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		SPAN_INFO("[user] starts adjusting the area around [target]'s [affected.display_name] with \the [tool]."),
		SPAN_INFO("You start adjusting the area around [target]'s [affected.display_name] with \the [tool].")
	)
	..()

/decl/surgery_step/limb/prepare/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		SPAN_INFO_B("[user] finishes adjusting the area around [target]'s [affected.display_name] with \the [tool]."),
		SPAN_INFO_B("You finish adjusting the area around [target]'s [affected.display_name] with \the [tool].")
	)
	affected.status |= ORGAN_ATTACHABLE
	affected.amputated = 1
	affected.setAmputatedTree()
	affected.open = 0

/decl/surgery_step/limb/prepare/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	if(affected.parent)
		affected = affected.parent
		user.visible_message(
			SPAN_WARNING("[user]'s hand slips, searing [target]'s [affected.display_name]!"),
			SPAN_WARNING("Your hand slips, searing [target]'s [affected.display_name]!")
		)
		target.apply_damage(10, BRUTE, affected, sharp = 1)


/decl/surgery_step/limb/attach
	min_duration = 80
	max_duration = 100

/decl/surgery_step/limb/attach/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	return ..() && affected.status & ORGAN_ATTACHABLE

/decl/surgery_step/limb/attach/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		SPAN_INFO("[user] starts attaching \the [tool] where [target]'s [affected.display_name] used to be."),
		SPAN_INFO("You start attaching \the [tool] where [target]'s [affected.display_name] used to be.")
	)

/decl/surgery_step/limb/attach/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		SPAN_WARNING("[user]'s hand slips, damaging connectors on [target]'s [affected.display_name]!"),
		SPAN_WARNING("Your hand slips, damaging connectors on [target]'s [affected.display_name]!")
	)
	target.apply_damage(10, BRUTE, affected)


/decl/surgery_step/limb/attach/robotic
	allowed_tools = list(/obj/item/robot_part = 100)

/decl/surgery_step/limb/attach/robotic/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/robot_part/p = tool
	if(p.part)
		if(!(target_zone in p.part))
			return FALSE
	return ..()

/decl/surgery_step/limb/attach/robotic/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/robot_part/L = tool
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		SPAN_INFO_B("[user] attaches \the [tool] where [target]'s [affected.display_name] used to be."),
		SPAN_INFO_B("You attach \the [tool] where [target]'s [affected.display_name] used to be.")
	)
	affected.germ_level = 0
	affected.robotize()
	if(L.sabotaged)
		affected.sabotaged = 1
	else
		affected.sabotaged = 0
	target.update_body()
	target.updatehealth()
	target.UpdateDamageIcon()
	qdel(tool)


// This doesn't have to be the limb that they lost, any real one will do as long as it goes there.
/decl/surgery_step/limb/attach/real
	allowed_tools = list(/obj/item/organ/external = 100)

/decl/surgery_step/limb/attach/real/prepare(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/external/limb = tool
	if(limb.organ_tag != target_zone)
		to_chat(user, SPAN_WARNING("That's not where \the [limb] should go."))
		return FALSE
	if(HAS_SPECIES_FLAGS(target.species, SPECIES_FLAG_IS_SYNTHETIC))
		to_chat(user, SPAN_WARNING("There's nothing on [target] for \the [limb] to join on to."))
		return FALSE
	if(limb.is_rotten())
		to_chat(user, SPAN_WARNING("\The [limb] is too far gone to be any use."))
		return FALSE
	return TRUE

/decl/surgery_step/limb/attach/real/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	if(!can_use(user, target, target_zone, tool)) // Somebody else got there first.
		return
	var/obj/item/organ/external/limb = tool
	user.visible_message(
		SPAN_INFO_B("[user] attaches \the [limb] where [target]'s [limb.display_name] used to be."),
		SPAN_INFO_B("You attach \the [limb] where [target]'s [limb.display_name] used to be.")
	)
	user.drop_from_inventory(limb)
	limb.insert_into(target)