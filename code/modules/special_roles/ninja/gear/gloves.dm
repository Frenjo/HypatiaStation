/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<SPACE NINJA GLOVES>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
*/

/*
	Dear ninja gloves

	This isn't because I like you
	this is because your father is a bastard

	...
	I guess you're a little cool.
	 -Sayu
*/

/obj/item/clothing/gloves/ninja
	desc = "These nano-enhanced gloves insulate from electricity and provide fire resistance."
	name = "ninja gloves"
	icon_state = "s-ninja"
	item_state = "s-ninja"
	siemens_coefficient = 0
	species_restricted = null

	/// If the gloves are currently draining or downloading something.
	var/draining = FALSE
	/// If special interaction is turned on.
	var/candrain = FALSE
	/// The least and most power that can be drained each second.
	var/mindrain = 200
	var/maxdrain = 400
	/// The targeted ability which will be used on the next thing that the ninja clicks, if any.
	var/datum/action/ninja/ability/targeted/selected_ability = null

// What the gloves do depends on what they touched, see attack_ninja() on each thing.
/obj/item/clothing/gloves/ninja/Touch(atom/A, proximity)
	if(isnotnull(selected_ability))
		selected_ability.click_on(A)
		return TRUE
	if(!proximity || !candrain || draining)
		return FALSE

	var/mob/living/carbon/human/ninja = loc
	if(!istype(ninja))
		return FALSE // what
	var/obj/item/clothing/suit/space/ninja/suit = ninja.wear_suit
	if(!istype(suit))
		return FALSE
	return A.attack_ninja(src, ninja, suit)

//=======//GENERAL PROCS//=======//

/datum/action/ninja/interaction
	name = "Toggle Interaction"
	button_icon_state = "interaction"

/datum/action/ninja/interaction/is_active()
	var/obj/item/clothing/suit/space/ninja/suit = target
	return suit.n_gloves?.candrain

/datum/action/ninja/interaction/trigger()
	. = ..()
	if(!.)
		return
	var/obj/item/clothing/suit/space/ninja/suit = target
	suit.n_gloves.toggle_interaction(owner)

/obj/item/clothing/gloves/ninja/proc/toggle_interaction(mob/living/carbon/human/ninja)
	candrain = !candrain
	to_chat(ninja, "You <b>[candrain ? "enable" : "disable"]</b> special interaction.")

/obj/item/clothing/gloves/ninja/get_examine_text(mob/user)
	. = ..()
	if(user != loc)
		return
	if(!can_remove)
		. += SPAN_INFO("The energy drain mechanism is <em>[candrain ? "active" : "inactive"]</em>.")