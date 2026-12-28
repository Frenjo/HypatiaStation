/*
 * Innate Actions
 *
 * Abilities that somebody has because of their species or what sort of creature they are.
 * Species have a list of these in inherent_actions.
 */
/datum/action/ability/innate
	check_flags = ACTION_CHECK_CONSCIOUS
	background_icon = 'icons/hud/innate_action.dmi'
	button_icon = 'icons/hud/innate_action.dmi'
	theme = "alien"

// Returns the typepaths of the actions that we were born with. Humans get theirs from their species instead.
/mob/living/proc/get_innate_actions()
	RETURN_TYPE(/list)

	return null

// Gives us new actions of the provided types.
/mob/living/proc/add_innate_actions(list/action_types)
	for(var/action_type in action_types)
		var/datum/action/ability/innate/action = new action_type()
		action.grant(src, FALSE)
	update_action_buttons()

// Hiding underneath things, for small creatures.
/datum/action/ability/innate/hide
	name = "Hide"
	theme = "plain"
	button_icon_state = "hide"

/datum/action/ability/innate/hide/is_active()
	return owner.layer == TURF_LAYER + 0.2

/datum/action/ability/innate/hide/perform(mob/living/user, chosen)
	if(is_active())
		user.layer = MOB_LAYER
		to_chat(user, SPAN_INFO("You have stopped hiding."))
	else
		user.layer = TURF_LAYER + 0.2
		to_chat(user, SPAN_INFO("You are now hiding."))

/datum/action/ability/innate/hide/xenomorph
	theme = "alien"

// Empties our stomach.
/datum/action/ability/innate/regurgitate
	name = "Regurgitate"
	button_icon_state = "regurgitate"

/datum/action/ability/innate/regurgitate/perform(mob/living/carbon/human/user, chosen)
	if(!length(user.stomach_contents))
		to_chat(user, SPAN_WARNING("There's nothing in your stomach."))
		return
	for(var/mob/swallowed in user.stomach_contents)
		user.stomach_contents.Remove(swallowed)
		swallowed.forceMove(user.loc)
	user.visible_message(SPAN_DANGER("[user] hurls out the contents of their stomach!"))

// Whispers silently to somebody over a distance.
/datum/action/ability/innate/psychic_whisper
	name = "Psychic Whisper"
	button_icon_state = "whisper"
	aimed = TRUE

	var/message = null

/datum/action/ability/innate/psychic_whisper/choose_target(mob/living/user, atom/aimed_at)
	message = sanitize(input(user, "Message:", "Psychic Whisper") as text | null)
	return message ? aimed_at : null

/datum/action/ability/innate/psychic_whisper/perform(mob/living/user, mob/living/chosen)
	log_say("PsychicWhisper: [key_name(user)]->[chosen.key] : [message]")
	to_chat(chosen, SPAN_ALIUM("You hear a strange, alien voice in your head... \italic [message]"))
	to_chat(user, SPAN_ALIUM("You said: \"[message]\" to [chosen]."))

/*
 * Physical Actions
 *
 * Attacks which take a moment to recover from. Using one of these means that the others can't be used until then either.
 */
/datum/action/ability/innate/physical
	var/recovery_time = 5 SECONDS

/datum/action/ability/innate/physical/get_problem()
	. = ..()
	if(isnotnull(.))
		return
	if(owner.is_stopped() || owner.lying)
		return "You cannot do that in your current state."
	if(owner.last_special > world.time) // This is also set by resisting.
		return "You need a moment to recover first."
	return null

/datum/action/ability/innate/physical/pay_costs(mob/living/user)
	user.last_special = world.time + recovery_time
	for(var/datum/action/ability/innate/physical/action in user.actions)
		action.start_cooldown(recovery_time)

// The ones which are used on whoever the owner clicks.
/datum/action/ability/innate/physical/targeted
	aimed = TRUE
	aim_range = 6

/datum/action/ability/innate/physical/targeted/can_aim_at(mob/living/possible_target)
	return !issilicon(possible_target)

/datum/action/ability/innate/physical/targeted/perform(mob/living/user, mob/living/chosen)
	user.face_atom(chosen)

// Tackles somebody down, or falls over trying.
/datum/action/ability/innate/physical/targeted/tackle
	name = "Tackle"
	button_icon_state = "tackle"

/datum/action/ability/innate/physical/targeted/tackle/get_problem()
	. = ..()
	if(isnull(.) && (owner.restrained() || owner.buckled))
		return "You cannot tackle someone in your current state."

/datum/action/ability/innate/physical/targeted/tackle/perform(mob/living/user, mob/living/chosen)
	. = ..()
	var/success = prob(75)
	if(success)
		chosen.Weaken(rand(0.5, 3))
	else
		user.Weaken(rand(2, 4))

	playsound(user.loc, 'sound/weapons/melee/pierce.ogg', 25, 1, -1)
	user.visible_message(SPAN_DANGER("[user] [success ? "has tackled" : "tried to tackle"] down [chosen]!"))

// Leaps at somebody and grabs them aggressively.
/datum/action/ability/innate/physical/targeted/leap
	name = "Leap"
	theme = "plain"
	button_icon_state = "leap"

	recovery_time = 10 SECONDS

/datum/action/ability/innate/physical/targeted/leap/perform(mob/living/carbon/human/user, mob/living/chosen)
	. = ..()
	user.status_flags |= LEAPING
	user.visible_message(SPAN_WARNING("<b>\The [user]</b> leaps at [chosen]!"))
	user.throw_at(get_step(GET_TURF(chosen), GET_TURF(user)), 5, 1, user)
	playsound(user.loc, 'sound/voice/shriek1.ogg', 50, 1)

	sleep(5)

	if(GC_DESTROYED(user))
		return
	user.status_flags &= ~LEAPING

	if(GC_DESTROYED(chosen) || !user.Adjacent(chosen))
		to_chat(user, SPAN_WARNING("You miss!"))
		return

	chosen.Weaken(5)
	if(isnotnull(user.l_hand) && isnotnull(user.r_hand))
		to_chat(user, SPAN_WARNING("You need to have one hand free to grab someone."))
		return

	var/obj/item/grab/grab = chosen.get_grabbed_by(user, TRUE)
	if(isnull(grab))
		return
	grab.state = GRAB_AGGRESSIVE
	grab.icon_state = "grabbed1"
	user.visible_message(SPAN_WARNING("<b>\The [user]</b> seizes [chosen] aggressively!"))

/datum/action/ability/innate/physical/targeted/leap/xenomorph
	theme = "alien"
	button_icon_state = "alien_leap"

// Rips out the guts of somebody that we're grabbing aggressively, or tears them apart.
/datum/action/ability/innate/physical/gut
	name = "Gut"
	button_icon_state = "gut"

/datum/action/ability/innate/physical/gut/choose_target(mob/living/user, atom/aimed_at)
	var/obj/item/grab/grab = locate() in user
	if(isnull(grab))
		to_chat(user, SPAN_WARNING("You are not grabbing anyone."))
		return null
	if(grab.state < GRAB_AGGRESSIVE)
		to_chat(user, SPAN_WARNING("You must have an aggressive grab to gut your prey!"))
		return null
	return grab.affecting

/datum/action/ability/innate/physical/gut/perform(mob/living/user, mob/living/chosen)
	user.visible_message(SPAN_WARNING("<b>\The [user]</b> rips viciously at \the [chosen]'s body with its claws!"))
	chosen.apply_damage(50, BRUTE)
	if(chosen.stat == DEAD)
		chosen.gib()