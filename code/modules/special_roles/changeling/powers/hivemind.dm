/*
 * Hivemind
 *
 * Changelings can share the DNA that they've absorbed with each other.
 */
/decl/changeling_power/hivemind
	required_dna = 1

	var/static/list/datum/dna/hivemind_bank = list() // All of the DNA that's been channeled so far.

// Asks the provided user which of the samples to use, leaving out any that are in the excluded list.
/decl/changeling_power/hivemind/proc/choose_new_dna(mob/user, list/datum/dna/samples, list/datum/dna/excluded, message, title, none_message)
	RETURN_TYPE(/datum/dna)

	var/list/datum/dna/new_dna = list()
	for_no_type_check(var/datum/dna/dna, samples)
		if(!has_matching_dna(excluded, dna))
			new_dna.Add(dna)
	if(!length(new_dna))
		to_chat(user, SPAN_NOTICE(none_message))
		return null

	var/list/datum/dna/names = get_named_dna(new_dna)
	var/chosen_name = input(user, message, title, null) as null | anything in names
	if(!chosen_name)
		return null
	return names[chosen_name]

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
	return choose_new_dna(user, changeling.absorbed_dna, hivemind_bank, "Select a DNA to channel: ", "Channel DNA", "The airwaves already have all of our DNA.")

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
	return choose_new_dna(user, hivemind_bank, changeling.absorbed_dna, "Select a DNA absorb from the air: ", "Absorb DNA", "There's no new DNA to absorb from the air.")

/decl/changeling_power/hivemind/absorb/apply_power(mob/living/carbon/user, datum/changeling/changeling, datum/dna/chosen_dna)
	changeling.add_dna(chosen_dna)
	to_chat(user, SPAN_NOTICE("We absorb the DNA of [chosen_dna.real_name] from the air."))
	return TRUE