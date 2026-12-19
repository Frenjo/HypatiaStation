/*
 * Wallet
 *
 * Shows the first ID card placed inside on the front.
 */
/datum/storage/wallet/remove_from_storage(obj/item/W, atom/new_location)
	. = ..(W, new_location)
	if(.)
		var/obj/item/storage/wallet/wallet = holder
		if(W == wallet.front_id)
			wallet.front_id = null
			wallet.name = initial(wallet.name)
			wallet.update_icon()

/datum/storage/wallet/handle_item_insertion(obj/item/W, prevent_warning = 0)
	. = ..(W, prevent_warning)
	if(.)
		var/obj/item/storage/wallet/wallet = holder
		if(!wallet.front_id && istype(W, /obj/item/card/id))
			wallet.front_id = W
			wallet.name = "[wallet.name] ([wallet.front_id])"
			wallet.update_icon()