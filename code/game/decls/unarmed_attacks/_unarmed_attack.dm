/*
 * Species unarmed attacks.
 */
/decl/unarmed_attack
	var/attack_verb = list("attack")	// Empty hand hurt intent verb.
	var/past_tense						// The past tense of the verb, or null to add "ed" to the end of it.
	var/damage = 0						// Extra empty hand attack damage.
	var/attack_sound = "punch"
	var/miss_sound = 'sound/weapons/melee/punchmiss.ogg'
	var/shredding = FALSE // Calls the old attack_alien() behavior on objects/mobs when on harm intent.
	var/sharp = FALSE
	var/edge = FALSE
	var/can_weaken = TRUE // Whether this can knock down whoever it hits.
	var/harmless = FALSE // Whether this never hurts or knocks down whoever it hits.

// Called after this has hurt somebody.
/decl/unarmed_attack/proc/on_hit(mob/living/carbon/human/attacker, mob/living/carbon/human/victim)
	return

/decl/unarmed_attack/proc/is_usable(mob/living/carbon/human/user)
	if(user.restrained())
		return FALSE

	// Check if they have a functioning hand.
	var/obj/item/organ/external/E = user.organs_by_name["l_hand"]
	if(isnotnull(E) && !(E.status & ORGAN_DESTROYED))
		return TRUE

	E = user.organs_by_name["r_hand"]
	if(isnotnull(E) && !(E.status & ORGAN_DESTROYED))
		return TRUE

	return FALSE