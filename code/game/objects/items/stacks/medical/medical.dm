/obj/item/stack/medical
	name = "medical pack"
	singular_name = "medical pack"
	icon = 'icons/obj/items/stacks/medical.dmi'
	amount = 5
	max_amount = 5
	w_class = WEIGHT_CLASS_TINY
	throw_speed = 4
	throw_range = 20

	var/heal_brute = 0
	var/heal_burn = 0

/obj/item/stack/medical/attack(mob/living/carbon/M, mob/user)
	if(!istype(M))
		to_chat(user, SPAN_WARNING("\The [src] cannot be applied to [M]!"))
		return TRUE

	if(!user.is_advanced_tool_user())
		FEEDBACK_NOT_ENOUGH_DEXTERITY(user)
		return TRUE

	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		var/obj/item/organ/external/affecting = H.get_organ(user.get_target_zone())

		if(affecting.display_name == "head")
			if(isnotnull(H.head) && istype(H.head, /obj/item/clothing/head/helmet/space))
				to_chat(user, SPAN_WARNING("You can't apply [src] through [H.head]!"))
				return TRUE
		else
			if(isnotnull(H.wear_suit) && istype(H.wear_suit, /obj/item/clothing/suit/space))
				to_chat(user, SPAN_WARNING("You can't apply [src] through [H.wear_suit]!"))
				return TRUE

		if(affecting.status & ORGAN_ROBOT)
			to_chat(user, SPAN_WARNING("This isn't useful at all on a robotic limb..."))
			return TRUE

		H.UpdateDamageIcon()

	else
		M.heal_organ_damage(src.heal_brute / 2, src.heal_burn / 2)
		user.visible_message(
			SPAN_INFO("[M] has been applied with [src] by [user]."),
			SPAN_INFO("You apply \the [src] to [M].")
		)
		use(1)
	M.updatehealth()