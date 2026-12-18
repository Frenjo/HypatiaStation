/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<KAMIKAZE: SHADOW WALK>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
*/

// Lets the ninja walk through walls. Also makes you move like you're on crack.
/datum/action/ninja/shadow_walk
	name = "Shadow Walk"
	button_icon_state = "shadow_walk"
	background_icon = 'icons/hud/ninja_action.dmi'
	background_icon_state = "kamikaze_off"
	active_background_icon_state = "kamikaze_on"

/datum/action/ninja/shadow_walk/is_active()
	return owner?.incorporeal_move

/datum/action/ninja/shadow_walk/trigger()
	. = ..()
	if(!.)
		return

	owner.incorporeal_move = owner.incorporeal_move ? 0 : 2
	to_chat(owner, SPAN_INFO("You will [owner.incorporeal_move ? "now" : "no longer"] phase through solid matter."))
	var/obj/item/clothing/suit/space/ninja/suit = target
	suit.update_actions() // Most abilities can't be used while this is on.