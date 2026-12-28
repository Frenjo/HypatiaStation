/*
 * Shadow
 *
 * They heal in the dark, burn in the light and turn to ash when they die.
 */
/decl/species/shadow
	name = "Shadow"
	icobase = 'icons/mob/human_races/r_shadow.dmi'
	deform = 'icons/mob/human_races/r_shadow.dmi'
	language = /decl/language/human

	unarmed_attacks = list(
		/decl/unarmed_attack/claws/strong,
		/decl/unarmed_attack/bite
	)

	lesser_form = /decl/species/monkey

	eyes = "blank_eyes"

	species_flags = SPECIES_FLAG_NO_BLOOD | SPECIES_FLAG_NO_SCAN | SPECIES_FLAG_NO_SLIP | SPECIES_FLAG_NO_POISON \
		| SPECIES_FLAG_NOT_RANDOM | SPECIES_FLAG_NO_MUTATION_TOXIN | SPECIES_FLAG_DISTRUSTED

	blood_color = "#CCCCCC"
	flesh_color = "#AAAAAA"

	remains_type = /obj/effect/decal/cleanable/ash
	death_message = "dissolves into ash..."

	organ_types = list(
		/obj/item/organ/internal/eyes/shadow
	)

	var/light_tolerance = 2 // How much light they can stand before it starts to burn them, out of 10.

/decl/species/shadow/handle_environment_special(mob/living/carbon/human/H)
	if(H.stat == DEAD || H.in_stasis)
		return

	var/light_amount = 0 // There isn't any inside of things.
	if(isturf(H.loc))
		var/turf/location = H.loc
		light_amount = location.get_lumcount() * 10

	if(light_amount > light_tolerance)
		H.take_overall_damage(1, 1)
	else
		H.heal_overall_damage(1, 1)

/decl/species/shadow/handle_death(mob/living/carbon/human/H)
	H.vanish_after_death(remains_type)