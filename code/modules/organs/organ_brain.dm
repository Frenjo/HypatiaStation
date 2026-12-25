/*
 * Brains
 *
 * These are ordinary organs while they're inside of somebody, whose mind stays in their body as usual.
 * Once one is taken out, transfer_identity() moves the mind into a brain mob that's kept inside of it.
 */
/obj/item/organ/internal/brain
	name = "brain"
	organ_tag = "brain"
	organ_function = /decl/organ_function/thought
	desc = "A piece of juicy meat found in a persons head."
	icon = 'icons/obj/surgery.dmi'
	icon_state = "brain2"
	force = 1
	origin_tech = alist(/decl/tech/biotech = 3)
	parent_organ = "head"
	decays = FALSE // Otherwise cloning and man-machine interfaces would turn into a race.

	var/mob/living/brain/brainmob = null // Whoever we belonged to, or null if we're still inside of them.
	var/digital_type = null // The typepath of the synthetic brain that this becomes when it's taken out, or null if it's an ordinary one.

/obj/item/organ/internal/brain/Destroy()
	QDEL_NULL(brainmob)
	return ..()

// H can also be the brain mob of a severed head.
/obj/item/organ/internal/brain/proc/transfer_identity(mob/living/carbon/H)
	name = "[H]'s [initial(name)]"
	brainmob = new /mob/living/brain(src)
	brainmob.name = H.real_name
	brainmob.real_name = H.real_name
	brainmob.dna = H.dna.Clone()
	brainmob.timeofhostdeath = H.timeofdeath
	if(isnotnull(H.mind))
		H.mind.transfer_to(brainmob)
	to_chat(brainmob, SPAN_INFO("You feel slightly disoriented. That's normal when you're just a brain."))

// This is called once we've been taken out of somebody, and brings their mind with us.
// H can also be the brain mob of a severed head.
// Returns whatever they've ended up inside of, which isn't us if we're a synthetic brain.
/obj/item/organ/internal/brain/proc/finish_removal(mob/living/carbon/H)
	RETURN_TYPE(/obj/item)

	if(isnull(digital_type))
		transfer_identity(H)
		return src

	var/obj/item/mmi/digital/digital_brain = new digital_type(loc)
	digital_brain.transfer_identity(H)
	qdel(src)
	return digital_brain

/obj/item/organ/internal/brain/get_examine_text()
	. = ..()
	if(isnotnull(brainmob?.client))
		. += SPAN_INFO("You can feel the small spark of life still left in this one.")
	else
		. += SPAN_DEADSAY("This one seems particularly lifeless. Perhaps it will regain some of its luster later...")

/obj/item/organ/internal/brain/attack(mob/living/carbon/M, mob/living/carbon/user)
	if(!ismob(M))
		return

	add_fingerprint(user)

	if(!(user.get_target_zone() == ("head")) || !ishuman(M))
		return ..()

	if(!(locate(/obj/machinery/optable, M.loc) && M.resting) && (!(locate(/obj/structure/table/, M.loc) && M.lying) && prob(50)))
		return ..()

	if(ishuman(M) && M.are_eyes_covered())
		// you can't stab someone in the eyes wearing a mask!
		to_chat(user, SPAN_INFO("You're going to need to remove their head cover first."))
		return

//since these people will be dead M != usr

	var/mob/living/carbon/human/H = M
	if(H.brain_op_stage == 4 && H.has_organ("head"))
		if(H.species.has_digital_brain())
			to_chat(user, SPAN_WARNING("There's nothing inside of [H]'s head to connect \the [src] to."))
			return
		for(var/mob/O in viewers(M, null))
			if(O == (user || M))
				continue
			if(M == user)
				O.show_message(SPAN_WARNING("[user] inserts \the [src] into his head!"), 1)
			else
				O.show_message(SPAN_WARNING("[M] has \the [src] inserted into his head by [user]."), 1)

		if(M != user)
			to_chat(M, SPAN_WARNING("[user] inserts \the [src] into your head!"))
			to_chat(user, SPAN_WARNING("You insert \the [src] into [M]'s head!"))
		else
			to_chat(user, SPAN_WARNING("You insert \the [src] into your head!"))

		//this might actually be outdated since barring badminnery, a debrain'd body will have any client sucked out to the brain's internal mob. Leaving it anyway to be safe. --NEO
		if(M.key)//Revised. /N
			M.ghostize()

		if(isnotnull(brainmob?.mind))
			brainmob.mind.transfer_to(M)
		else if(isnotnull(brainmob))
			M.key = brainmob.key
		QDEL_NULL(brainmob)
		name = initial(name)

		user.drop_from_inventory(src)
		insert_into(H)
		H.brain_op_stage = 3
	else
		..()
	return