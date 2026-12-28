/*
 * Changeling Actions
 *
 * The buttons for a changeling's powers and for evolving more of them, which are given to their body by make_changeling().
 */
/datum/action/ability/changeling
	background_icon = 'icons/hud/changeling_action.dmi'
	button_icon = 'icons/hud/changeling_action.dmi'

/datum/action/ability/changeling/proc/get_changeling()
	RETURN_TYPE(/datum/changeling)

	return owner.mind?.changeling

/*
 * Evolution Menu
 */
/datum/action/ability/changeling/evolution_menu
	name = "Evolution Menu"
	button_icon_state = "sting"

/datum/action/ability/changeling/evolution_menu/perform(mob/living/user, chosen)
	get_changeling()?.show_evolution_menu(user)

/*
 * Powers
 *
 * What each of these does is decided by its /decl/changeling_power.
 */
/datum/action/ability/changeling/power
	var/decl/changeling_power/power = null

/datum/action/ability/changeling/power/New(atom/movable/new_target, decl/changeling_power/new_power)
	. = ..()
	power = new_power
	name = power.button_name || power.name
	button_icon_state = power.button_icon_state
	aimed = power.aimed

/datum/action/ability/changeling/power/get_cost()
	return power.chemical_cost

/datum/action/ability/changeling/power/get_problem()
	. = ..()
	if(isnotnull(.))
		return
	var/datum/changeling/changeling = get_changeling()
	return isnotnull(changeling) ? power.get_problem(owner, changeling) : "We have lost our powers."

/datum/action/ability/changeling/power/is_active()
	. = ..()
	if(.)
		return
	var/datum/changeling/changeling = get_changeling()
	return isnotnull(changeling) && power.is_active(owner, changeling)

/datum/action/ability/changeling/power/choose_before_aiming(mob/living/carbon/user)
	return power.choose_before_aiming(user, get_changeling())

/datum/action/ability/changeling/power/can_aim_at(mob/living/possible_target)
	return iscarbon(possible_target)

/datum/action/ability/changeling/power/get_aim_problem(atom/chosen)
	return power.get_aim_problem(owner, get_changeling(), chosen)

/datum/action/ability/changeling/power/choose_target(mob/living/carbon/user, atom/aimed_at)
	return aimed_at || power.choose_target(user, get_changeling())

/datum/action/ability/changeling/power/pay_costs(mob/living/carbon/user)
	power.pay_costs(user, get_changeling())
	if(power.cooldown)
		start_cooldown(power.cooldown)

/datum/action/ability/changeling/power/perform(mob/living/carbon/user, chosen)
	if(power.apply_power(user, get_changeling(), chosen) && isnotnull(power.feedback_tag))
		feedback_add_details("changeling_powers", power.feedback_tag)