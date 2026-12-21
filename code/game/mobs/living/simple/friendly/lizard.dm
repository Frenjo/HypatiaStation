/mob/living/simple/lizard
	name = "Lizard"
	desc = "A cute tiny lizard."
	icon = 'icons/mob/simple/critter.dmi'
	icon_state = "lizard"
	icon_living = "lizard"
	icon_dead = "lizard-dead"
	speak_emote = list("hisses")
	health = 5
	maxHealth = 5
	attacktext = "bites"
	attacktext = "bites"
	melee_damage_lower = 1
	melee_damage_upper = 2
	response_help  = "pets"
	response_disarm = "shoos"
	response_harm   = "stomps on"

/mob/living/simple/lizard/get_innate_traits()
	var/static/list/innate_traits = list(/decl/trait/small)
	return innate_traits