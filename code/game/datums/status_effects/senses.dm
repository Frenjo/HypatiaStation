/*
 * Sense Effects
 *
 * These all stop their owner from seeing or hearing properly.
 */
/datum/status_effect/sense

// Stops them from seeing anything. This is separate from the blind trait, which never wears off.
/datum/status_effect/sense/blinded

// Blurs their vision. Their eyes only start to recover from this once they can see again.
/datum/status_effect/sense/blurry_eyes

/datum/status_effect/sense/blurry_eyes/get_speed()
	return (owner.has_trait(/decl/trait/blind) || owner.is_temporarily_blind()) ? 0 : ..()

// Stops them from hearing anything. This is separate from the deaf trait, which never wears off.
/datum/status_effect/sense/deafened