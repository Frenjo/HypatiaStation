/*
 * Changeling Powers
 *
 * Every power that a changeling is able to evolve.
 * These are shared between every changeling, so anything that's different for each one belongs on /datum/changeling.
 */
/decl/changeling_power
	var/name
	var/desc
	var/helptext = ""

	var/menu_order = null // Where this goes in the evolution menu, from lowest to highest. Powers without one can't be evolved.
	var/genome_cost = 0 // How many evolution points this costs, any that are free are given to every changeling.
	var/allow_during_lesser_form = FALSE // Whether this can still be used as a monkey.

	var/verb_path = null // The verb that uses this power, or null if it's passive.

	// What's needed to use this power.
	var/chemical_cost = 0
	var/required_dna = 0
	var/max_genetic_damage = 100
	var/max_stat = CONSCIOUS

	var/cooldown = 0 // How long the verb goes away for after being used.
	var/feedback_tag = null // What this is called in the feedback statistics.

// Returns every power that can be evolved, in the order that they're listed in the evolution menu.
/proc/get_changeling_powers()
	RETURN_TYPE(/list/decl/changeling_power)

	return get_ordered_decls(/decl/changeling_power, "menu_order")

// Uses the provided type of power, this is what every power's verb calls.
/mob/proc/use_changeling_power(power_type)
	var/decl/changeling_power/power = GET_DECL_INSTANCE(power_type)
	return power.use(src)

/*
 * use()
 *
 * Checks that the user is able to use this power, then pays for it and applies it.
 * Returns TRUE if it worked.
 */
/decl/changeling_power/proc/use(mob/living/carbon/user)
	SHOULD_NOT_OVERRIDE(TRUE)

	var/datum/changeling/changeling = get_usable_changeling(user)
	if(isnull(changeling))
		return FALSE

	var/chosen = choose_target(user, changeling)
	if(isnull(chosen))
		return FALSE
	if(get_usable_changeling(user) != changeling) // Choosing can take a while, so they might not be able to use this any more.
		return FALSE

	pay_costs(user, changeling)
	if(!apply_power(user, changeling, chosen))
		return FALSE
	if(isnotnull(feedback_tag))
		feedback_add_details("changeling_powers", feedback_tag)
	return TRUE

// Returns the provided user's changeling datum if they meet this power's requirements, or tells them why they don't.
/decl/changeling_power/proc/get_usable_changeling(mob/living/carbon/user)
	RETURN_TYPE(/datum/changeling)

	if(isnull(user?.mind) || !iscarbon(user))
		return null

	var/datum/changeling/changeling = user.mind.changeling
	if(isnull(changeling))
		TO_WORLD_LOG("[user] has the [type] verb but is not a changeling.")
		return null

	if(changeling.in_stasis)
		to_chat(user, SPAN_WARNING("We are regenerating."))
		return null
	if(user.stat > max_stat)
		to_chat(user, SPAN_WARNING("We are incapacitated."))
		return null
	if(length(changeling.absorbed_dna) < required_dna)
		to_chat(user, SPAN_WARNING("We require at least [required_dna] samples of compatible DNA."))
		return null
	if(changeling.chem_charges < chemical_cost)
		to_chat(user, SPAN_WARNING("We require at least [chemical_cost] units of chemicals to do that!"))
		return null
	if(changeling.geneticdamage > max_genetic_damage)
		to_chat(user, SPAN_WARNING("Our genomes are still reassembling. We need time to recover first."))
		return null

	return changeling

// Returns whatever the power is being used on, which is passed to apply_power(). Returning null stops it from being used.
/decl/changeling_power/proc/choose_target(mob/living/carbon/user, datum/changeling/changeling)
	return user

/decl/changeling_power/proc/pay_costs(mob/living/carbon/user, datum/changeling/changeling)
	changeling.chem_charges -= chemical_cost
	if(!cooldown)
		return

	user.verbs.Remove(verb_path)
	spawn(cooldown)
		give_verb(user) // They might not be able to use this any more.

// Gives the provided user our verb, if they have this power and are able to use it at the moment.
/decl/changeling_power/proc/give_verb(mob/user)
	var/datum/changeling/changeling = user?.mind?.changeling
	if(isnull(verb_path) || isnull(changeling) || changeling.in_stasis || !(src in changeling.purchasedpowers))
		return
	if(!allow_during_lesser_form && !user.is_person())
		return
	user.verbs.Add(verb_path)

// What the power does. Returns TRUE if it worked, but it's been paid for either way.
/decl/changeling_power/proc/apply_power(mob/living/carbon/user, datum/changeling/changeling, chosen)
	return FALSE

// Called when a changeling gains this power, which is all that passive powers do.
/decl/changeling_power/proc/on_gain(datum/changeling/changeling)
	return