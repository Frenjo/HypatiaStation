/*
 * Slime Person
 *
 * What somebody becomes after taking mutation toxin.
 */
/decl/species/slime
	name = "Slime Person"
	icobase = 'icons/mob/human_races/r_slime.dmi'
	deform = 'icons/mob/human_races/r_slime.dmi'
	language = /decl/language/human

	unarmed_attacks = list(
		/decl/unarmed_attack/slime_glomp
	)

	primitive = /mob/living/carbon/primitive/monkey

	eyes = "blank_eyes"
	darksight = 3

	species_flags = SPECIES_FLAG_NO_BLOOD | SPECIES_FLAG_NO_BREATHE | SPECIES_FLAG_NO_SCAN | SPECIES_FLAG_NO_SLIP \
		| SPECIES_FLAG_NOT_RANDOM | SPECIES_FLAG_NO_MUTATION_TOXIN | SPECIES_FLAG_DISTRUSTED

	blood_color = "#05FF9B"
	flesh_color = "#05FFFB"

	has_organ = list(
		"brain" = /datum/organ/internal/brain/slime
	)

	has_appendix = FALSE
	has_bones = FALSE