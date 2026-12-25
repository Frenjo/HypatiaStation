/*
 * Silicon Laws
 *
 * These are shared by everything which has laws. The laws themselves are in /datum/ai_laws.
 */
// Makes sure that there are always some laws to change or show.
/mob/living/silicon/proc/laws_sanity_check()
	if(isnull(laws))
		laws = new default_law_type()

// Shows our laws to us, or to everyone.
/mob/living/silicon/proc/show_laws(everyone = FALSE)
	return

// Returns our laws for showing in windows, in the same order that show_laws() has them.
/mob/living/silicon/proc/get_law_ui_data()
	RETURN_TYPE(/list)

	var/static/ion_number = ionnum() // This would change with every update otherwise.

	. = list()
	if(isnotnull(laws.zeroth))
		. += list(alist("number" = "0", "text" = laws.zeroth))
	for(var/law in laws.ion)
		if(length(law))
			. += list(alist("number" = ion_number, "text" = law))
	var/number = 1
	for(var/law in laws.inherent + laws.supplied)
		if(length(law))
			. += list(alist("number" = "[number]", "text" = law))
			number++

// The second law is shown to any cyborgs which are synced to us, instead of the first.
/mob/living/silicon/proc/set_zeroth_law(law, law_borg)
	laws_sanity_check()
	laws.set_zeroth_law(law, law_borg)

/mob/living/silicon/proc/add_inherent_law(law)
	laws_sanity_check()
	laws.add_inherent_law(law)

/mob/living/silicon/proc/clear_inherent_laws()
	laws_sanity_check()
	laws.clear_inherent_laws()

/mob/living/silicon/proc/add_supplied_law(number, law)
	laws_sanity_check()
	laws.add_supplied_law(number, law)

/mob/living/silicon/proc/clear_supplied_laws()
	laws_sanity_check()
	laws.clear_supplied_laws()

/mob/living/silicon/proc/add_ion_law(law)
	laws_sanity_check()
	laws.add_ion_law(law)

/mob/living/silicon/proc/clear_ion_laws()
	laws_sanity_check()
	laws.clear_ion_laws()

// Returns how many inherent and supplied laws we have, which are the ones that are numbered from 1.
/mob/living/silicon/proc/get_numbered_law_count()
	. = 0
	for(var/law in laws.inherent + laws.supplied)
		if(length(law))
			.++

// Returns "Yes" if a law should be stated or "No" if it shouldn't. Any laws which are new to the list are given the default.
/mob/living/silicon/proc/get_law_check(list/check_list, index, default = "Yes")
	if(length(check_list) < index)
		check_list.len = index
	if(isnull(check_list[index]))
		check_list[index] = default
	return check_list[index]

/mob/living/silicon/proc/toggle_law_check(list/check_list, index)
	check_list[index] = get_law_check(check_list, index) == "Yes" ? "No" : "Yes"

// Says our laws out loud, except for any which have been turned off in the State Laws window.
/mob/living/silicon/proc/state_laws()
	var/number = 1
	say("Current Active Laws:")
	sleep(1 SECOND)

	if(isnotnull(laws.zeroth))
		if(get_law_check(lawcheck, 1, "No") == "Yes") // This line and the similar lines below make sure you don't state a law unless you want to. --NeoFite
			say("0. [laws.zeroth]")
			sleep(1 SECOND)

	for(var/index in 1 to length(laws.ion))
		var/law = laws.ion[index]
		var/num = ionnum()
		if(length(law) > 0)
			if(get_law_check(ioncheck, index) == "Yes")
				say("[num]. [law]")
				sleep(1 SECOND)

	for(var/index in 1 to length(laws.inherent))
		var/law = laws.inherent[index]
		if(length(law) > 0)
			if(get_law_check(lawcheck, number + 1) == "Yes")
				say("[number]. [law]")
				sleep(1 SECOND)
			number++

	for(var/index in 1 to length(laws.supplied))
		var/law = laws.supplied[index]

		if(length(law) > 0)
			if(get_law_check(lawcheck, number + 1) == "Yes")
				say("[number]. [law]")
				sleep(1 SECOND)
			number++