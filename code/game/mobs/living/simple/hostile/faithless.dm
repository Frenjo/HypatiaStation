/mob/living/simple/hostile/faithless
	name = "Faithless"
	desc = "The Wish Granter's faith in humanity, incarnate"
	icon_state = "faithless"
	icon_living = "faithless"
	icon_dead = "faithless_dead"
	speak_chance = 0
	turns_per_move = 5
	response_help = "passes through the"
	response_disarm = "shoves"
	response_harm = "hits the"
	speed = -1
	maxHealth = 80
	health = 80

	harm_intent_damage = 10
	melee_damage_lower = 15
	melee_damage_upper = 15
	attacktext = "grips"
	attack_sound = 'sound/hallucinations/growl1.ogg'

	min_oxy = 0
	max_tox = 0
	max_co2 = 0
	minbodytemp = 0
	speed = 4

	knockdown_chance = 12

	factions = list("faithless")

/mob/living/simple/hostile/faithless/Process_Spacemove(var/check_drift = 0)
	return TRUE

/mob/living/simple/hostile/faithless/FindTarget()
	. = ..()
	if(. && . != target) // Only for new targets.
		custom_emote(EMOTE_VISIBLE, "wails at [.]")