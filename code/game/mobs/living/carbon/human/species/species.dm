/*
 * Species
 *
 * Should make for much cleaner and easier to maintain species code.
 */
/decl/species
	var/name												// Species name.
	var/icobase = 'icons/mob/human_races/r_human.dmi'		// Normal icon set.
	var/deform = 'icons/mob/human_races/r_def_human.dmi'	// Mutated icon set.
	var/eyes = "eyes_s"										// Icon for eyes.

	var/lesser_form								// Typepath of the species that this turns into when monkeyised, if any.
	var/primitive								// Typepath of the mob that this turns into instead, if its lesser form isn't a species.
	var/greater_form							// Typepath of the species that this is the lesser form of, if any.
	var/tail									// Name of tail image in species effects icon file.
	var/language								// Typepath of the default racial language, if any.
	var/default_language						// Typepath of the language that it speaks without needing a key, or null for Common.
	var/secondary_langs = list()				// Typepaths of secondary languages that are available to this species.

	var/hud_type = /decl/hud_data/human			// The layout of the HUD.
	var/list/wearable_slots						// The SLOT_ID_* slots that it can wear things in, or null for all of them. It can always use its hands and be cuffed.
	var/mask_icon = 'icons/mob/on_mob/mask.dmi'	// The icon file of the masks that it wears, unless they have their own for it.
	var/handcuffs_icon = 'icons/mob/mob.dmi'	// The icon file of the handcuffs that it wears.
	var/id_icon = 'icons/mob/mob.dmi'			// The icon file of the ID badge that it wears.
	var/ears_icon = 'icons/mob/on_mob/ears.dmi'	// The icon file of the headsets and earmuffs that it wears, unless they have their own for it.
	var/blood_icon = 'icons/effects/decals/blood.dmi'			// The icon file of the blood on its hands, feet and mask.
	var/damage_icon = 'icons/mob/dam_human.dmi'					// The icon file of its injuries.
	var/damage_mask = 'icons/mob/dam_mask.dmi'					// The icon file of the shape of each limb, which its injuries are cut out with.
	var/damage_uses_blood_colour = FALSE						// Whether its injuries are drawn in grey and need to be coloured with its blood.
	var/robotic_icon = 'icons/mob/human_races/robotic.dmi'		// The icon file of its robotic limbs, or null to use its own limbs in grey.
	var/slowdown = 0
	var/gluttonous								// Can eat some mobs. 1 for monkeys, 2 for people.
	var/hunger_factor = HUNGER_FACTOR			// How much nutrition it uses up each time it processes.

	// For empty hand harm-intent attacks.
	var/list/unarmed_attacks = list(
		/decl/unarmed_attack/punch,
		/decl/unarmed_attack/bite
	)

	var/list/traits = list(/decl/trait/advanced_tool_user, /decl/trait/literate)	// The traits that everybody of this species is born with.
	var/insulated								// Immune to electrocution.

	// Some species-specific gibbing data.
	var/gibbed_anim = "gibbed-h"
	var/dusted_anim = "dust-h"
	var/remains_type = /obj/effect/decal/remains/xeno
	var/death_sound
	var/death_message = "seizes up and falls limp, their eyes dead and lifeless..."

	var/breath_type = /decl/xgm_gas/oxygen			// Non-oxygen gas inhaled, if any.
	var/exhale_type = /decl/xgm_gas/carbon_dioxide	// Non-carbon dioxide gas exhaled, if any.
	var/poison_type = /decl/xgm_gas/plasma			// Main toxic gas, usually plasma.

	var/total_health = 100	//Point at which the mob will enter crit.

	var/cold_level_1 = 260	// Cold damage level 1 below this point.
	var/cold_level_2 = 200	// Cold damage level 2 below this point.
	var/cold_level_3 = 120	// Cold damage level 3 below this point.

	var/heat_level_1 = 360	// Heat damage level 1 above this point.
	var/heat_level_2 = 400	// Heat damage level 2 above this point.
	var/heat_level_3 = 1000	// Heat damage level 2 above this point.

	var/body_temperature = 310.15	//non-IS_SYNTHETIC species will try to stabilize at this temperature. (also affects temperature processing)
	var/synth_temp_gain = 0			//IS_SYNTHETIC species will gain this much temperature every second
	var/reagent_tag					//Used for metabolizing reagents.

	var/darksight = 2 // How many tiles away it can see in the dark, if it doesn't have any eyes to do that with. See get_darksight().
	var/hazard_high_pressure = HAZARD_HIGH_PRESSURE		// Dangerously high pressure.
	var/warning_high_pressure = WARNING_HIGH_PRESSURE	// High pressure warning.
	var/warning_low_pressure = WARNING_LOW_PRESSURE		// Low pressure warning.
	var/hazard_low_pressure = HAZARD_LOW_PRESSURE		// Dangerously low pressure.

	var/brute_mod = null	// Physical damage reduction/malus.
	var/burn_mod = null		// Burn damage reduction/malus.

	// Stores species-specific bitflag values.
	// Overridden on subtypes and checked with the HAS_SPECIES_FLAGS(SPECIES, FLAGS) macro.
	// Various specific features.
	var/species_flags

	var/list/abilities = list()	// For species-derived or admin-given powers

	var/blood_color = "#A10808" //Red.
	var/flesh_color = "#FFC896" //Pink.

	var/icon/icon_template

	// Species-specific abilities.
	var/list/inherent_verbs
	var/list/inherent_actions // Abilities which have a button, see /datum/action/ability/innate.

	// The internal organs that it's born with.
	var/list/organ_types = list(
		/obj/item/organ/internal/heart,
		/obj/item/organ/internal/lungs,
		/obj/item/organ/internal/liver,
		/obj/item/organ/internal/kidney,
		/obj/item/organ/internal/brain,
		/obj/item/organ/internal/eyes,
		/obj/item/organ/internal/appendix
	)
	// The icon file for its internal organs, or null if they look like human ones.
	// This only matters for the ordinary organs above, which need all of their icon states to be in it.
	var/organs_icon = null
	// The limbs that it's born with, which are a basic humanoid setup by default.
	// Each one has to come after the one that it's attached to, so that it can find its parent.
	var/list/limb_types = list(
		/obj/item/organ/external/chest,
		/obj/item/organ/external/groin,
		/obj/item/organ/external/head,
		/obj/item/organ/external/l_arm,
		/obj/item/organ/external/r_arm,
		/obj/item/organ/external/r_leg,
		/obj/item/organ/external/l_leg,
		/obj/item/organ/external/l_hand,
		/obj/item/organ/external/r_hand,
		/obj/item/organ/external/l_foot,
		/obj/item/organ/external/r_foot
	)
	// These two are worked out from organ_types by themselves.
	var/list/organ_types_by_tag = list()	// The organ_tag of each organ that it needs, with its typepath.
	var/list/organ_functions = list()		// Each /decl/organ_function typepath that it needs, with the typepath of the organ that does it.
	// The names and typepaths of the brains that it can pick from in character setup, or null if there's no choice.
	// The first one is added to organ_types as the default.
	var/list/brain_choices = null

	var/has_appendix = TRUE				// Whether it's born with an appendix, for species which use the default organs.
	var/has_bones = TRUE				// Whether its limbs can be fractured.
	var/contamination_immune = FALSE	// Whether plasma burns, and wearing or carrying plasma contaminated items, are harmless.
	var/is_telepathic = FALSE			// Whether it hears telepathy clearly, instead of it hurting.
	var/smashes_walls = FALSE			// Whether it can punch through walls without being a hulk.
	var/sleeps_without_player = TRUE	// Whether it stays asleep when nobody's controlling it.
	var/synthetic_emotes = FALSE		// Whether it can use synthetic emotes, such as beeping.
	var/list/emotes						// The typepaths of the emotes that only it can use, or null for the same ones as everybody else.

	// Hair.
	var/can_lose_hair = FALSE		// Whether diseases can make its hair fall out.
	var/list/cloned_hair_styles		// The hairstyles it can have after being cloned. It keeps its own if there aren't any.

	var/list/speak_emote	// The verbs used when it speaks, or null for the same ones as everybody else.

	// Sounds which are sometimes made when speaking.
	var/list/speech_sounds
	var/speech_sound_chance = 0	// The percentage chance of one playing each time.

	// For species with custom survival kits, defaults to the standard kit.
	var/survival_kit = /obj/item/box/survival

	// Bump vars
	var/bump_flag = HUMAN		// What are we considered to be when bumped?
	var/push_flags = ALLMOBS	// What can we push?
	var/swap_flags = ALLMOBS	// What can we swap place with?
	var/pass_flags = 0			// What can we move through or over?

	// The typepath of the holder that it's put inside when it's picked up, or null if it's too big for that.
	var/holder_type

	// What it does when nobody's controlling it.
	var/wander_chance = 0	// The percentage chance of it wandering a step each time it processes.
	var/list/idle_emotes	// The typepaths of the emotes that it sometimes does.
	var/is_playful = FALSE	// Whether it plays with loose items and takes anything that it's handed.

/decl/species/New()
	. = ..()
	if(!has_appendix)
		organ_types -= /obj/item/organ/internal/appendix
	if(length(brain_choices))
		organ_types += brain_choices[brain_choices[1]]

	for_no_type_check(var/obj/item/organ/internal/organ_type, organ_types)
		organ_types_by_tag[initial(organ_type.organ_tag)] = organ_type
		var/organ_function = initial(organ_type.organ_function)
		if(isnotnull(organ_function))
			organ_functions[organ_function] = organ_type

// Returns TRUE if we need an organ that does the provided /decl/organ_function typepath.
/decl/species/proc/needs_organ_function(function_type)
	return isnotnull(organ_functions[function_type])

// Returns TRUE if our brain is a synthetic one, which ordinary brains can't be swapped with.
/decl/species/proc/has_digital_brain()
	var/obj/item/organ/internal/brain/brain_type = organ_types_by_tag["brain"]
	return isnotnull(brain_type) && isnotnull(initial(brain_type.digital_type))

// Handles creation of mob organs.
/decl/species/proc/create_organs(mob/living/carbon/human/H)
	SHOULD_CALL_PARENT(TRUE)

	for(var/obj/item/organ/internal/old_organ in H.internal_organs.Copy())
		qdel(old_organ)
	var/list/obj/item/organ/external/old_limbs = H.organs.Copy()
	for_no_type_check(var/obj/item/organ/external/old_limb, old_limbs)
		old_limb.remove()

	for(var/limb_type in limb_types)
		new limb_type(H)
	for(var/organ_type in organ_types)
		new organ_type(H)

	for_no_type_check(var/obj/item/organ/external/old_limb, old_limbs)
		old_limb.move_items_to(H.organs_by_name[old_limb.organ_tag])
		qdel(old_limb)

	if(HAS_SPECIES_FLAGS(src, SPECIES_FLAG_IS_SYNTHETIC))
		for(var/obj/item/organ/external/E in H.organs)
			if(E.status & ORGAN_CUT_AWAY || E.status & ORGAN_DESTROYED)
				continue
			E.status |= ORGAN_ROBOT
		// This is off for now, as it makes EMPs damage their brains.
		//for(var/obj/item/organ/internal/I in H.internal_organs)
		//	I.mechanize()

/decl/species/proc/add_inherent_verbs(mob/living/carbon/human/H)
	if(isnotnull(inherent_verbs))
		for(var/verb_path in inherent_verbs)
			H.verbs |= verb_path

/decl/species/proc/remove_inherent_verbs(mob/living/carbon/human/H)
	if(isnotnull(inherent_verbs))
		for(var/verb_path in inherent_verbs)
			H.verbs.Remove(verb_path)

// Equips any clothing that the species always wears, before anything else is equipped.
/decl/species/proc/equip_default_clothing(mob/living/carbon/human/H)
	return

// Handles anything not already covered by basic species assignment.
/decl/species/proc/handle_post_spawn(mob/living/carbon/human/H)
	SHOULD_CALL_PARENT(TRUE)

	add_inherent_verbs(H)
	if(isnotnull(inherent_actions))
		H.add_innate_actions(inherent_actions)

// Called when somebody stops being this species.
/decl/species/proc/handle_species_loss(mob/living/carbon/human/H)
	SHOULD_CALL_PARENT(TRUE)

	remove_inherent_verbs(H)
	H.remove_actions_by_type(/datum/action/ability/innate)

// Handles any species-specific death events (such as dionaea nymph spawns).
/decl/species/proc/handle_death(mob/living/carbon/human/H)
	if(HAS_SPECIES_FLAGS(src, SPECIES_FLAG_IS_SYNTHETIC))
		//H.make_jittery(200) //S-s-s-s-sytem f-f-ai-i-i-i-i-lure-ure-ure-ure
		H.h_style = ""
		spawn(100)
			//H.is_jittery = 0
			//H.jitteriness = 0
			if(!GC_DESTROYED(H)) // We could have been gibbed or dusted.
				H.update_hair()

// Called each time somebody processes, even if they're dead, before anything else about their environment is handled.
/decl/species/proc/handle_environment_special(mob/living/carbon/human/H)
	return

// Used to update alien icons for aliens.
/decl/species/proc/handle_login_special(mob/living/carbon/human/H)
	return

// As above.
/decl/species/proc/handle_logout_special(mob/living/carbon/human/H)
	return

// Called each time somebody conscious processes while nobody's controlling them.
/decl/species/proc/handle_idle(mob/living/carbon/human/H)
	H.idle_about(wander_chance, idle_emotes)

// Called when somebody else attacks them or tries to cuff them.
/decl/species/proc/handle_attacked(mob/living/carbon/human/H, mob/living/attacker, being_cuffed)
	return

// Called when using the shredding behavior.
/decl/species/proc/can_shred(mob/living/carbon/human/H)
	if(H.a_intent != INTENT_HARM)
		return FALSE

	for(var/type in unarmed_attacks)
		var/decl/unarmed_attack/attack = GET_DECL_INSTANCE(type)
		if(isnull(attack) || !attack.is_usable(H))
			continue
		if(attack.shredding)
			return TRUE

	return FALSE