/obj/item/stack/medical/splint
	name = "medical splints"
	singular_name = "medical splint"
	icon_state = "splint"
	amount = 5
	max_amount = 5

/obj/item/stack/medical/splint/attack(mob/living/carbon/M, mob/user)
	if(..())
		return TRUE

	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		var/obj/item/organ/external/affecting = H.get_organ(user.get_target_zone())
		var/limb = affecting.display_name
		if(!(affecting.organ_tag == "l_arm" || affecting.organ_tag == "r_arm" || affecting.organ_tag == "l_leg" || affecting.organ_tag == "r_leg"))
			to_chat(user, SPAN_WARNING("You can't apply a splint there!"))
			return
		if(affecting.status & ORGAN_SPLINTED)
			to_chat(user, SPAN_WARNING("[M]'s [limb] is already splinted!"))
			return
		if(M != user)
			user.visible_message(
				SPAN_WARNING("[user] starts to apply \the [src] to [M]'s [limb]."),
				SPAN_WARNING("You start to apply \the [src] to [M]'s [limb]."),
				SPAN_WARNING("You hear something being wrapped.")
			)
		else
			if((!user.hand && affecting.organ_tag == "r_arm") || (user.hand && affecting.organ_tag == "l_arm"))
				to_chat(user, SPAN_WARNING("You can't apply a splint to the arm you're using!"))
				return
			user.visible_message(
				SPAN_WARNING("[user] starts to apply \the [src] to their [limb]."),
				SPAN_WARNING("You start to apply \the [src] to your [limb]."),
				SPAN_WARNING("You hear something being wrapped.")
			)
		if(do_after(user, 50))
			if(M != user)
				user.visible_message(
					SPAN_WARNING("[user] finishes applying \the [src] to [M]'s [limb]."),
					SPAN_WARNING("You finish applying \the [src] to [M]'s [limb]."),
					SPAN_WARNING("You hear something being wrapped.")
				)
			else
				if(prob(25))
					user.visible_message(
						SPAN_WARNING("[user] successfully applies \the [src] to their [limb]."),
						SPAN_WARNING("You successfully apply \the [src] to your [limb]."),
						SPAN_WARNING("You hear something being wrapped.")
					)
				else
					user.visible_message(
						SPAN_WARNING("[user] fumbles \the [src]."),
						SPAN_WARNING("You fumble \the [src]."),
						SPAN_WARNING("You hear something being wrapped.")
					)
					return
			affecting.status |= ORGAN_SPLINTED
			use(1)
		return