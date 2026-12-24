//Transform into a monkey.
/decl/changeling_power/lesser_form
	name = "Lesser Form"
	desc = "We debase ourselves and become lesser.  We become a monkey."

	menu_order = 6
	genome_cost = 1
	verb_path = /mob/proc/changeling_lesser_form

	chemical_cost = 1
	max_genetic_damage = 0

	feedback_tag = "LF"

/mob/proc/changeling_lesser_form()
	set category = PANEL_CHANGELING
	set name = "Lesser Form (1)"

	use_changeling_power(/decl/changeling_power/lesser_form)

/decl/changeling_power/lesser_form/choose_target(mob/living/carbon/user, datum/changeling/changeling)
	if(user.has_brain_worms())
		to_chat(user, SPAN_WARNING("We cannot perform this ability at the present time!"))
		return null
	return user

/decl/changeling_power/lesser_form/apply_power(mob/living/carbon/user, datum/changeling/changeling, chosen)
	if(!ishuman(user) || user.is_lesser_form())
		return FALSE

	var/mob/living/carbon/human/old_body = user
	old_body.remove_changeling_powers() // Becoming a monkey gives back the ones that we can still use.
	old_body.visible_message(SPAN_WARNING("[old_body] transforms!"))
	changeling.geneticdamage = 30
	to_chat(old_body, SPAN_WARNING("Our genes cry out!"))

	var/mob/living/carbon/new_body = old_body.monkeyise(/decl/species/monkey)
	if(isnull(new_body))
		return FALSE
	// We're only pretending, so anybody who takes our DNA shouldn't become a monkey.
	new_body.dna.SetSEState(GLOBL.dna_data.monkey_block, 0)
	new_body.active_genes.Remove(/decl/gene/monkey) // Otherwise we'd turn back the next time that our genes are checked.
	return TRUE

//Transform into a human
// Every changeling has this from the start, so it isn't in the evolution menu.
/decl/changeling_power/lesser_form/revert
	name = "Transform"
	desc = null

	menu_order = null
	genome_cost = 0
	allow_during_lesser_form = TRUE
	verb_path = /mob/proc/changeling_lesser_transform

	required_dna = 1

	feedback_tag = "LFT"

/mob/proc/changeling_lesser_transform()
	set category = PANEL_CHANGELING
	set name = "Transform (1)"

	use_changeling_power(/decl/changeling_power/lesser_form/revert)

/decl/changeling_power/lesser_form/revert/give_verb(mob/user)
	if(user.is_lesser_form()) // It's only any use as a monkey.
		..()

/decl/changeling_power/lesser_form/revert/choose_target(mob/living/carbon/user, datum/changeling/changeling)
	return changeling.choose_dna(user)

/decl/changeling_power/lesser_form/revert/apply_power(mob/living/carbon/user, datum/changeling/changeling, datum/dna/chosen_dna)
	if(!user.is_lesser_form())
		return FALSE

	var/mob/living/carbon/old_body = user
	old_body.remove_changeling_powers() // Turning back gives them back.
	old_body.visible_message(SPAN_WARNING("[old_body] transforms!"))
	old_body.dna = chosen_dna.Clone()
	old_body.on_dna_copied()

	var/mob/living/carbon/human/new_body = old_body.humanise()
	if(isnull(new_body))
		return FALSE
	domutcheck(new_body, null)
	return TRUE