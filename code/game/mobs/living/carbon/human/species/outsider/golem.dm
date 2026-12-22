/*
 * Golem
 *
 * Made from adamantine by a golem rune, see golem.dm in the xenobiology module.
 * Their slowness and protection come from the shell that they're created with.
 */
/decl/species/golem
	name = "Golem"
	icobase = 'icons/mob/human_races/r_golem.dmi'
	deform = 'icons/mob/human_races/r_golem.dmi'
	language = /decl/language/human

	primitive = /mob/living/carbon/primitive/monkey

	traits = list(/decl/trait/advanced_tool_user, /decl/trait/literate, /decl/trait/chunky_fingers)

	eyes = "blank_eyes"

	species_flags = SPECIES_FLAG_NO_BLOOD | SPECIES_FLAG_NO_BREATHE | SPECIES_FLAG_NO_SCAN | SPECIES_FLAG_NO_PAIN | SPECIES_FLAG_NO_POISON \
		| SPECIES_FLAG_NOT_RANDOM | SPECIES_FLAG_NO_MUTATION_TOXIN | SPECIES_FLAG_DISTRUSTED

	blood_color = "#515573"
	flesh_color = "#137E8F"

	death_message = "becomes completely motionless..."

	has_organ = list(
		"brain" = /datum/organ/internal/brain/golem
	)

	has_appendix = FALSE