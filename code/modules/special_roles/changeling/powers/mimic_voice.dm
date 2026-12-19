// Fake Voice
/decl/changeling_power/mimic_voice
	name = "Mimic Voice"
	desc = "We shape our vocal glands to sound like a desired voice."
	helptext = "Will turn your voice into the name that you enter. We must constantly expend chemicals to maintain our form like this"

	menu_order = 10
	genome_cost = 3
	verb_path = /mob/proc/changeling_mimicvoice

	feedback_tag = "MV"

/mob/proc/changeling_mimicvoice()
	set category = PANEL_CHANGELING
	set name = "Mimic Voice"
	set desc = "Shape our vocal glands to form a voice of someone we choose. We cannot regenerate chemicals when mimicing."

	use_changeling_power(/decl/changeling_power/mimic_voice)

/decl/changeling_power/mimic_voice/choose_target(mob/living/carbon/user, datum/changeling/changeling)
	if(changeling.mimicing)
		changeling.mimicing = ""
		to_chat(user, SPAN_NOTICE("We return our vocal glands to their original location."))
		return null

	var/mimic_voice = input(user, "Enter a name to mimic.", "Mimic Voice", null) as text
	if(!mimic_voice)
		return null
	return mimic_voice

/decl/changeling_power/mimic_voice/apply_power(mob/living/carbon/user, datum/changeling/changeling, mimic_voice)
	changeling.mimicing = mimic_voice

	to_chat(user, SPAN_NOTICE("We shape our glands to take the voice of <b>[mimic_voice]</b>, this will stop us from regenerating chemicals while active."))
	to_chat(user, SPAN_NOTICE("Use this power again to return to our original voice and reproduce chemicals again."))

	spawn(0)
		while(user?.mind?.changeling?.mimicing)
			user.mind.changeling.chem_charges = max(user.mind.changeling.chem_charges - 1, 0)
			sleep(40)
	return TRUE