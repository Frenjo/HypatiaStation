//Fake our own death and fully heal. You will appear to be dead but regenerate fully after a short delay.
/decl/changeling_power/regenerative_stasis
	name = "Regenerative Stasis"
	desc = "We become weakened to a death-like state, where we will rise again from death."
	helptext = "Can be used before or after death. Duration varies greatly."

	menu_order = 3
	allow_during_lesser_form = TRUE
	verb_path = /mob/proc/changeling_fakedeath

	chemical_cost = 20
	required_dna = 1
	max_stat = DEAD

	feedback_tag = "FD"

/mob/proc/changeling_fakedeath()
	set category = PANEL_CHANGELING
	set name = "Regenerative Stasis (20)"

	use_changeling_power(/decl/changeling_power/regenerative_stasis)

/decl/changeling_power/regenerative_stasis/choose_target(mob/living/carbon/user, datum/changeling/changeling)
	if(!user.stat && alert(user, "Are we sure we wish to fake our death?", , "Yes", "No") == "No") //Confirmation for living changelings if they want to fake their death
		return null
	return user

// The chemicals are only used once we wake up again.
/decl/changeling_power/regenerative_stasis/pay_costs(mob/living/carbon/user, datum/changeling/changeling)
	return

/decl/changeling_power/regenerative_stasis/apply_power(mob/living/carbon/user, datum/changeling/changeling, chosen)
	to_chat(user, SPAN_NOTICE("We will attempt to regenerate our form."))

	user.status_flags |= FAKEDEATH //play dead
	user.update_canmove()
	user.remove_changeling_powers()
	changeling.in_stasis = TRUE

	user.emote("gasp")
	user.tod = worldtime2text()

	spawn(rand(800, 2000))
		regenerate(user, changeling)
	return TRUE

/decl/changeling_power/regenerative_stasis/proc/regenerate(mob/living/carbon/user, datum/changeling/changeling)
	if(!changeling?.in_stasis || user?.mind?.changeling != changeling) // They aren't in stasis any more.
		return

	// charge the changeling chemical cost for stasis, or as much of it as they still have
	changeling.chem_charges = max(changeling.chem_charges - chemical_cost, 0)

	// restore us to health
	user.revive()

	// remove our fake death flag and let us move again
	changeling.end_stasis(user)

	// re-add out changeling powers
	user.make_changeling()

	// sending display messages
	to_chat(user, SPAN_NOTICE("We have regenerated."))
	user.visible_message(SPAN_WARNING("[user] appears to wake from the dead, having healed all wounds."))