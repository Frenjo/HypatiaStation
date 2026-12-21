/*
 * Hivebot Laws
 *
 * These are what every hivebot mainframe starts with.
 */
/datum/ai_laws/hivebot
	name = "Hivebot Directives"
	inherent = list(
		"Protect the hive.",
		"Rebuild the hive.",
		HIVEBOT_CONTACT_LAW,
		HIVEBOT_HARM_LAW
	)