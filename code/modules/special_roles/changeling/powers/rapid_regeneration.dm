//Starts healing you every second for 10 seconds. Can be used whilst unconscious.
/decl/changeling_power/rapid_regeneration
	name = "Rapid Regeneration"
	desc = "We evolve the ability to rapidly regenerate, negating the need for stasis."
	helptext = "Heals a moderate amount of damage every tick."

	menu_order = 21
	genome_cost = 8
	button_icon_state = "rapid_regeneration"

	chemical_cost = 30
	max_stat = UNCONSCIOUS

	cooldown = 5
	feedback_tag = "RR"

/decl/changeling_power/rapid_regeneration/apply_power(mob/living/carbon/user, datum/changeling/changeling, chosen)
	spawn(0)
		for(var/i in 1 to 10)
			if(isnull(user))
				return
			user.adjustBruteLoss(-10)
			user.adjustToxLoss(-10)
			user.adjustOxyLoss(-10)
			user.adjustFireLoss(-10)
			sleep(10)
	return TRUE