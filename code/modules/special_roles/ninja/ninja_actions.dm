/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<SPACE NINJA ACTIONS>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
The buttons at the top of a ninja's screen, see /datum/action.
Each one is in the same file as whatever it controls, the abilities are in the abilities folder.
*/

/datum/action/ninja
	button_icon = 'icons/hud/ninja_action.dmi'

	/// The button's background while this is turned on.
	var/active_background_icon_state = "blank_on"

/datum/action/ninja/trigger()
	. = ..()
	if(.)
		return
	var/problem = get_problem()
	if(isnotnull(problem) && isnotnull(owner))
		to_chat(owner, SPAN_WARNING(problem))

/datum/action/ninja/is_available()
	return ..() && isnull(get_problem())

/datum/action/ninja/update_button()
	if(is_active())
		background_icon = 'icons/hud/ninja_action.dmi'
		background_icon_state = active_background_icon_state
	else
		background_icon = initial(background_icon)
		background_icon_state = initial(background_icon_state)
	. = ..()

// Returns TRUE if this is currently turned on, or waiting for a target.
/datum/action/ninja/proc/is_active()
	return FALSE

// Returns the reason why this can't be used at the moment, or null if it can.
/datum/action/ninja/proc/get_problem()
	return null

//=======//THE SUIT'S ACTIONS//=======//

// Returns the types of the actions that the suit currently gives to its wearer, in order from left to right.
/obj/item/clothing/suit/space/ninja/proc/get_action_types()
	. = list(/datum/action/ninja/suit_power)
	if(!is_suit_initialized)
		return

	if(kamikaze)
		. += list(
			/datum/action/ninja/ability/energy_blade/kamikaze,
			/datum/action/ninja/ability/energy_star,
			/datum/action/ninja/ability/em_burst,
			/datum/action/ninja/ability/smoke_bomb,
			/datum/action/ninja/ability/adrenaline_boost,
			/datum/action/ninja/shadow_walk,
			/datum/action/ninja/ability/phase_slayer,
			/datum/action/ninja/ability/spider_mirage
		)
		return

	. += list(
		/datum/action/ninja/spideros,
		/datum/action/ninja/stealth,
		/datum/action/ninja/ability/targeted/phase_shift,
		/datum/action/ninja/ability/energy_blade,
		/datum/action/ninja/ability/energy_star,
		/datum/action/ninja/ability/targeted/energy_net,
		/datum/action/ninja/ability/em_burst,
		/datum/action/ninja/ability/smoke_bomb,
		/datum/action/ninja/ability/adrenaline_boost,
		/datum/action/ninja/interaction
	)

// Gives the wearer all of the suit's actions. This should be called again whenever get_action_types() changes.
/obj/item/clothing/suit/space/ninja/grant_actions(mob/living/carbon/human/wearer)
	remove_actions(wearer)
	if(!istype(wearer) || wearer.wear_suit != src)
		return

	actions = list()
	for(var/action_type in get_action_types())
		var/datum/action/ninja/action = new action_type(src)
		actions.Add(action)
		action.grant(wearer, FALSE)

	// This keeps the mask's actions after the suit's ones.
	var/obj/item/clothing/mask/gas/voice/ninja/mask = wearer.wear_mask
	if(istype(mask))
		mask.grant_actions(wearer)
	wearer.update_action_buttons()

/obj/item/clothing/suit/space/ninja/remove_actions(mob/living/wearer)
	QDEL_LIST(actions)
	actions = null

// Takes away the wearer's abilities, but leaves the rest of their actions.
/obj/item/clothing/suit/space/ninja/proc/remove_abilities()
	for(var/datum/action/ninja/ability/ability in actions)
		actions.Remove(ability)
		qdel(ability)

// Updates the wearer's buttons, this should be called whenever something that they show changes.
/obj/item/clothing/suit/space/ninja/proc/update_actions()
	for_no_type_check(var/datum/action/ninja/action, actions)
		action.update_button()