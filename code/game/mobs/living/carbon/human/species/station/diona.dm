#define DIONA_NYMPH_COUNT 3			// How many nymphs each one is made up of, not counting any that merge with it.
#define DIONA_STARVING 10			// They start to fall apart below this much nutrition.
#define DIONA_LIMB_DEATH_COUNT 9	// How many missing limbs it takes to kill them.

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
		"nutrient vessel" = /obj/item/organ/internal/diona/nutrients,
		"neural strata" = /obj/item/organ/internal/diona/strata,
		"response node" = /obj/item/organ/internal/diona/node,
		"gas bladder" = /obj/item/organ/internal/diona/bladder,
		"polyp segment" = /obj/item/organ/internal/diona/polyp,
		"anchoring ligament" = /obj/item/organ/internal/diona/ligament
	)
	limb_types = list(
		/obj/item/organ/external/chest/diona,
		/obj/item/organ/external/groin/diona,
		/obj/item/organ/external/head/diona,
		/obj/item/organ/external/l_arm/diona,
		/obj/item/organ/external/r_arm/diona,
		/obj/item/organ/external/r_leg/diona,
		/obj/item/organ/external/l_leg/diona,
		/obj/item/organ/external/l_hand/diona,
		/obj/item/organ/external/r_hand/diona,
		/obj/item/organ/external/l_foot/diona,
		/obj/item/organ/external/r_foot/diona
	)

	hunger_factor = 3 // Light gives them far more than this, but they starve quickly without it.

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
		| SPECIES_FLAG_HAS_EYE_COLOUR | SPECIES_FLAG_IS_PLANT | SPECIES_FLAG_IS_WHITELISTED

	reagent_tag = IS_DIONA

	blood_color = "#004400"
	flesh_color = "#907E4A"

	has_appendix = FALSE
	has_bones = FALSE

	inherent_verbs = list(
		/mob/living/carbon/human/proc/toggle_regeneration
	)

	death_message = "quivers slightly, then splits apart with a wet slithering noise!"

	survival_kit = /obj/item/box/survival/diona

/decl/species/diona/handle_post_spawn(mob/living/carbon/human/H)
	if(isnull(H))
		return

	H.gender = NEUTER
	H.add_component(/datum/component/regeneration/diona)
	fill_with_nymphs(H)

	return ..()

/decl/species/diona/proc/fill_with_nymphs(mob/living/carbon/human/H)
	if(isnull(H.loc)) // This is only a preview.
		return
	var/nymph_count = 0
	for(var/mob/living/carbon/primitive/nymph/nymph in H)
		nymph_count++
	for(var/i in 1 to DIONA_NYMPH_COUNT - nymph_count)
		var/mob/living/carbon/primitive/nymph/sterile/new_nymph = new /mob/living/carbon/primitive/nymph/sterile(H)
		new_nymph.join_gestalt(H)

/decl/species/diona/handle_species_loss(mob/living/carbon/human/H)
	..()
	H.remove_component(H.get_component(/datum/component/regeneration))
	for(var/mob/living/carbon/primitive/nymph/nymph in H)
		if(nymph.is_part_of_host())
			qdel(nymph)
		else
			nymph.leave_gestalt()

/decl/species/diona/handle_environment_special(mob/living/carbon/human/H)
	if(H.stat == DEAD || H.in_stasis)
		return

	var/datum/component/regeneration/regeneration = H.get_component(/datum/component/regeneration)
	regeneration?.regenerate()

	if(H.nutrition < DIONA_STARVING)
		H.take_overall_damage(2, 0)

	var/missing_limbs = 0
	for_no_type_check(var/obj/item/organ/external/limb, H.organs)
		if(limb.status & ORGAN_DESTROYED)
			missing_limbs++
	if(missing_limbs >= DIONA_LIMB_DEATH_COUNT)
		H.death()

/decl/species/diona/handle_death(mob/living/carbon/human/H)
	H.split_into_nymphs()
	H.vanish_after_death()

/datum/component/regeneration/diona/show_organ_message(obj/item/organ/internal/organ)
	to_chat(parent_datum, SPAN_WARNING("You sense your nymphs shifting internally to regenerate your [organ.name]..."))

/datum/component/regeneration/diona/show_limb_message(obj/item/organ/external/limb)
	to_chat(parent_datum, SPAN_WARNING("Some of your nymphs split and hurry to reform your [limb.display_name]."))

#undef DIONA_LIMB_DEATH_COUNT
#undef DIONA_STARVING
#undef DIONA_NYMPH_COUNT