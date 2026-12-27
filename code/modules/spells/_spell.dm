/*
 * Spells
 *
 * These are cast by clicking their action button, and given to a mob by add_spell().
 * The targets are picked by choose_targets(), then cast() does something to each of them.
 *
 * Some are only used as a part of another spell, those are never given to a mob.
 */
/datum/action/spell
	name = "Spell"
	background_icon = 'icons/hud/spell_action.dmi'
	button_icon = 'icons/hud/spell_action.dmi'
	aim_cursor_icon = 'icons/hud/spell_cursors.dmi'
	unavailable_colour = "#909090" // These already have a dimmer background, so this just keeps the picture recognisable.

	var/desc = "A wizard spell"
	var/theme = "wizard" // Which of the backgrounds in spell_action.dmi the button uses.

	var/school = "evocation" //not relevant at now, but may be important later if there are changes to how spells work. the ones I used for now will probably be changed... maybe spell presets? lacking flexibility but with some other benefit?

	var/cooldown_time = 10 SECONDS // How long it takes until this can be cast again.
	var/charges = null // How many more times this can be cast, or null if there's no limit.

	// If set, casting this also adjusts one of the caster's vars. See adjust_var().
	var/holder_var_type = null
	var/holder_var_amount = 20

	var/clothes_req = TRUE // Whether the caster has to be wearing wizard clothes.
	var/stat_allowed = FALSE // Whether this can be cast while unconscious or dead.
	var/invocation = "HURP DURP" // What the caster says.
	var/invocation_type = "none" // Can be none, whisper or shout.
	var/range = 7 // The outer radius for spells which affect an area.
	var/message = "" // What anybody affected by this is told.
	var/selection_type = "view" // Can be "range" or "view".

	var/overlay = FALSE
	var/overlay_icon = 'icons/obj/wizard.dmi'
	var/overlay_icon_state = "spell"
	var/overlay_lifespan = 0

	var/sparks_spread = FALSE
	var/sparks_amt = 0 // Up to 10.
	var/smoke_spread = 0 // 1 is harmless, 2 is harmful.
	var/smoke_amt = 0 // Up to 10.

	var/critfailchance = 0
	var/centcom_cancast = TRUE // Whether this can be cast on admin levels.

	var/choosing = FALSE // Whether the caster is currently choosing a target.

// The target is always whoever has the spell, so that it's deleted along with them.
/datum/action/spell/grant(mob/living/new_owner, update_buttons = TRUE)
	target = new_owner
	. = ..()

/datum/action/spell/trigger()
	. = ..()
	if(!.)
		return

	var/mob/living/user = owner
	choosing = TRUE
	update_button()
	var/list/targets = choose_targets(user)
	choosing = FALSE

	if(GC_DESTROYED(src) || owner != user) // They could have lost the spell while they were choosing.
		return
	if(!length(targets)) // This doesn't waste the spell.
		return
	if(!check_available()) // Something could have happened to them as well.
		return
	pay_and_perform(targets, user)

/datum/action/spell/use_on(atom/chosen)
	pay_and_perform(list(chosen), owner)

/datum/action/spell/proc/pay_and_perform(list/targets, mob/living/user)
	if(isnotnull(charges))
		charges--
	if(isnotnull(holder_var_type))
		adjust_var(user, holder_var_type, holder_var_amount)
	perform(targets, user)

/datum/action/spell/get_problem()
	if(choosing)
		return "You're already casting [name]."
	if(isadminlevel(owner.z) && !centcom_cancast)
		return "[name] doesn't work here."
	if(isnotnull(charges) && charges < 1)
		return "[name] has no charges left."
	if(owner.stat && !stat_allowed)
		return "Not when you're incapacitated."
	if(owner.is_muzzled())
		return "Mmmf mrrfff!"
	return clothes_req ? get_clothes_problem() : null

/datum/action/spell/proc/get_clothes_problem()
	if(!ishuman(owner))
		return "You aren't a human, Why are you trying to cast a human spell, silly non-human? Casting human spells is for humans."
	var/mob/living/carbon/human/caster = owner
	if(!istype(caster.wear_suit, /obj/item/clothing/suit/wizrobe) && !istype(caster.wear_suit, /obj/item/clothing/suit/space/rig/wizard))
		return "I don't feel strong enough without my robe."
	if(!istype(caster.shoes, /obj/item/clothing/shoes/sandal))
		return "I don't feel strong enough without my sandals."
	if(!istype(caster.head, /obj/item/clothing/head/wizard) && !istype(caster.head, /obj/item/clothing/head/helmet/space/rig/wizard))
		return "I don't feel strong enough without my hat."
	return null

/datum/action/spell/get_button_name()
	return isnotnull(charges) ? "[name] ([charges])" : name

/datum/action/spell/update_button(available = is_available())
	var/state = available ? "ready" : "base"
	if(is_aiming())
		state = "aiming"
	background_icon_state = "[theme]_[state]"
	. = ..(available)

// Returns everything that the spell is going to affect, or an empty list if it shouldn't be cast.
/datum/action/spell/proc/choose_targets(mob/living/user)
	RETURN_TYPE(/list)

	return list()

/*
 * perform()
 *
 * Casts the spell on the provided targets.
 * If recharge is FALSE then it can be used again straight away, for spells which are a part of another one.
 */
/datum/action/spell/proc/perform(list/targets, mob/living/user, recharge = TRUE)
	before_cast(targets)
	speak_invocation(user)
	if(recharge)
		start_cooldown(cooldown_time)
	if(prob(critfailchance))
		critfail(targets, user)
	else
		cast(targets, user)
	after_cast(targets)

// Returns what the caster says.
// Half of the time the spaces are replaced, as saying the same thing over and over would get them automatically muted.
/datum/action/spell/proc/get_invocation()
	return prob(50) ? invocation : replacetext(invocation, " ", "`")

/datum/action/spell/proc/speak_invocation(mob/living/user)
	if(invocation_type == "none")
		return
	if(invocation_type == "whisper")
		user.whisper(get_invocation())
	else
		user.say(get_invocation())

/datum/action/spell/proc/before_cast(list/targets)
	if(!overlay)
		return
	for(var/atom/subject in targets)
		var/obj/effect/overlay/spell = new /obj/effect/overlay(isliving(subject) ? subject.loc : subject)
		spell.icon = overlay_icon
		spell.icon_state = overlay_icon_state
		spell.anchored = TRUE
		spell.density = FALSE
		QDEL_IN(spell, overlay_lifespan)

/datum/action/spell/proc/after_cast(list/targets)
	for(var/atom/subject in targets)
		var/location = subject
		if(isliving(subject))
			location = subject.loc
			if(message)
				to_chat(subject, message)
		if(sparks_spread)
			make_sparks(sparks_amt, FALSE, location)
		switch(smoke_spread)
			if(1)
				make_smoke(smoke_amt, FALSE, location)
			if(2)
				make_bad_smoke(smoke_amt, FALSE, location)

/datum/action/spell/proc/cast(list/targets, mob/living/user)
	return

/datum/action/spell/proc/critfail(list/targets, mob/living/user)
	return

// Gives back whatever casting this cost, for when it turns out not to have worked.
/datum/action/spell/proc/revert_cast(mob/living/user)
	if(isnotnull(charges))
		charges++
	if(isnotnull(holder_var_type))
		adjust_var(user, holder_var_type, -holder_var_amount)
	reset_cooldown()

// Adjusts one of the provided mob's vars, some of which need to be done in a certain way.
/datum/action/spell/proc/adjust_var(mob/living/subject, type, amount)
	switch(type)
		if("bruteloss")
			subject.adjustBruteLoss(amount)
		if("fireloss")
			subject.adjustFireLoss(amount)
		if("toxloss")
			subject.adjustToxLoss(amount)
		if("oxyloss")
			subject.adjustOxyLoss(amount)
		if("stunned")
			subject.AdjustStunned(amount)
		if("weakened")
			subject.AdjustWeakened(amount)
		if("paralysis")
			subject.AdjustParalysis(amount)
		else
			subject.vars[type] += amount //I bear no responsibility for the runtimes that'll happen if you try to adjust non-numeric or even non-existant vars

/*
 * Targeted Spells
 *
 * These affect either one mob, or several of the ones nearby.
 */
/datum/action/spell/targeted
	var/max_targets = 1 // 1 lets the caster aim at somebody, more picks that many at random and 0 affects everybody in range.
	var/target_ignore_prev = TRUE // If more than one is picked at random, this stops the same one from being picked twice.
	var/include_user = FALSE // Whether this can affect the caster.

// Spells without any range are always cast on the caster.
/datum/action/spell/targeted/needs_aiming()
	return max_targets == 1 && range >= 0

/datum/action/spell/targeted/choose_targets(mob/living/user)
	if(range < 0)
		return include_user ? list(user) : list()

	var/list/mob/living/possible_targets = get_possible_targets(user)
	if(!max_targets)
		return possible_targets

	. = list()
	for(var/i in 1 to max_targets)
		if(!length(possible_targets))
			break
		. += target_ignore_prev ? pick_n_take(possible_targets) : pick(possible_targets)

/datum/action/spell/targeted/proc/get_possible_targets(mob/living/user)
	RETURN_TYPE(/list/mob/living)

	. = list()
	for(var/mob/living/possible_target in view_or_range(range, user, selection_type))
		if(include_user || possible_target != user)
			. += possible_target

// Clicking on the same turf as somebody counts too, as they could be hard to click on.
/datum/action/spell/targeted/get_aimed_target(atom/clicked)
	var/list/mob/living/possible_targets = get_possible_targets(owner)
	if(clicked in possible_targets)
		return clicked
	var/turf/clicked_turf = GET_TURF(clicked)
	for_no_type_check(var/mob/living/possible_target, possible_targets)
		if(possible_target.loc == clicked_turf)
			return possible_target
	return null

/*
 * Area Spells
 *
 * These affect all of the nearby turfs.
 */
/datum/action/spell/aoe_turf
	var/inner_radius = -1 // Any turfs within this are left out, for making rings.

/datum/action/spell/aoe_turf/choose_targets(mob/living/user)
	. = list()
	for(var/turf/T in view_or_range(range, user, selection_type))
		. += T
	if(inner_radius >= 0)
		. -= view_or_range(inner_radius, user, selection_type)

/*
 * Mob Procs
 */
// Gives us a new spell of the provided type.
/mob/living/proc/add_spell(spell_type)
	var/datum/action/spell/spell = new spell_type()
	spell.grant(src)

/mob/living/proc/get_spells()
	RETURN_TYPE(/list/datum/action/spell)

	. = list()
	for(var/datum/action/spell/spell in actions)
		. += spell

/mob/living/proc/remove_spells()
	for_no_type_check(var/datum/action/spell/spell, get_spells())
		qdel(spell)