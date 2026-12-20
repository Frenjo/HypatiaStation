/*
 * Trinary
 *
 * The hivebots' own version of binary. Only members of the same hive can hear each other.
 */
/decl/language/binary/trinary
	name = "Hivebot Talk"
	desc = "A trinary protocol that hivebots use to talk to each other, which station synthetics can't decode."
	key = "t"

// Autonomous hivebots can wander out of the mainframe's range, which cuts them off.
/decl/language/binary/trinary/can_transmit(mob/living/speaker)
	var/datum/hive/hive = speaker.get_hive()
	return isnotnull(hive) && hive.is_in_range(speaker)

/decl/language/binary/trinary/can_receive(mob/living/listener, mob/living/speaker)
	var/datum/hive/hive = listener.get_hive()
	return hive == speaker.get_hive() && hive.is_in_range(listener)

// Returns the hive that we're part of, or null if we aren't in one.
/mob/living/proc/get_hive()
	RETURN_TYPE(/datum/hive)

	return null

/mob/living/silicon/hive_mainframe/get_hive()
	return hive

/mob/living/silicon/robot/hivebot/get_hive()
	return hive