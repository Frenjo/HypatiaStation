//Prevents AIs tracking you but makes you easily detectable to the human-eye.
/decl/changeling_power/digital_camouflage
	name = "Digital Camouflage"
	desc = "We evolve the ability to distort our form and proprtions, defeating common altgorthms used to detect lifeforms on cameras."
	helptext = "We cannot be tracked by camera while using this skill.  However, humans looking at us will find us.. uncanny.  We must constantly expend chemicals to maintain our form like this."

	menu_order = 20
	genome_cost = 3
	allow_during_lesser_form = TRUE
	button_icon_state = "digital_camouflage"

	cooldown = 5
	feedback_tag = "CAM"

/decl/changeling_power/digital_camouflage/is_active(mob/living/carbon/user, datum/changeling/changeling)
	return user.digitalcamo

/decl/changeling_power/digital_camouflage/apply_power(mob/living/carbon/user, datum/changeling/changeling, chosen)
	if(user.digitalcamo)
		to_chat(user, SPAN_NOTICE("We return to normal."))
	else
		to_chat(user, SPAN_NOTICE("We distort our form to prevent AI-tracking."))
	user.digitalcamo = !user.digitalcamo
	return TRUE