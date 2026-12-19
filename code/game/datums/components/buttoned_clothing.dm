/*
 * Buttoned Clothing
 *
 * Gives a suit a verb that buttons and unbuttons it.
 * The suit needs a closed icon state, and an open one with the same name followed by "_open".
 */
/datum/component/buttoned_clothing
	VAR_PRIVATE/garment_name // What the suit is called in messages.
	VAR_PRIVATE/toggle_verb // The verb that was given to the suit, which has its own name.

/datum/component/buttoned_clothing/initialise(garment_name, verb_name)
	. = ..()
	if(!istype(parent_datum, /obj/item/clothing/suit))
		. = FALSE
		CRASH("A buttoned clothing component was added to a non-suit: [parent_datum.type]!")

	src.garment_name = garment_name

	var/obj/item/clothing/suit/parent = parent_datum
	// This is the only way to give a verb a different name for each type.
	toggle_verb = new /obj/item/clothing/suit/proc/toggle_buttons(parent, verb_name)
	parent.verbs += toggle_verb

/datum/component/buttoned_clothing/Destroy()
	var/obj/item/clothing/suit/parent = parent_datum
	parent?.verbs -= toggle_verb
	return ..()

/datum/component/buttoned_clothing/proc/toggle(mob/user)
	var/obj/item/clothing/suit/parent = parent_datum
	if(findtext(parent.icon_state, "_open", -5))
		parent.icon_state = copytext(parent.icon_state, 1, -5)
		to_chat(user, "You button up the [garment_name].")
	else
		parent.icon_state += "_open"
		to_chat(user, "You unbutton the [garment_name].")
	user.update_inv_wear_suit() // So our overlays update.

// This is only given to suits with the component, which also gives it a more specific name.
/obj/item/clothing/suit/proc/toggle_buttons()
	set category = null
	set name = "Toggle Buttons"
	set src in usr

	if(!usr.canmove || usr.stat || usr.restrained())
		return
	var/datum/component/buttoned_clothing/buttons = get_component(/datum/component/buttoned_clothing)
	buttons?.toggle(usr)