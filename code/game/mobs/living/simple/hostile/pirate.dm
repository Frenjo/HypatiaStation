/mob/living/simple/hostile/pirate
	name = "Pirate"
	desc = "Does what he wants cause a pirate is free."
	icon_state = "piratemelee"
	icon_living = "piratemelee"
	speak_chance = 0
	turns_per_move = 5
	response_help = "pushes the"
	response_disarm = "shoves"
	response_harm = "hits the"
	speed = 4
	stop_automated_movement_when_pulled = FALSE
	maxHealth = 100
	health = 100

	harm_intent_damage = 5
	melee_damage_lower = 30
	melee_damage_upper = 30
	attacktext = "slashes"
	attack_sound = 'sound/weapons/melee/bladeslice.ogg'

	min_oxy = 5
	max_tox = 1
	max_co2 = 5
	unsuitable_atoms_damage = 15

	factions = list("pirate")

	corpse_type = /obj/effect/landmark/corpse/mob/pirate
	loot = list(/obj/item/melee/energy/sword/pirate)
	deletes_on_death = TRUE

/mob/living/simple/hostile/pirate/ranged
	name = "Pirate Gunner"
	icon_state = "pirateranged"
	icon_living = "pirateranged"
	corpse_type = /obj/effect/landmark/corpse/mob/pirate/ranged
	loot = list(/obj/item/gun/energy/laser)

/mob/living/simple/hostile/pirate/ranged/add_ranged_attacker()
	add_component(/datum/component/ranged_attacker, /obj/projectile/energy/beam/laser, 'sound/weapons/gun/laser.ogg', 3)