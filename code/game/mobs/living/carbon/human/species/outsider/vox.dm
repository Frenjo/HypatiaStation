/decl/species/vox
	name = "Vox"
	icobase = 'icons/mob/human_races/r_vox.dmi'
	deform = 'icons/mob/human_races/r_def_vox.dmi'
	language = /decl/language/vox

	unarmed_attacks = list(
		/decl/unarmed_attack/claws/strong,
		/decl/unarmed_attack/bite/strong
	)

	warning_low_pressure = 50
	hazard_low_pressure = 0

	cold_level_1 = 80
	cold_level_2 = 50
	cold_level_3 = 0

	eyes = "vox_eyes_s"
	breath_type = /decl/xgm_gas/nitrogen
	poison_type = /decl/xgm_gas/oxygen

	species_flags = SPECIES_FLAG_NO_SCAN | SPECIES_FLAG_HAS_EYE_COLOUR | SPECIES_FLAG_IS_WHITELISTED

	reagent_tag = IS_VOX

	blood_color = "#2299FC"
	flesh_color = "#808D11"

	has_organ = list(
		"heart" =	/obj/item/organ/internal/heart/vox,
		"lungs" =	/obj/item/organ/internal/lungs/vox,
		"liver" =	/obj/item/organ/internal/liver/vox,
		"kidneys" =	/obj/item/organ/internal/kidney/vox,
		"brain" =	/obj/item/organ/internal/brain,
		"eyes" =	/obj/item/organ/internal/eyes
	)

	has_appendix = FALSE

	speech_sounds = list('sound/voice/shriek1.ogg')
	speech_sound_chance = 20

	inherent_verbs = list(
		/mob/living/carbon/human/proc/leap
	)

/decl/species/vox/armalis
	name = "Vox Armalis"
	icobase = 'icons/mob/human_races/r_armalis.dmi'
	deform = 'icons/mob/human_races/r_armalis.dmi'
	language = /decl/language/vox

	heat_level_1 = 2000
	heat_level_2 = 3000
	heat_level_3 = 4000

	brute_mod = 0.2
	burn_mod = 0.2

	eyes = "blank_eyes"

	species_flags = SPECIES_FLAG_NO_BLOOD | SPECIES_FLAG_NO_SCAN | SPECIES_FLAG_NO_PAIN | SPECIES_FLAG_HAS_TAIL | SPECIES_FLAG_IS_WHITELISTED \
		| SPECIES_FLAG_NOT_RANDOM | SPECIES_FLAG_NO_MUTATION_TOXIN

	tail = "armalis_tail"
	icon_template = 'icons/mob/human_races/r_armalis.dmi'

/decl/species/vox/create_organs(mob/living/carbon/human/H)
	. = ..() // Create organs first.

	// Now apply cortical stack.
	var/obj/item/organ/external/affected = H.get_organ("head")

	// To avoid duplicates.
	for(var/obj/item/implant/cortical/imp in H.contents)
		affected.implants.Remove(imp)
		qdel(imp)

	var/obj/item/implant/cortical/I = new /obj/item/implant/cortical(H)
	I.imp_in = H
	I.implanted = 1
	affected.implants.Add(I)
	I.part = affected

	if(H.mind?.has_special_role(/decl/special_role/raider)) // Any vox in the crew aren't the raiders' responsibility.
		var/decl/special_role/raider/raider_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		raider_role.register_cortical_stack(H)

/decl/species/vox/equip_default_clothing(mob/living/carbon/human/H)
	H.equip_to_slot_or_del(new /obj/item/clothing/mask/breath/vox(H), SLOT_ID_WEAR_MASK)

/decl/species/vox/handle_post_spawn(mob/living/carbon/human/H)
	. = ..()

	// Equips a set of nitrogen internals and activates them.
	equip_default_clothing(H)
	if(isnull(H.r_hand))
		H.equip_to_slot_or_del(new /obj/item/tank/nitrogen(src), SLOT_ID_R_HAND)
		H.internal = H.r_hand
	else if(isnull(H.l_hand))
		H.equip_to_slot_or_del(new /obj/item/tank/nitrogen(src), SLOT_ID_L_HAND)
		H.internal = H.l_hand
	H.update_internals_icon()