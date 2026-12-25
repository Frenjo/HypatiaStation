/decl/species/tajaran
	name = "Tajaran"
	icobase = 'icons/mob/human_races/r_tajaran.dmi'
	deform = 'icons/mob/human_races/r_def_tajaran.dmi'
	organs_icon = 'icons/mob/human_races/organs/tajaran.dmi'
	language = /decl/language/tajaran
	secondary_langs = list(/decl/language/tajaran_sign)
	tail = "tajtail"

	unarmed_attacks = list(
		/decl/unarmed_attack/claws,
		/decl/unarmed_attack/bite
	)

	cold_level_1 = 200 //Default 260
	cold_level_2 = 140 //Default 200
	cold_level_3 = 80 //Default 120

	heat_level_1 = 330 //Default 360
	heat_level_2 = 380 //Default 400
	heat_level_3 = 800 //Default 1000

	lesser_form = /decl/species/monkey/farwa

	species_flags = SPECIES_FLAG_HAS_SKIN_TONE | SPECIES_FLAG_HAS_SKIN_COLOUR | SPECIES_FLAG_HAS_EYE_COLOUR | SPECIES_FLAG_HAS_HAIR_COLOUR \
		| SPECIES_FLAG_HAS_LIPS | SPECIES_FLAG_HAS_UNDERWEAR | SPECIES_FLAG_HAS_TAIL | SPECIES_FLAG_IS_WHITELISTED

	reagent_tag = IS_TAJARAN

	flesh_color = "#AFA59E"

	organ_types = list(
		/obj/item/organ/internal/heart,
		/obj/item/organ/internal/lungs,
		/obj/item/organ/internal/liver,
		/obj/item/organ/internal/kidney,
		/obj/item/organ/internal/brain,
		/obj/item/organ/internal/eyes/tajaran,
		/obj/item/organ/internal/appendix
	)

/decl/species/tajaran/equip_default_clothing(mob/living/carbon/human/H)
	H.equip_to_slot_or_del(new /obj/item/clothing/shoes/sandal(H), SLOT_ID_SHOES)

/decl/species/tajaran/handle_post_spawn(mob/living/carbon/human/H)
	. = ..()
	equip_default_clothing(H)