/mob/living/carbon/primitive/show_inv(mob/user)
	user.set_machine(src)
	var/dat = {"
	<B><HR><FONT size=3>[name]</FONT></B>
	<BR><HR>
	[get_inv_row("Head", SLOT_ID_HEAD)]
	[get_inv_row("Mouth", SLOT_ID_R_HAND)]
	[get_inv_row("Back", SLOT_ID_BACK)]
	<BR><A href='byond://?src=\ref[user];refresh=1'>Refresh</A>
	<BR>"}
	SHOW_BROWSER(user, dat, "window=mob[name];size=325x500")
	onclose(user, "mob[name]")

// Primitives don't have a face that would fit a mask or any hands, so they hold things in their mouth instead.
// It uses the right hand's slot, which means that everything else can still treat it as their active hand.
/mob/living/carbon/primitive/get_inventory_slots()
	var/static/list/slots = list(SLOT_ID_BACK, SLOT_ID_HEAD, SLOT_ID_R_HAND, SLOT_ID_IN_BACKPACK)
	return slots

/mob/living/carbon/primitive/swap_hand()
	return

/mob/living/carbon/primitive/put_in_l_hand(obj/item/W)
	return FALSE

/mob/living/carbon/primitive/put_in_r_hand(obj/item/W)
	// Telekinetic grabs only take up the slot, they aren't really in our mouth.
	if(istype(W) && isnull(r_hand) && !fits_in_mouth(W) && !istype(W, /obj/item/tk_grab))
		to_chat(src, SPAN_WARNING("\The [W] won't fit in your mouth!"))
		if(W.loc == src) // They were wearing it, so it slips off them instead.
			drop_from_inventory(W)
		return FALSE

	. = ..()
	if(.)
		swallow_held_item()

// Returns TRUE if the item is small enough to be held in our mouth.
/mob/living/carbon/primitive/proc/fits_in_mouth(obj/item/W)
	return W.w_class <= WEIGHT_CLASS_SMALL

/mob/living/carbon/primitive/can_fit_in_slot(obj/item/item, slot)
	if(slot == SLOT_ID_R_HAND && !fits_in_mouth(item))
		return FALSE
	// We're too small to carry anybody else on our head.
	if(slot == SLOT_ID_HEAD && istype(item, /obj/item/holder))
		return FALSE
	return ..()

// Eats or drinks whatever just got put in our mouth, if that's possible.
/mob/living/carbon/primitive/proc/swallow_held_item()
	set waitfor = FALSE

	var/obj/item/reagent_holder/meal = r_hand
	if(!istype(meal))
		return
	sleep(0) // Lets whatever gave us this finish with it first.
	if(meal != r_hand || GC_DESTROYED(meal) || stat != CONSCIOUS)
		return

	// Food and pills get swallowed whole.
	var/obj/item/reagent_holder/food/snacks/snack = meal
	if(istype(snack) || istype(meal, /obj/item/reagent_holder/pill))
		visible_message(
			SPAN_NOTICE("\The [src] swallows \the [meal] whole."),
			SPAN_NOTICE("You swallow \the [meal] whole.")
		)
		playsound(src, 'sound/items/eatfood.ogg', rand(10, 50), 1)
		meal.reagents?.trans_to_ingest(src, meal.reagents.total_volume)

		// Anything that can't be eaten gets spat back out.
		if(istype(snack))
			if(ispath(snack.trash, /obj/item))
				new snack.trash(GET_TURF(src))
			else if(isitem(snack.trash))
				var/obj/item/trash = snack.trash
				trash.forceMove(GET_TURF(src))

		drop_from_inventory(meal)
		qdel(meal)
		return

	// Drinks and beakers only get emptied, if they're open.
	if(!istype(meal, /obj/item/reagent_holder/food) && !istype(meal, /obj/item/reagent_holder/glass))
		return
	if(!meal.is_open_container() || !meal.reagents?.total_volume)
		return
	visible_message(
		SPAN_NOTICE("\The [src] drains \the [meal]."),
		SPAN_NOTICE("You drain \the [meal].")
	)
	playsound(src, 'sound/items/drink.ogg', rand(10, 50), 1)
	meal.reagents.trans_to_ingest(src, meal.reagents.total_volume)

/mob/living/carbon/primitive/abiotic(full_body = FALSE)
	if(full_body && isnotnull(head))
		return TRUE
	return ..()

/mob/living/carbon/primitive/equip_to_slot(obj/item/W, slot, redraw_mob = 1)
	. = ..()
	if(. && slot == SLOT_ID_R_HAND)
		swallow_held_item()