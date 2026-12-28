/*
 * Abilities
 *
 * Actions which somebody has because of what they are, such as a changeling's powers or a xenomorph's abilities.
 * Whatever they're used on is picked by choose_target(), then they're paid for and perform() does the rest.
 */
/datum/action/ability
	unavailable_colour = "#909090" // This keeps the picture recognisable.

	var/theme = null // Which of the backgrounds in background_icon the button uses, if there's more than one.
	var/choosing = FALSE // Whether the owner is currently choosing something.

	var/aimed = FALSE // Whether this is used by clicking on something.
	var/aim_range = 7 // How far away a mob can be to be clicked on.

// The target is always whoever has the ability, so that it's deleted along with them.
/datum/action/ability/grant(mob/living/new_owner, update_buttons = TRUE)
	target = new_owner
	. = ..()

/datum/action/ability/trigger()
	. = ..()
	if(.)
		use_ability()

/datum/action/ability/needs_aiming()
	return aimed

/datum/action/ability/prepare_to_aim()
	choosing = TRUE
	update_button()
	. = choose_before_aiming(owner)
	choosing = FALSE
	update_button()

// This is where to ask the user anything which they have to decide before aiming. Returns FALSE if they change their mind.
/datum/action/ability/proc/choose_before_aiming(mob/living/user)
	return TRUE

// This only aims at mobs unless it's overridden.
/datum/action/ability/get_aimed_target(atom/clicked)
	var/list/mob/living/possible_targets = list()
	for(var/mob/living/possible_target in oview(aim_range, owner))
		if(can_aim_at(possible_target))
			possible_targets.Add(possible_target)
	return get_clicked_mob(clicked, possible_targets)

// Returns TRUE if this can be used on the provided sort of mob.
/datum/action/ability/proc/can_aim_at(mob/living/possible_target)
	return TRUE

/datum/action/ability/use_on(atom/chosen)
	use_ability(chosen)

/datum/action/ability/get_problem()
	return choosing ? "You're already using [name]." : null

// Returns how much of whatever the owner uses for their abilities this costs, which is shown on the button.
/datum/action/ability/proc/get_cost()
	return 0

/datum/action/ability/get_button_name()
	var/cost = get_cost()
	return cost ? "[name] ([cost])" : name

// Returns TRUE if this is currently turned on, which gives the button a green border.
/datum/action/ability/proc/is_active()
	return is_aiming()

/datum/action/ability/update_button(available = is_available())
	background_icon_state = isnotnull(owner) && is_active() ? "active" : "ready"
	if(isnotnull(theme))
		background_icon_state = "[theme]_[background_icon_state]"
	. = ..(available)

/*
 * use_ability()
 *
 * Uses this ability, and pays for it. If it needed aiming then this is provided with what the owner clicked.
 */
/datum/action/ability/proc/use_ability(atom/aimed_at)
	var/mob/living/user = owner
	choosing = TRUE
	update_button()
	var/chosen = choose_target(user, aimed_at)
	choosing = FALSE

	if(GC_DESTROYED(src) || owner != user) // They could have lost this while they were choosing.
		return
	if(isnotnull(chosen) && check_available() && (isnull(aimed_at) || check_aim(aimed_at))) // Something could have happened to them or their target as well.
		pay_costs(user)
		perform(user, chosen)
	user.refresh_action_buttons() // This could have changed what else they're able to use.

// Returns whatever this is being used on, or null if it shouldn't be used. This is where to ask the user anything.
/datum/action/ability/proc/choose_target(mob/living/user, atom/aimed_at)
	return aimed_at || user

/datum/action/ability/proc/pay_costs(mob/living/user)
	return

/datum/action/ability/proc/perform(mob/living/user, chosen)
	return