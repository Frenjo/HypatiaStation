/*
 * Trinary
 *
 * The hivebots' own version of binary. Only members of the same hive, and anybody with one of its implants, can hear each other.
 */
/decl/language/binary/trinary
	name = "Hivebot Talk"
	desc = "A trinary protocol that hivebots use to talk to each other, which station synthetics can't decode."
	key = "t"

// Autonomous hivebots can wander out of the mainframe's range, which cuts them off.
/decl/language/binary/trinary/can_transmit(mob/living/speaker)
	var/datum/hivebot_hive/hivebot_hive = speaker.get_trinary_hive()
	return isnotnull(hivebot_hive) && hivebot_hive.is_in_range(speaker)

/decl/language/binary/trinary/can_receive(mob/living/listener, mob/living/speaker)
	var/datum/hivebot_hive/hivebot_hive = listener.get_trinary_hive()
	return isnotnull(hivebot_hive) && hivebot_hive == speaker.get_trinary_hive() && hivebot_hive.is_in_range(listener)

// Returns the hive that we're part of, or null if we aren't in one.
/mob/living/proc/get_hivebot_hive()
	RETURN_TYPE(/datum/hivebot_hive)

	return null

// Returns the hive that we can talk to, which doesn't always mean that we're part of it.
/mob/living/proc/get_trinary_hive()
	RETURN_TYPE(/datum/hivebot_hive)

	return get_hivebot_hive()

/mob/living/silicon/hivebot_mainframe/get_hivebot_hive()
	return hivebot_hive

/mob/living/silicon/robot/hivebot/get_hivebot_hive()
	return hivebot_hive