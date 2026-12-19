//Absorbs the victim's DNA making them uncloneable. Requires a strong grip on the victim.
//Doesn't cost anything as it's the most basic ability.
/decl/changeling_power/absorb_dna
	name = "Absorb DNA"
	desc = "Permits us to syphon the DNA from a human. They become one with us, and we become stronger."

	menu_order = 1
	verb_path = /mob/proc/changeling_absorb_dna

/mob/proc/changeling_absorb_dna()
	set category = PANEL_CHANGELING
	set name = "Absorb DNA"

	use_changeling_power(/decl/changeling_power/absorb_dna)

/decl/changeling_power/absorb_dna/choose_target(mob/living/carbon/user, datum/changeling/changeling)
	var/obj/item/grab/grab = user.get_active_hand()
	if(!istype(grab))
		to_chat(user, SPAN_WARNING("We must be grabbing a creature in our active hand to absorb them."))
		return null

	var/mob/living/carbon/human/victim = grab.affecting
	if(!istype(victim))
		to_chat(user, SPAN_WARNING("[victim] is not compatible with our biology."))
		return null
	if(MUTATION_NO_CLONE in victim.mutations)
		to_chat(user, SPAN_WARNING("This creature's DNA is ruined beyond useability!"))
		return null
	if(!grab.state == GRAB_KILL)
		to_chat(user, SPAN_WARNING("We must have a tighter grip to absorb this creature."))
		return null
	if(changeling.isabsorbing)
		to_chat(user, SPAN_WARNING("We are already absorbing!"))
		return null
	return victim

/decl/changeling_power/absorb_dna/apply_power(mob/living/carbon/user, datum/changeling/changeling, mob/living/carbon/human/victim)
	changeling.isabsorbing = TRUE
	for(var/stage in 1 to 3)
		switch(stage)
			if(1)
				to_chat(user, SPAN_NOTICE("This creature is compatible. We must hold still..."))
			if(2)
				to_chat(user, SPAN_NOTICE("We extend a proboscis."))
				user.visible_message(SPAN_WARNING("[user] extends a proboscis!"))
			if(3)
				to_chat(user, SPAN_NOTICE("We stab [victim] with the proboscis."))
				user.visible_message(SPAN_DANGER("[user] stabs [victim] with the proboscis!"))
				to_chat(victim, SPAN_DANGER("You feel a sharp stabbing pain!"))
				var/datum/organ/external/affecting = victim.get_organ(user.zone_sel.selecting)
				if(affecting.take_damage(39, 0, 1, 0, "large organic needle"))
					victim.UpdateDamageIcon()
					continue

		feedback_add_details("changeling_powers", "A[stage]")
		if(!do_mob(user, victim, 150))
			to_chat(user, SPAN_WARNING("Our absorption of [victim] has been interrupted!"))
			changeling.isabsorbing = FALSE
			return FALSE

	to_chat(user, SPAN_NOTICE("We have absorbed [victim]!"))
	user.visible_message(SPAN_DANGER("[user] sucks the fluids from [victim]!"))
	to_chat(victim, SPAN_DANGER("You have been absorbed by the changeling!"))

	victim.dna.real_name = victim.real_name //Set this again, just to be sure that it's properly set.
	changeling.absorbed_dna |= victim.dna
	if(user.nutrition < 400)
		user.nutrition = min((user.nutrition + victim.nutrition), 400)
	changeling.chem_charges += 10
	changeling.geneticpoints += 2

	if(isnotnull(victim.mind?.changeling))
		absorb_changeling(user, changeling, victim.mind.changeling)

	changeling.absorbedcount++
	changeling.isabsorbing = FALSE

	victim.death(0)
	victim.Drain()
	return TRUE

//steal all their loot
/decl/changeling_power/absorb_dna/proc/absorb_changeling(mob/living/carbon/user, datum/changeling/changeling, datum/changeling/victim)
	if(isnotnull(victim.absorbed_dna))
		for_no_type_check(var/datum/dna/absorbed_dna, victim.absorbed_dna)
			if(absorbed_dna in changeling.absorbed_dna)
				continue
			changeling.absorbed_dna.Add(absorbed_dna)
			changeling.absorbedcount++
		victim.absorbed_dna.len = 1

	for_no_type_check(var/decl/changeling_power/power, victim.purchasedpowers)
		if(power in changeling.purchasedpowers)
			continue
		changeling.purchasedpowers.Add(power)
		power.on_gain(changeling)
		if(isnotnull(power.verb_path))
			user.make_changeling()

	changeling.chem_charges += victim.chem_charges
	changeling.geneticpoints += victim.geneticpoints
	victim.chem_charges = 0
	victim.geneticpoints = 0
	victim.absorbedcount = 0