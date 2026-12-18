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
	name = "ninja gloves"
	desc = "These nano-enhanced gloves insulate from electricity and provide fire resistance."
	icon_state = "s-ninja"
	item_state = "s-ninja"
	siemens_coefficient = 0
	species_restricted = null

	/// If special interaction is turned on, this is what drains power and downloads research.
	var/interaction = FALSE
	/// If the gloves are currently draining or downloading something.
	var/draining = FALSE
	/// The least power that can be drained each second.
	var/min_drain = 200
	/// The most power that can be drained each second.
	var/max_drain = 400
	/// The targeted ability which will be used on the next thing that the ninja clicks, if any.
	var/datum/action/ninja/ability/targeted/selected_ability = null

// What the gloves do depends on what they touched, see attack_ninja() on each thing.
/obj/item/clothing/gloves/ninja/Touch(atom/A, proximity)
	if(isnotnull(selected_ability))
		selected_ability.click_on(A)
		return TRUE
	if(!proximity || !interaction || draining)
		return FALSE

	var/mob/living/carbon/human/ninja = loc
	if(!istype(ninja))
		return FALSE // what
	var/obj/item/clothing/suit/space/ninja/suit = ninja.wear_suit
	if(!istype(suit))
		return FALSE
	return A.attack_ninja(src, ninja, suit)

/obj/item/clothing/gloves/ninja/get_examine_text(mob/user)
	. = ..()
	if(user == loc && !can_remove)
		. += SPAN_INFO("The energy drain mechanism is <em>[interaction ? "active" : "inactive"]</em>.")

//=======//SPECIAL INTERACTION//=======//

/datum/action/ninja/interaction
	name = "Toggle Interaction"
	button_icon_state = "interaction"

/datum/action/ninja/interaction/is_active()
	var/obj/item/clothing/suit/space/ninja/suit = target
	return suit.n_gloves?.interaction

/datum/action/ninja/interaction/trigger()
	. = ..()
	if(!.)
		return
	var/obj/item/clothing/suit/space/ninja/suit = target
	suit.n_gloves.toggle_interaction(owner)

/obj/item/clothing/gloves/ninja/proc/toggle_interaction(mob/living/carbon/human/ninja)
	interaction = !interaction
	to_chat(ninja, "You <b>[interaction ? "enable" : "disable"]</b> special interaction.")

// Turns off special interaction and stops anything that it was doing.
/obj/item/clothing/gloves/ninja/proc/stop_interaction()
	interaction = FALSE
	draining = FALSE