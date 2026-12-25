/decl/species/machine
	name = "Machine"
	hud_type = /decl/hud_data/human/machine
	icobase = 'icons/mob/human_races/r_machine.dmi'
	deform = 'icons/mob/human_races/r_machine.dmi'
	language = /decl/language/machine

	unarmed_attacks = list(
		/decl/unarmed_attack/punch/strong
	)

	traits = list(/decl/trait/advanced_tool_user, /decl/trait/literate, /decl/trait/no_uniform_needed)

	eyes = "blank_eyes"
	brute_mod = 0.5
	burn_mod = 1

	has_organ = list(
		"battery" =	/obj/item/organ/internal/battery,
		"cooling unit" =	/obj/item/organ/internal/cooling_unit,
		"eyes" =	/obj/item/organ/internal/eyes/optical_sensors,
	)
	brain_choices = list(
		"Robotic Intelligence Circuit" = /obj/item/organ/internal/brain/circuit,
		"Positronic Brain" = /obj/item/organ/internal/brain/positronic
	)

	warning_low_pressure = 50
	hazard_low_pressure = 0

	cold_level_1 = 50
	cold_level_2 = -1
	cold_level_3 = -1

	heat_level_1 = 500		//gives them about 25 seconds in space before taking damage
	heat_level_2 = 1000
	heat_level_3 = 2000

	hunger_factor = 0 // They have a battery instead.

	synth_temp_gain = 10 //this should cause IPCs to stabilize at ~80 C in a 20 C environment.

	species_flags = SPECIES_FLAG_NO_BLOOD | SPECIES_FLAG_NO_BREATHE | SPECIES_FLAG_NO_SCAN | SPECIES_FLAG_NO_PAIN | SPECIES_FLAG_IS_WHITELISTED \
		| SPECIES_FLAG_IS_SYNTHETIC

	blood_color = "#1F181F"
	flesh_color = "#575757"

	has_appendix = FALSE
	synthetic_emotes = TRUE

	survival_kit = /obj/item/box/survival/machine