/*
 * Biting.
 */
/decl/unarmed_attack/bite
	attack_verb = list("bite")
	past_tense = "bitten"
	attack_sound = 'sound/weapons/melee/bite.ogg'
	shredding = TRUE
	damage = 5
	sharp = TRUE
	edge = TRUE

/decl/unarmed_attack/bite/is_usable(mob/living/carbon/human/user)
	if(user.wear_mask && istype(user.wear_mask, /obj/item/clothing/mask/muzzle))
		return FALSE
	return TRUE

/decl/unarmed_attack/bite/strong
	attack_verb = list("maul")
	past_tense = null
	damage = 15

// Much weaker, but this can spread jungle fever.
/decl/unarmed_attack/bite/monkey
	shredding = FALSE
	damage = 0
	sharp = FALSE
	edge = FALSE
	can_weaken = FALSE

/decl/unarmed_attack/bite/monkey/on_hit(mob/living/carbon/human/attacker, mob/living/carbon/human/victim)
	attacker.spread_jungle_fever(victim)