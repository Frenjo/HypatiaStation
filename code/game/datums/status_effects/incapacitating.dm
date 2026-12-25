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

	alert_name = "Stunned"
	alert_desc = "You can't move or use anything."
	alert_icon_state = "stunned"

// Knocks them over.
/datum/status_effect/incapacitating/weakened
	required_flag = CANWEAKEN

	alert_name = "Knocked Down"
	alert_desc = "You've been knocked over and can't get up."
	alert_icon_state = "weakened"

// Knocks them out.
/datum/status_effect/incapacitating/paralysed
	required_flag = CANPARALYSE

	alert_name = "Paralysed"
	alert_desc = "You've been knocked out."
	alert_icon_state = "paralysed"

// Sends them to sleep. This only wears off once they've recovered from any paralysis.
/datum/status_effect/incapacitating/sleeping
	alert_name = "Asleep"
	alert_desc = "You'll wake up in a while."
	alert_icon_state = "asleep"

/datum/status_effect/incapacitating/sleeping/get_speed()
	return (owner.is_paralysed() || owner.stays_asleep()) ? 0 : ..()