//Transform into a monkey.
/decl/changeling_power/lesser_form
	name = "Lesser Form"
	desc = "We debase ourselves and become lesser.  We become a monkey."

	menu_order = 6
	genome_cost = 1
	verb_path = /mob/proc/changeling_lesser_form

	chemical_cost = 1
	max_genetic_damage = 0

	feedback_tag = "LF"

/mob/proc/changeling_lesser_form()
	set category = PANEL_CHANGELING
	set name = "Lesser Form (1)"

	use_changeling_power(/decl/changeling_power/lesser_form)

/decl/changeling_power/lesser_form/choose_target(mob/living/carbon/user, datum/changeling/changeling)
	if(user.has_brain_worms())
		to_chat(user, SPAN_WARNING("We cannot perform this ability at the present time!"))
		return null
	return user

//TODO replace with monkeyize proc
/decl/changeling_power/lesser_form/apply_power(mob/living/carbon/user, datum/changeling/changeling, chosen)
	user.remove_changeling_powers()
	user.visible_message(SPAN_WARNING("[user] transforms!"))
	changeling.geneticdamage = 30
	to_chat(user, SPAN_WARNING("Our genes cry out!"))

	var/list/obj/item/implant/implants = get_implants(user)
	play_animation(user, "h2monkey")

	var/mob/living/carbon/primitive/monkey/new_body = new /mob/living/carbon/primitive/monkey(user)
	new_body.dna = user.dna.Clone()
	user.dna = null

	for(var/obj/item/dropped_item in user)
		user.drop_from_inventory(dropped_item)
	for(var/obj/leftover in user)
		qdel(leftover)

	new_body.forceMove(user.loc)
	new_body.name = "monkey ([copytext(md5(user.real_name), 2, 6)])"
	new_body.a_intent = INTENT_HARM
	copy_condition(user, new_body, implants)

	user.mind.transfer_to(new_body) // This also gives them their powers back.
	qdel(user)
	return TRUE

//Try to preserve implants.
/decl/changeling_power/lesser_form/proc/get_implants(mob/living/carbon/user)
	RETURN_TYPE(/list/obj/item/implant)

	. = list()
	for(var/obj/item/implant/implant in user)
		. += implant

// Hides the provided user, then waits while the provided animation plays where they were.
/decl/changeling_power/lesser_form/proc/play_animation(mob/living/carbon/user, animation_state)
	user.monkeyizing = TRUE
	user.canmove = FALSE
	user.icon = null
	user.cut_overlays()
	user.invisibility = INVISIBILITY_MAXIMUM

	var/atom/movable/overlay/animation = new /atom/movable/overlay(user.loc)
	animation.icon_state = "blank"
	animation.icon = 'icons/mob/mob.dmi'
	animation.master = user
	flick(animation_state, animation)
	sleep(48)
	qdel(animation)

// Gives the new body the old one's damage and implants.
/decl/changeling_power/lesser_form/proc/copy_condition(mob/living/carbon/old_body, mob/living/carbon/new_body, list/obj/item/implant/implants)
	new_body.setToxLoss(old_body.getToxLoss())
	new_body.adjustBruteLoss(old_body.getBruteLoss())
	new_body.setOxyLoss(old_body.getOxyLoss())
	new_body.adjustFireLoss(old_body.getFireLoss())
	new_body.stat = old_body.stat
	for_no_type_check(var/obj/item/implant/implant, implants)
		implant.forceMove(new_body)
		implant.implanted = new_body

//Transform into a human
// Every changeling has this from the start, so it isn't in the evolution menu.
/decl/changeling_power/lesser_form/revert
	name = "Transform"
	desc = null

	menu_order = null
	genome_cost = 0
	allow_during_lesser_form = TRUE
	verb_path = /mob/proc/changeling_lesser_transform

	required_dna = 1

	feedback_tag = "LFT"

/mob/proc/changeling_lesser_transform()
	set category = PANEL_CHANGELING
	set name = "Transform (1)"

	use_changeling_power(/decl/changeling_power/lesser_form/revert)

/decl/changeling_power/lesser_form/revert/give_verb(mob/user)
	if(isprimitive(user)) // It's only any use as a monkey.
		..()

/decl/changeling_power/lesser_form/revert/choose_target(mob/living/carbon/user, datum/changeling/changeling)
	return changeling.choose_dna(user)

/decl/changeling_power/lesser_form/revert/apply_power(mob/living/carbon/user, datum/changeling/changeling, datum/dna/chosen_dna)
	user.remove_changeling_powers()
	user.visible_message(SPAN_WARNING("[user] transforms!"))
	user.dna = chosen_dna.Clone()

	var/list/obj/item/implant/implants = get_implants(user)
	play_animation(user, "monkey2h")

	for(var/obj/item/dropped_item in user)
		user.u_equip(dropped_item)
		user.client?.screen.Remove(dropped_item)
		if(isnotnull(dropped_item))
			dropped_item.forceMove(user.loc)
			dropped_item.dropped(user)
			dropped_item.reset_plane_and_layer()

	var/mob/living/carbon/human/new_body = new /mob/living/carbon/human(user)
	new_body.gender = user.dna.GetUIState(DNA_UI_GENDER) ? FEMALE : MALE
	new_body.dna = user.dna.Clone()
	user.dna = null
	new_body.real_name = chosen_dna.real_name

	for(var/obj/leftover in user)
		qdel(leftover)

	new_body.forceMove(user.loc)
	new_body.UpdateAppearance()
	domutcheck(new_body, null)
	copy_condition(user, new_body, implants)

	user.mind.transfer_to(new_body)
	qdel(user)
	return TRUE