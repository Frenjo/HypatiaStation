// Makes us a changeling if we aren't one already, and gives us the buttons for every power that we can use in our current form.
/mob/living/proc/make_changeling()
	if(isnull(mind))
		return
	if(isnull(mind.changeling))
		mind.changeling = new /datum/changeling(gender)

	var/datum/changeling/changeling = mind.changeling
	for_no_type_check(var/decl/changeling_power/power, get_changeling_powers())
		if(!power.genome_cost) // Everybody gets the free ones.
			changeling.gain_power(power)
	changeling.add_dna(dna)

	remove_actions_by_type(/datum/action/ability/changeling)
	var/datum/action/ability/changeling/evolution_menu/evolution_menu = new()
	evolution_menu.grant(src, FALSE)
	for_no_type_check(var/decl/changeling_power/power, changeling.purchasedpowers)
		power.give_button(src, FALSE)
	update_action_buttons()

// Swaps our buttons for the ones that we can use now, for when we become a lesser form or turn back.
/mob/living/proc/refresh_changeling_powers()
	if(isnotnull(mind?.changeling))
		make_changeling()