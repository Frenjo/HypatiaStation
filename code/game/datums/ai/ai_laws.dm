#define BASE_LAW_TYPE /datum/ai_laws/corporate

/datum/ai_laws
	var/name = "Unknown Laws"
	var/randomly_selectable = FALSE

	var/zeroth = null
	var/zeroth_borg = null

	var/list/inherent = list()
	var/list/supplied = list()
	var/list/ion = list()

/* General ai_law functions */
/datum/ai_laws/proc/set_zeroth_law(law, law_borg = null)
	zeroth = law
	if(isnotnull(law_borg)) // Making it possible for slaved borgs to see a different law 0 than their AI. --NEO
		zeroth_borg = law_borg

/datum/ai_laws/proc/add_inherent_law(law)
	if(!(law in inherent))
		inherent.Add(law)

/datum/ai_laws/proc/add_ion_law(law)
	ion.Add(law)

/datum/ai_laws/proc/clear_inherent_laws()
	inherent.Cut()
	inherent = list()

/datum/ai_laws/proc/add_supplied_law(number, law)
	while(length(supplied) < number + 1)
		supplied.Add("")

	supplied[number + 1] = law

/datum/ai_laws/proc/clear_supplied_laws()
	supplied.Cut()

/datum/ai_laws/proc/clear_ion_laws()
	ion.Cut()

// Copies a master's laws over these.
/datum/ai_laws/proc/sync_to(datum/ai_laws/master, sync_zeroth = TRUE)
	if(sync_zeroth) // If the AI has a defined law zero specifically for its borgs, give it that one, otherwise give it the same one. --NEO
		zeroth = isnotnull(master.zeroth_borg) ? master.zeroth_borg : master.zeroth
	sync_law_list(inherent, master.inherent)
	sync_law_list(supplied, master.supplied)
	sync_law_list(ion, master.ion)

// Any of the master's laws which are blank leave what's already there alone.
/datum/ai_laws/proc/sync_law_list(list/law_list, list/master_list)
	law_list.len = length(master_list)
	for(var/index in 1 to length(master_list))
		var/law = master_list[index]
		if(length(law))
			law_list[index] = law

/datum/ai_laws/proc/show_laws(who)
	if(isnotnull(zeroth))
		to_chat(who, "0. [zeroth]")

	for(var/index in 1 to length(ion))
		var/law = ion[index]
		var/num = ionnum()
		to_chat(who, "[num]. [law]")

	var/number = 1
	for(var/index in 1 to length(inherent))
		var/law = inherent[index]

		if(length(law) > 0)
			to_chat(who, "[number]. [law]")
			number++

	for(var/index in 1 to length(supplied))
		var/law = supplied[index]
		if(length(law) > 0)
			to_chat(who, "[number]. [law]")
			number++