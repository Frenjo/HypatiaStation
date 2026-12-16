/*
 * Uplink Items
 *
 * Something which can be bought from an uplink.
 * Categories are headings in the window and can't be bought. They and their items are shown in the order that they're defined.
 * These are shared by every uplink, so they must never be modified.
 */
/decl/hierarchy/uplink_item
	name = "Uplink Items"
	sort_children = FALSE

	var/obj/item/path	// The typepath of the item to create.
	var/cost = 1		// How many telecrystals this costs.
	var/stat_code		// The code used to count purchases in the round statistics.

// Categories
/decl/hierarchy/uplink_item/visible_weapons
	name = "Highly Visible and Dangerous Weapons"

/decl/hierarchy/uplink_item/stealthy_weapons
	name = "Stealthy and Inconspicuous Weapons"

/decl/hierarchy/uplink_item/stealth_items
	name = "Stealth and Camouflage Items"

/decl/hierarchy/uplink_item/tools
	name = "Devices and Tools"

/decl/hierarchy/uplink_item/implants
	name = "Implants"

/decl/hierarchy/uplink_item/badassery
	name = "(Pointless) Badassery"

/decl/hierarchy/uplink_item/proc/can_buy(obj/item/uplink/hidden/uplink)
	SHOULD_NOT_OVERRIDE(TRUE)

	return !is_category() && cost <= uplink.uses

// Creates and returns whatever was bought, without charging for it.
/decl/hierarchy/uplink_item/proc/get_goods(mob/living/carbon/human/user)
	RETURN_TYPE(/obj/item)

	return new path(GET_TURF(user))

/*
 * buy()
 *
 * Gives the item to the user and takes its cost from the uplink.
 * Random purchases are counted separately in the statistics.
 * Returns TRUE if it was bought, FALSE if not.
 */
/decl/hierarchy/uplink_item/proc/buy(obj/item/uplink/hidden/uplink, mob/living/carbon/human/user, random = FALSE)
	SHOULD_NOT_OVERRIDE(TRUE)

	if(!can_buy(uplink))
		return FALSE
	var/obj/item/goods = get_goods(user)
	if(isnull(goods))
		return FALSE

	uplink.uses -= cost
	user.put_in_hands(goods)
	feedback_add_details("traitor_uplink_items_bought", random ? "RN" : stat_code)
	log_game("[key_name(user)] bought [name][random ? " (random)" : ""] from an uplink for [cost] telecrystals.")
	return TRUE