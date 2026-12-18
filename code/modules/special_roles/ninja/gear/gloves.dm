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

// What the gloves do depends on what they touched, see attack_ninja() on each thing.
/obj/item/clothing/gloves/ninja/Touch(atom/A, proximity)
	if(!proximity || !candrain || draining) // todo: you could add ninja stars or computer hacking here
		return FALSE

	var/mob/living/carbon/human/ninja = loc
	if(!istype(ninja))
		return FALSE // what
	var/obj/item/clothing/suit/space/ninja/suit = ninja.wear_suit
	if(!istype(suit))
		return FALSE
	return A.attack_ninja(src, ninja, suit)

//=======//GENERAL PROCS//=======//

/obj/item/clothing/gloves/ninja/proc/toggled()
	set name = "Toggle Interaction"
	set desc = "Toggles special interaction on or off."
	set category = "Ninja Equip"

	var/mob/living/carbon/human/U = loc
	to_chat(U, "You <b>[candrain ? "disable" : "enable"]</b> special interaction.")
	candrain = !candrain

/obj/item/clothing/gloves/ninja/get_examine_text(mob/user)
	. = ..()
	if(user != loc)
		return
	if(!can_remove)
		. += SPAN_INFO("The energy drain mechanism is <em>[candrain ? "active" : "inactive"]</em>.")