/mob/living/simple/hostile/asteroid/basilisk
	name = "basilisk"
	desc = "A territorial beast, covered in a thick shell that absorbs energy. Its stare causes victims to freeze from the inside."

	icon_state = "basilisk"
	icon_living = "basilisk"
	icon_dead = "basilisk_dead"

	a_intent = "harm"

	maxHealth = 100
	health = 100

	move_to_delay = 20
	vision_range = 2
	speed = 3

	harm_intent_damage = 5
	melee_damage_lower = 15
	melee_damage_upper = 15
	attacktext = "bites into"
	attack_sound = 'sound/weapons/melee/bladeslice.ogg'

	icon_aggro = "basilisk_alert"
	throw_message = "rebounds off of the hard shell of the"

// The cooldown is a bit less than the time between each Life(), so that we attack every time.
/mob/living/simple/hostile/asteroid/basilisk/add_ranged_attacker()
	add_component(/datum/component/ranged_attacker, /obj/projectile/temp/basilisk, 'sound/weapons/melee/pierce.ogg', 1, 1.5 SECONDS, "stare")

/mob/living/simple/hostile/asteroid/basilisk/Die()
	for(var/i = 0, i < 2, i++) // Drops some diamonds on death.
		new /obj/item/ore/diamond(loc)
	. = ..()

/mob/living/simple/hostile/asteroid/basilisk/give_target(new_target)
	target = new_target
	if(isnull(target))
		return

	aggro()
	stance = HOSTILE_STANCE_ATTACK
	if(isliving(target))
		var/mob/living/L = target
		if(L.bodytemperature > 261)
			L.bodytemperature = 261
			visible_message(SPAN_DANGER("\The [src]'s stare chills \the [L] to the bone!"))

/obj/projectile/temp/basilisk
	name = "freezing blast"
	temperature = 50