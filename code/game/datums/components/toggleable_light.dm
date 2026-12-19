/*
 * Toggleable Light
 *
 * Lets an item have a light that can be switched on and off.
 * The light belongs to the item itself, and shines from whoever is holding or wearing it.
 */
/datum/component/toggleable_light
	VAR_PRIVATE/on = FALSE
	VAR_PRIVATE/range = 0

/datum/component/toggleable_light/initialise(light_range, starts_on = FALSE)
	. = ..()
	if(!isitem(parent_datum))
		. = FALSE
		CRASH("A toggleable light component was added to a non-item: [parent_datum.type]!")

	range = light_range
	if(starts_on)
		set_on(TRUE)

/datum/component/toggleable_light/Destroy()
	var/obj/item/parent = parent_datum
	parent?.set_light(0)
	return ..()

/datum/component/toggleable_light/proc/is_on()
	return on

/datum/component/toggleable_light/proc/set_on(new_on)
	var/obj/item/parent = parent_datum
	on = new_on
	parent.set_light(on ? range : 0)
	parent.update_icon()

// Switches the light on or off on behalf of the user. Returns TRUE if successful, FALSE if not.
/datum/component/toggleable_light/proc/toggle(mob/user)
	if(!isturf(user.loc))
		to_chat(user, "You cannot turn the light on while in this [user.loc].") // To prevent some lighting anomalies.
		return FALSE

	set_on(!on)
	return TRUE