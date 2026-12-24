/*
 * Monkeys
 *
 * These are all the lesser form of another species.
 */
/decl/species/monkey
	name = "Monkey"
	icobase = 'icons/mob/human_races/r_monkey.dmi'
	deform = 'icons/mob/human_races/r_monkey.dmi'
	eyes = "blank_eyes" // These are already drawn on their heads.
	tail = "chimptail"

	greater_form = /decl/species/human
	default_language = /decl/language/primitive

	hud_type = /decl/hud_data/monkey
	wearable_slots = list(
		SLOT_ID_WEAR_MASK, SLOT_ID_L_EAR, SLOT_ID_R_EAR, SLOT_ID_BACK,
		SLOT_ID_WEAR_UNIFORM, SLOT_ID_ID_STORE, SLOT_ID_L_POCKET, SLOT_ID_R_POCKET // Only a few uniforms fit them, and IDs and pockets need one.
	)

	mask_icon = 'icons/mob/monkey.dmi'
	handcuffs_icon = 'icons/mob/monkey.dmi'
	id_icon = 'icons/mob/species/monkey/id.dmi'
	ears_icon = 'icons/mob/species/monkey/ears.dmi'
	blood_icon = 'icons/mob/blood_monkey.dmi'
	damage_icon = 'icons/mob/dam_monkey.dmi'
	damage_mask = 'icons/mob/dam_mask_monkey.dmi'
	damage_uses_blood_colour = TRUE
	robotic_icon = null

	speak_emote = list("chimpers")
	unarmed_attacks = list(/decl/unarmed_attack/bite/monkey)
	traits = list() // They can't read or use most tools.

	gibbed_anim = "gibbed-m"
	dusted_anim = "dust-m"
	remains_type = /obj/effect/decal/cleanable/ash
	death_message = "lets out a faint chimper as it collapses and stops moving..."

	species_flags = SPECIES_FLAG_HAS_TAIL | SPECIES_FLAG_NOT_RANDOM | SPECIES_FLAG_NO_MUTATION_TOXIN

	has_appendix = FALSE
	sleeps_without_player = FALSE

	emotes = list(
		/decl/emote/blink, /decl/emote/dance, /decl/emote/gnarl,
		/decl/emote/jump, /decl/emote/nod/head, /decl/emote/roll,
		/decl/emote/scratch, /decl/emote/scretch, /decl/emote/sign,
		/decl/emote/sniff, /decl/emote/stare, /decl/emote/sulk,
		/decl/emote/sway, /decl/emote/tail, /decl/emote/monkey/paw,
		/decl/emote/monkey/roar, /decl/emote/monkey/sit, /decl/emote/vocal/cough, /decl/emote/vocal/cry,
		/decl/emote/vocal/giggle, /decl/emote/vocal/laugh, /decl/emote/vocal/scream,
		/decl/emote/vocal/sneeze, /decl/emote/vocal/snore, /decl/emote/vocal/yawn
	)

	bump_flag = MONKEY
	swap_flags = MONKEY|SLIME|SIMPLE_ANIMAL
	push_flags = MONKEY|SLIME|SIMPLE_ANIMAL|ALIEN
	pass_flags = PASS_FLAG_TABLE

	holder_type = /obj/item/holder/monkey
	inherent_verbs = list(/mob/living/proc/ventcrawl)

	wander_chance = 33
	idle_emotes = list(/decl/emote/scratch, /decl/emote/jump, /decl/emote/roll, /decl/emote/tail)
	is_playful = TRUE

/decl/species/monkey/farwa
	name = "Farwa"
	icobase = 'icons/mob/human_races/r_farwa.dmi'
	deform = 'icons/mob/human_races/r_farwa.dmi'
	damage_mask = 'icons/mob/dam_mask_farwa.dmi'
	tail = "farwatail"

	greater_form = /decl/species/tajaran
	language = /decl/language/tajaran_sign
	speak_emote = list("mews")

	holder_type = /obj/item/holder/monkey/farwa

	flesh_color = "#AFA59E"

/decl/species/monkey/neaera
	name = "Neaera"
	icobase = 'icons/mob/human_races/r_neaera.dmi'
	deform = 'icons/mob/human_races/r_neaera.dmi'
	ears_icon = 'icons/mob/species/neaera/ears.dmi'
	damage_mask = 'icons/mob/dam_mask_neaera.dmi'
	tail = null

	greater_form = /decl/species/skrell
	language = /decl/language/skrell
	speak_emote = list("squicks")

	species_flags = SPECIES_FLAG_NOT_RANDOM | SPECIES_FLAG_NO_MUTATION_TOXIN

	holder_type = /obj/item/holder/monkey/neaera

	flesh_color = "#8CD7A3"

/decl/species/monkey/stok
	name = "Stok"
	icobase = 'icons/mob/human_races/r_stok.dmi'
	deform = 'icons/mob/human_races/r_stok.dmi'
	id_icon = 'icons/mob/species/stok/id.dmi'
	ears_icon = 'icons/mob/species/stok/ears.dmi'
	damage_mask = 'icons/mob/dam_mask_stok.dmi'
	tail = "stoktail"

	greater_form = /decl/species/soghun
	language = /decl/language/soghun
	speak_emote = list("hisses")

	holder_type = /obj/item/holder/monkey/stok

	flesh_color = "#34AF10"