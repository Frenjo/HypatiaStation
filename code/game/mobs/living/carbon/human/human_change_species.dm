/mob/living/carbon/human/get_species()
	if(!species)
		set_species()

	return species.type

/mob/living/carbon/human/get_species_name()
	if(!species)
		set_species()

	return species.name

// Takes the typepath of the new species.
/mob/living/carbon/human/proc/set_species(new_species, force_organs)
	if(isnull(dna))
		if(isnull(new_species))
			new_species = /decl/species/human
	else
		if(isnull(new_species))
			new_species = dna.species
		else
			dna.species = new_species

	if(isnotnull(species))
		if(species.type == new_species)
			return
		if(isnotnull(species.language))
			remove_language(species.language)
		if(isnotnull(species.default_language))
			remove_language(species.default_language)

	var/decl/species/old_species = species
	species = GET_DECL_INSTANCE(new_species)
	if(isnotnull(old_species))
		old_species.handle_species_loss(src)
		on_innate_traits_changed(old_species.traits)

	if(force_organs || !length(organs))
		species.create_organs(src)

	if(isnotnull(species.language))
		add_language(species.language)
	if(isnotnull(species.default_language))
		add_language(species.default_language)

	if(isnotnull(vessel)) // If we're only just being created, then make_blood() handles this.
		if(HAS_SPECIES_FLAGS(species, SPECIES_FLAG_NO_BLOOD))
			vessel.clear_reagents()
		else if(HAS_SPECIES_FLAGS(old_species, SPECIES_FLAG_NO_BLOOD))
			restore_blood()

	spawn(0)
		if(!GC_DESTROYED(src))
			if(isnull(stand_icon)) // We've only just been created, so nothing has drawn us yet.
				regenerate_icons()
			else
				update_icons()

	speak_emote = species.speak_emote || list("says")
	mob_bump_flag = species.bump_flag
	mob_swap_flags = species.swap_flags
	mob_push_flags = species.push_flags
	update_pass_flags()
	if(species.holder_type != old_species?.holder_type)
		update_scoopable()

	if(isnotnull(species))
		species.handle_post_spawn(src)
		return TRUE
	else
		return FALSE

/mob/living/carbon/human/on_dna_copied()
	if(is_lesser_form()) // We stay as we are, but this is who we'll become if we're ever humanised.
		var/decl/species/new_species = GET_DECL_INSTANCE(dna.species)
		original_name = dna.real_name
		original_species = new_species.greater_form || new_species.type // It might have come from a lesser form too.
		return
	..()
	change_species(dna.species)

// Turns us into another species, by typepath. This is for somebody who already exists, use set_species() for a body which is still being made.
// We keep our limbs, our injuries and the languages that we know. Returns TRUE if our species changed.
/mob/living/carbon/human/proc/change_species(new_species)
	if(isnull(new_species) || species.type == new_species)
		return FALSE

	var/decl/species/old_species = species
	var/was_lesser_form = is_lesser_form()
	var/list/decl/language/known_languages = languages.Copy()
	set_species(new_species)
	languages |= known_languages
	if(!is_lesser_form())
		if(was_lesser_form)
			forget_lesser_languages(old_species)
		original_name = null
		original_species = null
		original_languages = null
	else
		if(!was_lesser_form)
			original_name = real_name
			original_species = old_species.type
			original_languages = known_languages
		if(isnotnull(original_species))
			dna?.species = original_species // Our DNA is still that of a person, it just has the monkey gene.
	if(was_lesser_form != is_lesser_form())
		voice_name = is_lesser_form() ? lowertext(species.name) : "unknown"
		refresh_changeling_powers()
	swap_internal_organs(old_species)
	swap_limbs()
	drop_unwearable_items()

	// Our new species might not have any way of recovering from these.
	var/cured_limb_status = 0
	if(HAS_SPECIES_FLAGS(species, SPECIES_FLAG_NO_BREATHE))
		setOxyLoss(0)
	if(HAS_SPECIES_FLAGS(species, SPECIES_FLAG_NO_SCAN))
		setCloneLoss(0)
		cured_limb_status |= ORGAN_MUTATED
	if(!species.has_bones)
		cured_limb_status |= ORGAN_BROKEN | ORGAN_SPLINTED
	for_no_type_check(var/obj/item/organ/external/limb, organs)
		limb.status &= ~cured_limb_status

	updatehealth()
	if(isnotnull(client) && old_species.hud_type != species.hud_type)
		create_hud()
		update_action_buttons()
	regenerate_icons()
	return TRUE

// People don't keep the languages of the lesser form that they were, unless they already knew them.
/mob/living/carbon/human/proc/forget_lesser_languages(decl/species/lesser_species)
	for(var/language_type in list(lesser_species.language, lesser_species.default_language))
		if(isnull(language_type) || language_type == species.language || language_type == species.default_language)
			continue
		if(!(GET_DECL_INSTANCE(language_type) in original_languages))
			remove_language(language_type)

// We still understand the languages that we knew as a person while we're a lesser form, but can't speak them.
/mob/living/carbon/human/can_speak(decl/language/speaking)
	if(is_lesser_form() && (speaking in original_languages))
		if(speaking.type != species.language && speaking.type != species.default_language && !HAS_LANGUAGE_FLAGS(speaking, LANGUAGE_FLAG_HIVEMIND))
			return FALSE
	return ..()

/mob/living/carbon/human/get_default_language()
	if(isnull(species.default_language) || universal_speak) // Everybody understands us anyway.
		return null
	return GET_DECL_INSTANCE(species.default_language)

// Lets us be picked up if our species is small enough. If it isn't and somebody's carrying us, then they drop us.
/mob/living/carbon/human/proc/update_scoopable()
	remove_component(get_component(/datum/component/scoopable))
	if(isnotnull(species.holder_type))
		add_component(/datum/component/scoopable, species.holder_type)
	else if(istype(loc, /obj/item/holder))
		var/obj/item/holder/holder = loc
		holder.release()

// Swaps the internal organs that our old species has for the ones that our new species should have, and keeps any that already fit.
// If one takes the place of another, then it takes on its damage too.
/mob/living/carbon/human/proc/swap_internal_organs(decl/species/old_species)
	for(var/organ_name in (old_species.organ_types_by_tag | species.organ_types_by_tag))
		var/obj/item/organ/internal/old_organ = internal_organs_by_name[organ_name]
		if(isnull(old_organ) && (organ_name in old_species.organ_types_by_tag))
			continue // We'd already lost this one.

		var/new_type = species.organ_types_by_tag[organ_name]
		if(old_organ?.type == new_type)
			old_organ.match_species()
			continue
		if(old_organ?.can_stand_in_for(new_type)) // Mechanical organs work in anybody.
			continue
		var/old_damage = old_organ?.damage
		qdel(old_organ)
		if(isnull(new_type))
			continue

		var/obj/item/organ/internal/new_organ = new new_type(src)
		new_organ.damage = old_damage || 0

// Swaps our limbs for the ones that our new species should have, which keep any injuries. Mechanical ones work on anybody.
/mob/living/carbon/human/proc/swap_limbs()
	for_no_type_check(var/obj/item/organ/external/limb_type, species.limb_types)
		var/obj/item/organ/external/limb = organs_by_name[initial(limb_type.organ_tag)]
		if(limb.type != limb_type && !(limb.status & ORGAN_ROBOT))
			limb.swap_type(limb_type, TRUE)

/mob/living/carbon/human/is_lesser_form()
	return isnotnull(species?.greater_form)

/mob/living/carbon/human/is_person()
	return !is_lesser_form()

/mob/living/carbon/human/get_virus_species()
	return is_lesser_form() ? (original_species || species.greater_form) : species.type

/mob/living/carbon/human/update_pass_flags()
	..()
	SET_PASS_FLAGS(src, species.pass_flags)