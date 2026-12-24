/mob/living/carbon/primitive/show_inv(mob/user)
	user.set_machine(src)
	var/dat = {"
	<B><HR><FONT size=3>[name]</FONT></B>
	<BR><HR>
	<BR><B>Head:</B> <A href='byond://?src=\ref[src];item=head'>[(head ? head : "Nothing")]</A>
	<BR><B>Mouth:</B> <A href='byond://?src=\ref[src];item=mouth'>[(r_hand ? r_hand : "Nothing")]</A>
	<BR><B>Back:</B> <A href='byond://?src=\ref[src];item=back'>[(back ? back : "Nothing")]</A>
	<BR><A href='byond://?src=\ref[user];refresh=1'>Refresh</A>
	<BR>"}
	SHOW_BROWSER(user, dat, "window=mob[name];size=325x500")
	onclose(user, "mob[name]")

/mob/living/carbon/primitive/get_item_by_slot(slot)
	return slot == SLOT_ID_HEAD ? head : ..()

// Primitives don't have a face that would fit a mask or any hands, so they hold things in their mouth instead.
// It uses the right hand's slot, which means that everything else can still treat it as their active hand.
/mob/living/carbon/primitive/can_use_slot(slot)
	switch(slot)
		if(SLOT_ID_HEAD, SLOT_ID_BACK, SLOT_ID_R_HAND, SLOT_ID_IN_BACKPACK)
			return TRUE
	return FALSE

/mob/living/carbon/primitive/u_equip(obj/item/W)
	if(W == head)
		head = null
		update_inv_head(0)
	else
		..()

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

/obj/effect/equip_e/primitive/process()
	if (item)
		item.add_fingerprint(source)
	if (!( item ))
		switch(place)
			if("head")
				if (!( target.head ))
					qdel(src)
					return
			if("mouth")
				if (!( target.r_hand ))
					qdel(src)
					return
			if("back")
				if (!( target.back ))
					qdel(src)
					return
			if("handcuff")
				if (!( target.handcuffed ))
					qdel(src)
					return

	if (item)
		if(isrobot(source) && place != "handcuff")
			var/list/L = list( "syringe", "pill", "drink", "dnainjector", "fuel")
			if(!(L.Find(place)))
				qdel(src)
				return
		target.visible_message(SPAN_DANGER("[source] is trying to put \a [item] on [target]!"))
	else
		var/message = null
		switch(place)
			if("head")
				if(istype(target.head, /obj/item/clothing) && !target.head.can_remove)
					message = SPAN_DANGER("[source] fails to take off \a [target.head] from [target]'s head!")
				else
					message = SPAN_DANGER("[source] is trying to take off \a [target.head] from [target]'s head!")
			if("mouth")
				message = SPAN_DANGER("[source] is trying to take \a [target.r_hand] out of [target]'s mouth!")
			if("back")
				message = SPAN_DANGER("[source] is trying to take off \a [target.back] from [target]'s back!")
			if("handcuff")
				message = SPAN_DANGER("[source] is trying to unhandcuff [target]!")
			else
		target.visible_message(message)
	spawn(30)
		done()

/obj/effect/equip_e/primitive/done()
	if(!source || !target)						return
	if(source.loc != s_loc)						return
	if(target.loc != t_loc)						return
	if(LinkBlocked(s_loc,t_loc))				return
	if(item && source.get_active_hand() != item)	return
	if ((source.restrained() || source.stat))	return
	switch(place)
		if("head")
			if (target.head)
				if(istype(target.head, /obj/item/clothing) && !target.head.can_remove)
					return
				var/obj/item/W = target.head
				target.u_equip(W)
				if (target.client)
					target.client.screen -= W
				if (W)
					W.forceMove(target.loc)
					W.dropped(target)
					W.reset_plane_and_layer()
				W.add_fingerprint(source)
			else
				if(item?.mob_can_equip(target, SLOT_ID_HEAD, TRUE))
					source.drop_item()
					loc = target
					target.equip_to_slot(item, SLOT_ID_HEAD)
		if("mouth")
			if (target.r_hand)
				var/obj/item/W = target.r_hand
				target.u_equip(W)
				if (target.client)
					target.client.screen -= W
				if (W)
					W.forceMove(target.loc)
					W.reset_plane_and_layer()
					W.dropped(target)
				W.add_fingerprint(source)
			else
				if(item?.mob_can_equip(target, SLOT_ID_R_HAND, TRUE))
					source.drop_item()
					loc = target
					target.equip_to_slot(item, SLOT_ID_R_HAND)
				else if(isnotnull(item))
					to_chat(source, SPAN_WARNING("\The [item] won't fit in [target]'s mouth!"))
		if("back")
			if (target.back)
				var/obj/item/W = target.back
				target.u_equip(W)
				if (target.client)
					target.client.screen -= W
				if (W)
					W.forceMove(target.loc)
					W.dropped(target)
					W.reset_plane_and_layer()
				W.add_fingerprint(source)
			else
				if(isitem(item) && (item.slot_flags & SLOT_BACK))
					source.drop_item()
					loc = target
					item.layer_to_hud()
					target.back = item
					item.forceMove(target)
		if("handcuff")
			if (target.handcuffed)
				var/obj/item/W = target.handcuffed
				target.u_equip(W)
				if (target.client)
					target.client.screen -= W
				if (W)
					W.forceMove(target.loc)
					W.dropped(target)
					W.reset_plane_and_layer()
				W.add_fingerprint(source)
			else
				if(istype(item, /obj/item/handcuffs) && target.can_use_slot(SLOT_ID_HANDCUFFED))
					source.drop_item()
					target.handcuffed = item
					item.forceMove(target)
		else
	source.regenerate_icons()
	target.regenerate_icons()
	qdel(src)
	return



//This is an UNSAFE proc. Use mob_can_equip() before calling this one! Or rather use equip_to_slot_if_possible() or advanced_equip_to_slot_if_possible()
//set redraw_mob to 0 if you don't wish the hud to be updated - if you're doing it manually in your own proc.
/mob/living/carbon/primitive/equip_to_slot(obj/item/W, slot, redraw_mob = 1)
	if(!slot) return
	if(!istype(W)) return

	if(W == get_active_hand())
		u_equip(W)

	switch(slot)
		if(SLOT_ID_BACK)
			src.back = W
			W.equipped(src, slot)
			update_inv_back(redraw_mob)
		if(SLOT_ID_HEAD)
			src.head = W
			W.equipped(src, slot)
			update_inv_head(redraw_mob)
		if(SLOT_ID_R_HAND)
			src.r_hand = W
			W.equipped(src, slot)
			update_inv_r_hand(redraw_mob)
			swallow_held_item()
		if(SLOT_ID_IN_BACKPACK)
			W.forceMove(back)
			W.layer_to_hud()
		else
			to_chat(usr, SPAN_WARNING("You are trying to equip this item to an unsupported inventory slot. How the heck did you manage that? Stop it..."))
			return

	return