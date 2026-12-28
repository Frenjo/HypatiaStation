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

	// The button that uses this power.
	var/button_icon_state = null // This is from changeling_action.dmi. Passive powers don't have one.
	var/button_name = null // What the button is called, if it isn't the same as the power.
	var/aimed = FALSE // Whether this is used by clicking on somebody.

	// What's needed to use this power.
	var/chemical_cost = 0
	var/required_dna = 0
	var/max_genetic_damage = 100
	var/max_stat = CONSCIOUS

	var/cooldown = 0 // How long it takes until this can be used again.
	var/feedback_tag = null // What this is called in the feedback statistics.

// Returns every power that can be evolved, in the order that they're listed in the evolution menu.
/proc/get_changeling_powers()
	RETURN_TYPE(/list/decl/changeling_power)

	return get_ordered_decls(/decl/changeling_power, "menu_order")

// Returns the reason why the provided user can't use this power at the moment, or null if they can.
/decl/changeling_power/proc/get_problem(mob/living/carbon/user, datum/changeling/changeling)
	if(changeling.in_stasis)
		return "We are regenerating."
	if(user.stat > max_stat)
		return "We are incapacitated."
	if(length(changeling.absorbed_dna) < required_dna)
		return "We require at least [required_dna] samples of compatible DNA."
	if(changeling.chem_charges < chemical_cost)
		return "We require at least [chemical_cost] units of chemicals to do that!"
	if(changeling.geneticdamage > max_genetic_damage)
		return "Our genomes are still reassembling. We need time to recover first."
	return null

// Returns TRUE if this power is currently turned on, which gives its button a green border.
/decl/changeling_power/proc/is_active(mob/living/carbon/user, datum/changeling/changeling)
	return FALSE

// Called before the user starts aiming, for anything which they have to choose first. Returns FALSE if they decide not to.
/decl/changeling_power/proc/choose_before_aiming(mob/living/carbon/user, datum/changeling/changeling)
	return TRUE

// Returns the reason why this can't be used on somebody that the user clicked, or null if it can.
/decl/changeling_power/proc/get_aim_problem(mob/living/carbon/user, datum/changeling/changeling, mob/living/carbon/chosen)
	return null

// Returns whatever the power is being used on, which is passed to apply_power(). Returning null stops it from being used.
/decl/changeling_power/proc/choose_target(mob/living/carbon/user, datum/changeling/changeling)
	return user

/decl/changeling_power/proc/pay_costs(mob/living/carbon/user, datum/changeling/changeling)
	changeling.chem_charges -= chemical_cost

// Gives the provided user the button for this power, if they're able to use it in their current form.
// If update_buttons is FALSE then update_action_buttons() needs to be called on them afterwards.
/decl/changeling_power/proc/give_button(mob/living/user, update_buttons = TRUE)
	if(isnull(button_icon_state) || !iscarbon(user))
		return
	if(!allow_during_lesser_form && !user.is_person())
		return
	var/datum/action/ability/changeling/power/action = new /datum/action/ability/changeling/power(null, src)
	action.grant(user, update_buttons)

// What the power does. Returns TRUE if it worked, but it's been paid for either way.
/decl/changeling_power/proc/apply_power(mob/living/carbon/user, datum/changeling/changeling, chosen)
	return FALSE

// Called when a changeling gains this power, which is all that passive powers do.
/decl/changeling_power/proc/on_gain(datum/changeling/changeling)
	return