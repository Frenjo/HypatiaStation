//Prevents AIs tracking you but makes you easily detectable to the human-eye.
/decl/changeling_power/digital_camouflage
	name = "Digital Camoflauge"
	desc = "We evolve the ability to distort our form and proprtions, defeating common altgorthms used to detect lifeforms on cameras."
	helptext = "We cannot be tracked by camera while using this skill.  However, humans looking at us will find us.. uncanny.  We must constantly expend chemicals to maintain our form like this."

	menu_order = 20
	genome_cost = 3
	allow_during_lesser_form = TRUE
	verb_path = /mob/proc/changeling_digitalcamo

	cooldown = 5
	feedback_tag = "CAM"

/mob/proc/changeling_digitalcamo()
	set category = PANEL_CHANGELING
	set name = "Toggle Digital Camouflage"
	set desc = "The AI can no longer track us, but we will look different if examined. Has a constant cost while active."

	use_changeling_power(/decl/changeling_power/digital_camouflage)

/decl/changeling_power/digital_camouflage/apply_power(mob/living/carbon/user, datum/changeling/changeling, chosen)
	if(user.digitalcamo)
		to_chat(user, SPAN_NOTICE("We return to normal."))
	else
		to_chat(user, SPAN_NOTICE("We distort our form to prevent AI-tracking."))
	user.digitalcamo = !user.digitalcamo

	spawn(0)
		while(user?.digitalcamo && isnotnull(user.mind?.changeling))
			user.mind.changeling.chem_charges = max(user.mind.changeling.chem_charges - 1, 0)
			sleep(40)
	return TRUE