/*
 * Sheet Snatcher
 *
 * Holds an amount of sheets instead of a number of items.
 */
/datum/storage/bag/sheet_snatcher
	ui_type = /datum/storage_ui/sheet_snatcher

	var/capacity = 300 //the number of sheets it can carry.

/datum/storage/bag/sheet_snatcher/robot
	capacity = 500//Borgs get more because >specialization

/datum/storage/bag/sheet_snatcher/proc/get_sheet_count()
	. = 0
	for(var/obj/item/stack/sheet/sheets in holder.contents)
		. += sheets.amount

// This doesn't have the usual checks.
/datum/storage/bag/sheet_snatcher/can_quick_empty(mob/user)
	return TRUE

/datum/storage/bag/sheet_snatcher/can_be_inserted(obj/item/W, stop_messages = 0)
	if(!istype(W, /obj/item/stack/sheet) || istype(W, /obj/item/stack/sheet/sandstone) || istype(W, /obj/item/stack/sheet/wood))
		if(!stop_messages)
			to_chat(usr, "The snatcher does not accept [W].")
		return FALSE //I don't care, but the existing code rejects them for not being "sheets" *shrug* -Sayu
	if(capacity == get_sheet_count())//If it's full, you're done
		if(!stop_messages)
			to_chat(usr, SPAN_WARNING("The snatcher is full."))
		return FALSE
	return TRUE

// Modified handle_item_insertion.  Would prefer not to, but...
/datum/storage/bag/sheet_snatcher/handle_item_insertion(obj/item/W, prevent_warning = 0)
	var/obj/item/stack/sheet/S = W
	if(!istype(S))
		return FALSE

	var/amount
	var/inserted = 0
	var/current = get_sheet_count()
	if(capacity < current + S.amount)//If the stack will fill it up
		amount = capacity - current
	else
		amount = S.amount

	for(var/obj/item/stack/sheet/sheet in holder.contents)
		if(S.type == sheet.type) // we are violating the amount limitation because these are not sane objects
			sheet.amount += amount	// they should only be removed through procs in this file, which split them up.
			S.amount -= amount
			inserted = 1
			break

	if(!inserted || !S.amount)
		usr.u_equip(S)
		usr.update_icons()	//update our overlays
		if (usr.client && usr.s_active != src)
			usr.client.screen -= S
		S.dropped(usr)
		if(!S.amount)
			qdel(S)
		else
			S.forceMove(holder)

	refresh_ui(usr)
	holder.update_icon()
	return TRUE

// Modified quick_empty verb drops appropriate sized stacks
/datum/storage/bag/sheet_snatcher/quick_empty(mob/user)
	var/location = GET_TURF(holder)
	for(var/obj/item/stack/sheet/S in holder.contents)
		while(S.amount)
			var/obj/item/stack/sheet/N = new S.type(location)
			var/stacksize = min(S.amount, N.max_amount)
			N.amount = stacksize
			S.amount -= stacksize
		if(!S.amount)
			qdel(S) // todo: there's probably something missing here
	refresh_ui(usr)
	holder.update_icon()

// Instead of removing
/datum/storage/bag/sheet_snatcher/remove_from_storage(obj/item/W, atom/new_location)
	var/obj/item/stack/sheet/S = W
	if(!istype(S))
		return FALSE

	//I would prefer to drop a new stack, but the item/attack_hand code
	// that calls this can't recieve a different object than you clicked on.
	//Therefore, make a new stack internally that has the remainder.
	// -Sayu

	if(S.amount > S.max_amount)
		var/obj/item/stack/sheet/temp = new S.type(holder)
		temp.amount = S.amount - S.max_amount
		S.amount = S.max_amount

	return ..(S,new_location)

// Sets up numbered display to show the stack size of each stored mineral
// NOTE: numbered display is turned off currently because it's broken
/datum/storage_ui/sheet_snatcher/get_numbered_contents()
	. = list()
	for(var/obj/item/stack/sheet/I in storage.holder.contents)
		var/datum/numbered_display/D = new /datum/numbered_display(I)
		D.number = I.amount
		. += D