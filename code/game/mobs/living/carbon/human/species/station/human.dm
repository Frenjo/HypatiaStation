/decl/species/human
	name = "Human"
	language = /decl/language/human
	primitive = /mob/living/carbon/primitive/monkey

	species_flags = SPECIES_FLAG_HAS_SKIN_TONE | SPECIES_FLAG_HAS_EYE_COLOUR | SPECIES_FLAG_HAS_HAIR_COLOUR | SPECIES_FLAG_HAS_LIPS \
		| SPECIES_FLAG_HAS_UNDERWEAR

	reagent_tag = IS_HUMAN

	can_lose_hair = TRUE
	cloned_hair_styles = list("Bedhead", "Bedhead 2", "Bedhead 3")

	//If you wanted to add a species-level ability:
	/*abilities = list(/client/proc/test_ability)*/