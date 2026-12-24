/decl/species/diona
	name = "Diona"
	icobase = 'icons/mob/human_races/r_diona.dmi'
	deform = 'icons/mob/human_races/r_def_plant.dmi'
	language = /decl/language/diona

	unarmed_attacks = list(
		/decl/unarmed_attack/diona
	)

	primitive = /mob/living/carbon/primitive/nymph
	slowdown = 7

	has_organ = list(
		"nutrient channel" = /obj/item/organ/internal/diona/nutrients,
		"neural strata" = /obj/item/organ/internal/diona/strata,
		"response node" = /obj/item/organ/internal/diona/node,
		"gas bladder" = /obj/item/organ/internal/diona/bladder,
		"polyp segment" = /obj/item/organ/internal/diona/polyp,
		"anchoring ligament" = /obj/item/organ/internal/diona/ligament
	)

	warning_low_pressure = 50
	hazard_low_pressure = -1

	cold_level_1 = 50
	cold_level_2 = -1
	cold_level_3 = -1

	heat_level_1 = 2000
	heat_level_2 = 3000
	heat_level_3 = 4000

	body_temperature = T0C + 15		//make the plant people have a bit lower body temperature, why not

	species_flags = SPECIES_FLAG_NO_BLOOD | SPECIES_FLAG_NO_BREATHE | SPECIES_FLAG_NO_SCAN | SPECIES_FLAG_NO_PAIN | SPECIES_FLAG_NO_SLIP \
		| SPECIES_FLAG_HAS_EYE_COLOUR | SPECIES_FLAG_IS_PLANT | SPECIES_FLAG_IS_WHITELISTED | SPECIES_FLAG_RAD_ABSORB | SPECIES_FLAG_REQUIRE_LIGHT

	reagent_tag = IS_DIONA

	blood_color = "#004400"
	flesh_color = "#907E4A"

	has_appendix = FALSE

	survival_kit = /obj/item/box/survival/diona

/decl/species/diona/handle_post_spawn(mob/living/carbon/human/H)
	if(isnull(H))
		return

	H.gender = NEUTER

	return ..()

/decl/species/diona/handle_death(mob/living/carbon/human/H)
	var/mob/living/carbon/primitive/nymph/S = new /mob/living/carbon/primitive/nymph(GET_TURF(H))

	if(isnotnull(H.mind))
		H.mind.transfer_to(S)
		S.key = H

	for(var/mob/living/carbon/primitive/nymph/D in H.contents)
		if(isnotnull(D.client))
			D.forceMove(H.loc)
		else
			qdel(D)

	H.visible_message(SPAN_WARNING("[H] splits apart with a wet slithering noise!"))