/*
 * Regeneration
 *
 * Lets somebody use up their nutrition to heal their injuries, mend their organs and regrow missing limbs.
 * Whoever has it has to call regenerate() themselves each time they process, unless they're dead or in stasis.
 * The numbers are the same as Nebula's dionaea, so anything else that uses this should have its own subtype.
 */
/datum/component/regeneration
	VAR_PRIVATE/is_active = TRUE // Whether we're regenerating, or have been switched off to save food.

	VAR_PROTECTED/brute_healing = 1		// How much of each kind of damage is healed at a time.
	VAR_PROTECTED/burn_healing = 1
	VAR_PROTECTED/healing_cost = 2		// How much nutrition that uses up, for each kind.

	VAR_PROTECTED/organ_healing = 2		// How much each damaged organ is mended at a time.
	VAR_PROTECTED/organ_cost = 2		// How much nutrition that uses up, for each organ.

	VAR_PROTECTED/face_cost = 20		// How much nutrition it takes to fix a disfigured face.
	VAR_PROTECTED/face_threshold = 150	// How much nutrition we need to have before we'll try.

	VAR_PROTECTED/limb_chance = 5		// The percentage chance of trying to regrow a limb each time.
	VAR_PROTECTED/limb_cost = 60		// How much nutrition each limb uses up.
	VAR_PROTECTED/limb_threshold = 100	// How much nutrition we need to have before we'll try.

	COOLDOWN_DECLARE(hunger_cooldown) // How long until we can complain about being hungry again.

/datum/component/regeneration/initialise()
	. = ..()
	if(!ishuman(parent_datum))
		. = FALSE
		CRASH("A regeneration component was added to a non-human parent: [parent_datum.type]!")

// Switches us on or off, and returns TRUE if we're on now.
/datum/component/regeneration/proc/toggle()
	is_active = !is_active
	return is_active

/datum/component/regeneration/proc/regenerate()
	var/mob/living/carbon/human/parent = parent_datum
	if(!is_active)
		return
	if(parent.nutrition < healing_cost)
		complain_about_hunger("wounds")
		return

	if(parent.getBruteLoss())
		parent.adjustBruteLoss(-brute_healing)
		use_nutrition(healing_cost)
	if(parent.getFireLoss())
		parent.adjustFireLoss(-burn_healing)
		use_nutrition(healing_cost)

	mend_face()
	mend_organs()
	if(prob(limb_chance))
		regrow_limb()

/datum/component/regeneration/proc/mend_face()
	var/mob/living/carbon/human/parent = parent_datum
	if(!prob(10) || parent.nutrition < face_threshold || parent.getBruteLoss() || parent.getFireLoss())
		return
	var/obj/item/organ/external/head/head = parent.organs_by_name["head"]
	if(!head.disfigured)
		return
	head.disfigured = FALSE
	use_nutrition(face_cost)

/datum/component/regeneration/proc/mend_organs()
	var/mob/living/carbon/human/parent = parent_datum
	for(var/obj/item/organ/internal/organ in parent.internal_organs)
		if(organ.damage <= 0 || organ.robotic >= 2 || istype(organ, /obj/item/organ/internal/brain))
			continue
		if(parent.nutrition < organ_cost)
			complain_about_hunger(organ.name)
			return
		organ.damage = max(organ.damage - organ_healing, 0)
		use_nutrition(organ_cost)
		if(prob(5))
			show_organ_message(organ)

/datum/component/regeneration/proc/show_organ_message(obj/item/organ/internal/organ)
	to_chat(parent_datum, SPAN_WARNING("You sense your [organ.name] regenerating..."))

// Regrows the first limb that we're missing, or that's beyond saving. This also clears up any wounds which have healed.
/datum/component/regeneration/proc/regrow_limb()
	var/mob/living/carbon/human/parent = parent_datum
	for_no_type_check(var/obj/item/organ/external/limb_type, parent.species.limb_types)
		var/obj/item/organ/external/limb = parent.organs_by_name[initial(limb_type.organ_tag)]
		var/is_missing = limb.status & ORGAN_DESTROYED
		var/is_beyond_saving = !limb.is_usable() && limb.body_part != UPPER_TORSO && limb.body_part != HEAD

		if(!is_missing && !is_beyond_saving)
			if(parent.nutrition > limb_threshold)
				clear_healed_wounds(limb)
			continue
		if(parent.nutrition <= limb_threshold)
			complain_about_hunger(limb.display_name)
			continue

		if(!is_missing)
			limb.droplimb(TRUE, TRUE) // This one has to go before a new one can grow.
			limb = parent.organs_by_name[initial(limb_type.organ_tag)]
		limb = limb.swap_type(limb_type, FALSE)
		parent.update_body()
		parent.updatehealth()
		parent.UpdateDamageIcon()
		show_limb_message(limb)
		use_nutrition(limb_cost)
		return

/datum/component/regeneration/proc/show_limb_message(obj/item/organ/external/limb)
	to_chat(parent_datum, SPAN_WARNING("Your [limb.display_name] grows back."))

/datum/component/regeneration/proc/clear_healed_wounds(obj/item/organ/external/limb)
	for_no_type_check(var/datum/wound/wound, limb.wounds.Copy())
		if(wound.wound_damage() == 0 && prob(50))
			limb.wounds.Remove(wound)

/datum/component/regeneration/proc/use_nutrition(amount)
	var/mob/living/carbon/human/parent = parent_datum
	parent.nutrition = max(parent.nutrition - amount, 0)

/datum/component/regeneration/proc/complain_about_hunger(injury)
	if(!COOLDOWN_FINISHED(src, hunger_cooldown))
		return
	COOLDOWN_START(src, hunger_cooldown, 1 MINUTE)
	to_chat(parent_datum, SPAN_WARNING("You need more energy to regenerate your [injury]."))