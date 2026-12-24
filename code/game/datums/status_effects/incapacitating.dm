/*
 * Incapacitating Effects
 *
 * These all stop their owner from doing anything.
 */
/datum/status_effect/incapacitating/on_apply()
	. = ..()
	owner.update_canmove()

/datum/status_effect/incapacitating/on_remove()
	. = ..()
	owner.update_canmove()

// Stops them from moving or using anything, but they stay on their feet.
/datum/status_effect/incapacitating/stunned
	required_flag = CANSTUN

// Knocks them over.
/datum/status_effect/incapacitating/weakened
	required_flag = CANWEAKEN

// Knocks them out.
/datum/status_effect/incapacitating/paralysed
	required_flag = CANPARALYSE

// Sends them to sleep. This only wears off once they've recovered from any paralysis.
/datum/status_effect/incapacitating/sleeping

/datum/status_effect/incapacitating/sleeping/get_speed()
	return (owner.is_paralysed() || owner.stays_asleep()) ? 0 : ..()