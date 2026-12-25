// Standardised the species is called 'Soghun' but their language is 'Sinta'unathi'. -Frenjo
/decl/species/soghun
	name = "Soghun"
	icobase = 'icons/mob/human_races/r_lizard.dmi'
	deform = 'icons/mob/human_races/r_def_lizard.dmi'
	organs_icon = 'icons/mob/human_races/organs/soghun.dmi'
	language = /decl/language/soghun
	tail = "sogtail"

	unarmed_attacks = list(
		/decl/unarmed_attack/claws,
		/decl/unarmed_attack/bite/strong
	)

	lesser_form = /decl/species/monkey/stok
	gluttonous = 1

	cold_level_1 = 280 //Default 260 - Lower is better
	cold_level_2 = 220 //Default 200
	cold_level_3 = 130 //Default 120

	heat_level_1 = 420 //Default 360 - Higher is better
	heat_level_2 = 480 //Default 400
	heat_level_3 = 1100 //Default 1000

	species_flags = SPECIES_FLAG_HAS_SKIN_COLOUR | SPECIES_FLAG_HAS_EYE_COLOUR | SPECIES_FLAG_HAS_HAIR_COLOUR | SPECIES_FLAG_HAS_LIPS \
		| SPECIES_FLAG_HAS_UNDERWEAR | SPECIES_FLAG_HAS_TAIL | SPECIES_FLAG_IS_WHITELISTED

	reagent_tag = IS_SOGHUN

	flesh_color = "#34AF10"

	organ_types = list(
		/obj/item/organ/internal/heart,
		/obj/item/organ/internal/lungs,
		/obj/item/organ/internal/liver,
		/obj/item/organ/internal/kidney,
		/obj/item/organ/internal/brain,
		/obj/item/organ/internal/eyes/soghun,
		/obj/item/organ/internal/appendix
	)

/decl/species/soghun/equip_default_clothing(mob/living/carbon/human/H)
	H.equip_to_slot_or_del(new /obj/item/clothing/shoes/sandal(H), SLOT_ID_SHOES)

/decl/species/soghun/handle_post_spawn(mob/living/carbon/human/H)
	. = ..()
	equip_default_clothing(H)