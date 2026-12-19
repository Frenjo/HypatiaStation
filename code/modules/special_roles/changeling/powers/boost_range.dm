//Boosts the range of your next sting attack by 1
/decl/changeling_power/boost_range
	name = "Boost Range"
	desc = "We evolve the ability to shoot our stingers at humans, with some preperation."

	menu_order = 16
	genome_cost = 2
	allow_during_lesser_form = TRUE
	verb_path = /mob/proc/changeling_boost_range

	chemical_cost = 10

	cooldown = 5
	feedback_tag = "RS"

/mob/proc/changeling_boost_range()
	set category = PANEL_CHANGELING
	set name = "Ranged Sting (10)"
	set desc = "Your next sting ability can be used against targets 2 squares away."

	use_changeling_power(/decl/changeling_power/boost_range)

/decl/changeling_power/boost_range/apply_power(mob/living/carbon/user, datum/changeling/changeling, chosen)
	to_chat(user, SPAN_NOTICE("Your throat adjusts to launch the sting."))
	changeling.sting_range = 2
	return TRUE