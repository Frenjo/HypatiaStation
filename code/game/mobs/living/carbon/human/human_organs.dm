/mob/living/carbon/human/proc/is_mindshield_implanted()
	for(var/L in contents)
		if(istype(L, /obj/item/implant/mindshield))
			for(var/obj/item/organ/external/O in organs)
				if(L in O.implants)
					return TRUE
	return FALSE

/mob/living/carbon/human/proc/is_loyalty_implanted()
	for(var/L in contents)
		if(istype(L, /obj/item/implant/loyalty))
			for(var/obj/item/organ/external/O in organs)
				if(L in O.implants)
					return TRUE
	return FALSE

/mob/living/carbon/human/proc/is_lung_ruptured()
	var/obj/item/organ/internal/L = get_organ_by_function(/decl/organ_function/breathing)
	return L?.is_bruised()

/mob/living/carbon/human/proc/rupture_lung()
	var/obj/item/organ/internal/L = get_organ_by_function(/decl/organ_function/breathing)

	if(isnotnull(L) && !L.is_bruised())
		src.custom_pain("You feel a stabbing pain in your chest!", 1)
		L.damage = L.min_bruised_damage

/mob/living/carbon/human/get_visible_implants(class = 0)
	var/list/visible_implants = list()
	for(var/obj/item/organ/external/organ in src.organs)
		for(var/obj/item/O in organ.implants)
			if(!istype(O,/obj/item/implant) && O.w_class > class)
				visible_implants += O

	return(visible_implants)

/mob/living/carbon/human/on_object_yanked(obj/item/object)
	var/obj/item/organ/external/affected = null
	for(var/obj/item/organ/external/limb in organs) // Find the limb that it's stuck in.
		if(object in limb.implants)
			affected = limb

	affected.implants.Remove(object)
	shock_stage += 10
	bloody_hands(src)

	//if(prob(10)) //I'M SO ANEMIC I COULD JUST -DIE-.
	if(prob(40)) //I'M SO ANEMIC I COULD JUST -DIE-.
		affected.wounds.Add(new /datum/wound/internal_bleeding(15))
		custom_pain("Something tears wetly in your [affected.display_name] as [object] is pulled free!", 1)

/mob/living/carbon/human/proc/handle_embedded_objects()
	for(var/obj/item/organ/external/organ in src.organs)
		if(organ.status & ORGAN_SPLINTED) //Splints prevent movement.
			continue
		for(var/obj/item/O in organ.implants)
			if(!istype(O, /obj/item/implant) && prob(5)) //Moving with things stuck in you could be bad.
				// All kinds of embedded objects cause bleeding.
				var/msg = null
				switch(rand(1, 3))
					if(1)
						msg = SPAN_WARNING("A spike of pain jolts your [organ.display_name] as you bump [O] inside.")
					if(2)
						msg = SPAN_WARNING("Your movement jostles [O] in your [organ.display_name] painfully.")
					if(3)
						msg = SPAN_WARNING("[O] in your [organ.display_name] twists painfully as you move.")
				to_chat(src, msg)

				organ.take_damage(rand(1, 3), 0, 0)
				if(!(organ.status & ORGAN_ROBOT)) //There is no blood in protheses.
					organ.status |= ORGAN_BLEEDING
					src.adjustToxLoss(rand(1, 3))

// Gives us back any internal organs that our species should have but we've lost, such as a removed brain.
/mob/living/carbon/human/proc/restore_internal_organs()
	for_no_type_check(var/obj/item/organ/internal/organ_type, species.organ_types)
		if(isnull(internal_organs_by_name[initial(organ_type.organ_tag)]))
			new organ_type(src)
	if(brain_op_stage == 4)
		brain_op_stage = 0

/mob/living/carbon/human/take_brain(atom/new_loc)
	var/obj/item/organ/internal/brain/brain = internal_organs_by_name["brain"]
	if(isnull(brain))
		return isnull(species.organ_types_by_tag["brain"]) ? ..() : null
	brain_op_stage = 4
	brain.remove()
	brain.forceMove(new_loc)
	return brain

/mob/living/carbon/human/is_own_organ(obj/item/organ/item)
	return istype(item) && item.owner == src

// Our organs can only be taken out of us by surgery.
/mob/living/carbon/human/drop_from_inventory(obj/item/item, atom/destination = null)
	return is_own_organ(item) ? FALSE : ..()

/mob/living/carbon/human/get_contents()
	return ..() - internal_organs - organs

/mob/living/carbon/human/has_brain()
	return isnotnull(get_organ_by_function(/decl/organ_function/thought))