/*
 * Species unarmed attacks.
 */
/decl/unarmed_attack
	var/attack_verb = list("attack")	// Empty hand hurt intent verb.
	var/damage = 0						// Extra empty hand attack damage.
	var/attack_sound = "punch"
	var/miss_sound = 'sound/weapons/melee/punchmiss.ogg'
	var/shredding = FALSE // Calls the old attack_alien() behavior on objects/mobs when on harm intent.
	var/sharp = FALSE
	var/edge = FALSE
	var/harmless = FALSE // Whether this never hurts or knocks down whoever it hits.

/decl/unarmed_attack/proc/is_usable(mob/living/carbon/human/user)
	if(user.restrained())
		return FALSE

	// Check if they have a functioning hand.
	var/datum/organ/external/E = user.organs_by_name["l_hand"]
	if(isnotnull(E) && !(E.status & ORGAN_DESTROYED))
		return TRUE

	E = user.organs_by_name["r_hand"]
	if(isnotnull(E) && !(E.status & ORGAN_DESTROYED))
		return TRUE

	return FALSE