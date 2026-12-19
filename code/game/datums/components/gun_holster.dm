/*
 * Gun Holster
 *
 * Lets an item hold a single handgun, which is kept inside the item itself.
 * This also gives the item the "Holster" verb, which either holsters the gun in somebody's hand or draws the one that's holstered.
 */
/datum/component/gun_holster
	VAR_PRIVATE/obj/item/gun/holstered = null

/datum/component/gun_holster/initialise()
	. = ..()
	if(!isitem(parent_datum))
		. = FALSE
		CRASH("A gun holster component was added to a non-item: [parent_datum.type]!")

	var/obj/item/parent = parent_datum
	parent.verbs += /obj/item/proc/use_holster

/datum/component/gun_holster/Destroy()
	var/obj/item/parent = parent_datum
	parent?.verbs -= /obj/item/proc/use_holster
	holstered = null
	return ..()

/datum/component/gun_holster/proc/get_holstered()
	RETURN_TYPE(/obj/item/gun)

	return holstered

// Subtypes can override this to specify what can be holstered.
/datum/component/gun_holster/proc/can_holster(obj/item/gun/gun)
	return gun.isHandgun()

// Holsters the gun in the user's active hand, or draws the one that's already holstered.
/datum/component/gun_holster/proc/use(mob/living/user)
	if(isnotnull(holstered))
		unholster(user)
		return

	var/obj/item/gun/gun = user.get_active_hand()
	if(!istype(gun))
		to_chat(user, SPAN_INFO("You need your gun equipped to holster it."))
		return
	holster(gun, user)

/datum/component/gun_holster/proc/holster(obj/item/gun/gun, mob/user)
	if(isnotnull(holstered))
		to_chat(user, SPAN_WARNING("There is already \a [holstered] holstered here!"))
		return
	if(!istype(gun))
		to_chat(user, SPAN_WARNING("Only guns can be holstered!"))
		return
	if(!can_holster(gun))
		to_chat(user, SPAN_WARNING("\The [gun] won't fit in \the [parent_datum]!"))
		return

	holstered = gun
	user.drop_from_inventory(holstered)
	holstered.forceMove(parent_datum)
	holstered.add_fingerprint(user)
	user.visible_message(
		SPAN_INFO("\The [user] holsters \the [holstered]."),
		"You holster \the [holstered]."
	)

/datum/component/gun_holster/proc/unholster(mob/user)
	if(isnull(holstered))
		return
	if(isobj(user.get_active_hand()) && isobj(user.get_inactive_hand()))
		to_chat(user, SPAN_WARNING("You need an empty hand to draw \the [holstered]!"))
		return

	if(user.a_intent == INTENT_HARM)
		user.visible_message(
			SPAN_WARNING("\The [user] draws \the [holstered], ready to shoot!"),
			SPAN_WARNING("You draw \the [holstered], ready to shoot!")
		)
	else
		user.visible_message(
			SPAN_INFO("\The [user] draws \the [holstered], pointing it at the ground."),
			SPAN_INFO("You draw \the [holstered], pointing it at the ground.")
		)
	user.put_in_hands(holstered)
	holstered.add_fingerprint(user)
	holstered = null

/*
 * Holster Verb
 *
 * This is only given to items which have a holster, or a uniform with one attached to it.
 */
/obj/item/proc/use_holster()
	set category = PANEL_OBJECT
	set name = "Holster"
	set src in usr

	if(!isliving(usr) || usr.stat)
		return
	var/datum/component/gun_holster/holster = get_holster()
	holster?.use(usr)

// Returns the holster that this item's "Holster" verb uses, if any, or null.
/obj/item/proc/get_holster()
	RETURN_TYPE(/datum/component/gun_holster)

	return get_component(/datum/component/gun_holster)

/obj/item/clothing/under/get_holster()
	return hastie?.get_holster()

// Includes the gun in this item's own holster.
/obj/item/return_inv()
	. = ..()
	var/datum/component/gun_holster/holster = get_component(/datum/component/gun_holster)
	var/obj/item/gun/holstered = holster?.get_holstered()
	if(isnotnull(holstered))
		. |= holstered