/*
 * Hivemind
 *
 * Changelings can share the DNA that they've absorbed with each other.
 */
/decl/changeling_power/hivemind
	required_dna = 1

	var/static/list/datum/dna/hivemind_bank = list() // All of the DNA that's been channeled so far.

// Hive Channel
/decl/changeling_power/hivemind/channel
	name = "Hive Channel"
	desc = "We can channel a DNA into the airwaves, allowing our fellow changelings to absorb it and transform into it as if they acquired the DNA themselves."
	helptext = "Allows other changelings to absorb the DNA you channel from the airwaves. Will not help them towards their absorb objectives."

	menu_order = 4
	verb_path = /mob/proc/changeling_hiveupload

	chemical_cost = 10

	feedback_tag = "HU"

/mob/proc/changeling_hiveupload()
	set category = PANEL_CHANGELING
	set name = "Hive Channel (10)"
	set desc = "Allows you to channel DNA in the airwaves to allow other changelings to absorb it."

	use_changeling_power(/decl/changeling_power/hivemind/channel)

/decl/changeling_power/hivemind/channel/choose_target(mob/living/carbon/user, datum/changeling/changeling)
	var/list/names = list()
	for_no_type_check(var/datum/dna/dna, changeling.absorbed_dna)
		if(!(dna in hivemind_bank))
			names.Add(dna.real_name)
	if(!length(names))
		to_chat(user, SPAN_NOTICE("The airwaves already have all of our DNA."))
		return null

	var/chosen_name = input(user, "Select a DNA to channel: ", "Channel DNA", null) as null|anything in names
	if(!chosen_name)
		return null
	return changeling.GetDNA(chosen_name)

/decl/changeling_power/hivemind/channel/apply_power(mob/living/carbon/user, datum/changeling/changeling, datum/dna/chosen_dna)
	hivemind_bank.Add(chosen_dna)
	to_chat(user, SPAN_NOTICE("We channel the DNA of [chosen_dna.real_name] to the air."))
	return TRUE

// Hive Absorb
/decl/changeling_power/hivemind/absorb
	name = "Hive Absorb"
	desc = "We can absorb a single DNA from the airwaves, allowing us to use more disguises with help from our fellow changelings."
	helptext = "Allows you to absorb a single DNA and use it. Does not count towards your absorb objective."

	menu_order = 5
	verb_path = /mob/proc/changeling_hivedownload

	chemical_cost = 20

	feedback_tag = "HD"

/mob/proc/changeling_hivedownload()
	set category = PANEL_CHANGELING
	set name = "Hive Absorb (20)"
	set desc = "Allows you to absorb DNA that is being channeled in the airwaves."

	use_changeling_power(/decl/changeling_power/hivemind/absorb)

/decl/changeling_power/hivemind/absorb/choose_target(mob/living/carbon/user, datum/changeling/changeling)
	var/list/names = list()
	for_no_type_check(var/datum/dna/dna, hivemind_bank)
		if(!(dna in changeling.absorbed_dna))
			names[dna.real_name] = dna
	if(!length(names))
		to_chat(user, SPAN_NOTICE("There's no new DNA to absorb from the air."))
		return null

	var/chosen_name = input(user, "Select a DNA absorb from the air: ", "Absorb DNA", null) as null|anything in names
	if(!chosen_name)
		return null
	return names[chosen_name]

/decl/changeling_power/hivemind/absorb/apply_power(mob/living/carbon/user, datum/changeling/changeling, datum/dna/chosen_dna)
	changeling.absorbed_dna.Add(chosen_dna)
	to_chat(user, SPAN_NOTICE("We absorb the DNA of [chosen_dna.real_name] from the air."))
	return TRUE