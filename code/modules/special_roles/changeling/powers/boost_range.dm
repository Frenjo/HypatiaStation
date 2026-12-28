//Boosts the range of your next sting attack by 1
/decl/changeling_power/boost_range
	name = "Boost Range"
	desc = "We evolve the ability to shoot our stingers at humans, with some preperation."

	menu_order = 16
	genome_cost = 2
	allow_during_lesser_form = TRUE
	button_icon_state = "ranged_sting"
	button_name = "Ranged Sting"

	chemical_cost = 10

	cooldown = 5
	feedback_tag = "RS"

/decl/changeling_power/boost_range/is_active(mob/living/carbon/user, datum/changeling/changeling)
	return changeling.sting_range > initial(changeling.sting_range)

/decl/changeling_power/boost_range/apply_power(mob/living/carbon/user, datum/changeling/changeling, chosen)
	to_chat(user, SPAN_NOTICE("Your throat adjusts to launch the sting."))
	changeling.sting_range = 2
	return TRUE