/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<SUIT ITEMS>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
Putting cells, disks, beakers, AIs and pAIs into the suit.
*/

/obj/item/clothing/suit/space/ninja/attack_by(obj/item/I, mob/user)
	if(user != affecting) // Only the wearer can put things into the suit.
		return ..()

	if(istype(I, /obj/item/aicard))
		if(controller == NINJA_WEARER_CONTROL)
			I.transfer_ai("NINJASUIT", "AICARD", src, user)
		else
			to_chat(user, SPAN_WARNING("<B>ERROR</B>: Remote access channel disabled."))
		return TRUE

	if(istype(I, /obj/item/paicard) && isnull(pai))
		insert_pai(I, user)
		return TRUE

	if(istype(I, /obj/item/reagent_holder/glass))
		refill_reagents(I, user)
		return TRUE

	if(istype(I, /obj/item/cell))
		upgrade_cell(I, user)
		return TRUE

	if(istype(I, /obj/item/disk/tech))
		insert_tech_disk(I, user)
		return TRUE

	return ..()

/obj/item/clothing/suit/space/ninja/proc/insert_pai(obj/item/paicard/card, mob/user)
	user.drop_item()
	card.forceMove(src)
	pai = card
	to_chat(user, SPAN_INFO("You slot \the [card] into \the [src]."))
	updateUsrDialog()

// Returns the most that the suit can hold of the provided reagent.
// Radium is always special, because the adrenaline boosters use it as well.
/obj/item/clothing/suit/space/ninja/proc/get_reagent_capacity(reagent_type)
	. = adrenaline_max_volume
	if(reagent_type == /datum/reagent/radium)
		. += adrenaline_boosts * adrenaline_inject_volume

// Refills the suit's reagents from a container, one injection's worth at a time.
/obj/item/clothing/suit/space/ninja/proc/refill_reagents(obj/item/reagent_holder/glass/container, mob/user)
	var/total_transferred = 0
	for_no_type_check(var/datum/reagent/reagent_type, reagent_list)
		var/needed = get_reagent_capacity(reagent_type) - reagents.get_reagent_amount(reagent_type)
		var/injections = round(container.reagents.get_reagent_amount(reagent_type) / adrenaline_inject_volume)
		var/amount = min(needed, injections * adrenaline_inject_volume)
		if(amount <= 0)
			continue
		container.reagents.remove_reagent(reagent_type, amount, TRUE)
		reagents.add_reagent(reagent_type, amount)
		total_transferred += amount
		to_chat(user, "Added [amount] units of [reagent_type::name].")

	to_chat(user, "Replenished a total of [total_transferred || "zero"] chemical units.")

// Swaps the suit's cell for a bigger one, keeping the charge.
/obj/item/clothing/suit/space/ninja/proc/upgrade_cell(obj/item/cell/new_cell, mob/user)
	if(new_cell.maxcharge <= cell.maxcharge || !n_gloves?.interaction)
		return

	to_chat(user, SPAN_INFO("Higher maximum capacity detected.<br>Upgrading..."))
	if(!do_after(user, suit_action_delay) || !n_gloves?.interaction)
		to_chat(user, SPAN_WARNING("Procedure interrupted. Protocol terminated."))
		return

	var/obj/item/cell/old_cell = cell
	user.drop_item()
	new_cell.forceMove(src)
	new_cell.charge = min(new_cell.charge + old_cell.charge, new_cell.maxcharge)
	cell = new_cell

	old_cell.charge = 0
	old_cell.corrupt()
	old_cell.updateicon()
	old_cell.add_fingerprint(user)
	user.put_in_hands(old_cell)
	to_chat(user, SPAN_INFO("Upgrade complete. Maximum capacity: <b>[round(cell.maxcharge / 100)]</b>%"))

// Copies the research on a disk to the suit and wipes it, or stores the disk if it's blank.
/obj/item/clothing/suit/space/ninja/proc/insert_tech_disk(obj/item/disk/tech/disk, mob/user)
	if(isnotnull(disk.stored))
		to_chat(user, SPAN_INFO("Research information detected, processing..."))
		if(!do_after(user, suit_action_delay))
			to_chat(user, SPAN_WARNING("<B>ERROR</B>: Procedure interrupted. Process terminated."))
			return
		stored_research[disk.stored] = max(stored_research[disk.stored], disk.stored_level)
		disk.stored = null
		disk.stored_level = 0
		to_chat(user, SPAN_INFO("Data analysed and updated. Disk erased."))
		return

	if(isnotnull(t_disk))
		to_chat(user, SPAN_WARNING("There is already a disk in \the [src]."))
		return
	user.drop_item()
	disk.forceMove(src)
	t_disk = disk
	to_chat(user, SPAN_INFO("You slot \the [disk] into \the [src]."))