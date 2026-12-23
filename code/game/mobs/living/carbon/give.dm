/mob/living/carbon/verb/give()
	set category = PANEL_IC
	set name = "Give"
	set src in view(1)

	if(src.stat == DEAD || usr.stat == DEAD || (isnull(client) && !accepts_items()))
		return
	if(src == usr)
		to_chat(usr, SPAN_WARNING("I feel stupider, suddenly."))
		return
	var/obj/item/I
	if(isprimitive(usr) && isnull(usr.r_hand))
		to_chat(usr, SPAN_WARNING("You don't have anything in your mouth to give to [name]."))
		return
	if(!usr.hand && usr.r_hand == null)
		to_chat(usr, SPAN_WARNING("You don't have anything in your right hand to give to [name]."))
		return
	if(usr.hand && usr.l_hand == null)
		to_chat(usr, SPAN_WARNING("You don't have anything in your left hand to give to [name]."))
		return
	if(usr.hand)
		I = usr.l_hand
	else if(!usr.hand)
		I = usr.r_hand
	if(!I)
		return
	if(isnull(client)) // There's nobody to ask.
		if(isnotnull(get_active_hand()))
			to_chat(usr, SPAN_WARNING("[src.name]'s hands are full."))
		else if(!istype(I, /obj/item/grab) && !istype(I, /obj/item/holder))
			take_from(usr, I)
		return
	if(src.r_hand == null || src.l_hand == null)
		switch(alert(src, "[usr] wants to give you \a [I]?", , "Yes", "No"))
			if("Yes")
				if(!I)
					return
				if(!Adjacent(usr))
					to_chat(usr, SPAN_WARNING("You need to stay in reaching distance while giving an object."))
					to_chat(src, SPAN_WARNING("[usr.name] moved too far away."))
					return
				if((usr.hand && usr.l_hand != I) || (!usr.hand && usr.r_hand != I))
					to_chat(usr, SPAN_WARNING("You need to keep the item in your active hand."))
					to_chat(src, SPAN_WARNING("[usr.name] seems to have given up on giving \the [I] to you."))
					return
				if(isprimitive(src)) // It goes in their mouth.
					if(isnotnull(r_hand))
						to_chat(usr, SPAN_WARNING("[src]'s mouth is full."))
						to_chat(src, SPAN_WARNING("Your mouth is full."))
					else
						take_from(usr, I)
					return
				if(src.r_hand != null && src.l_hand != null)
					to_chat(usr, SPAN_WARNING("Their hands are full."))
					to_chat(src, SPAN_WARNING("Your hands are full."))
					return
				else
					usr.drop_item()
					if(src.r_hand == null)
						src.r_hand = I
					else
						src.l_hand = I
				I.forceMove(src)
				I.layer_to_hud()
				I.add_fingerprint(src)
				src.update_inv_l_hand()
				src.update_inv_r_hand()
				usr.update_inv_l_hand()
				usr.update_inv_r_hand()
				src.visible_message("\blue [usr.name] handed \the [I.name] to [src.name].")
			if("No")
				src.visible_message("\red [usr.name] tried to hand [I.name] to [src.name] but [src.name] didn't want it.")
	else
		to_chat(usr, SPAN_WARNING("[src.name]'s hands are full."))

// Returns TRUE if we'd take something that's handed to us while nobody's controlling us.
/mob/living/carbon/proc/accepts_items()
	return FALSE

/mob/living/carbon/human/accepts_items()
	return species.is_playful && !incapacitated()

// Takes an item out of somebody else's hands. If it doesn't fit into ours then it ends up on the floor.
/mob/living/carbon/proc/take_from(mob/giver, obj/item/I)
	giver.drop_from_inventory(I)
	if(GC_DESTROYED(I)) // Some things delete themselves when they're dropped.
		return
	if(put_in_hands(I))
		I.add_fingerprint(src)
		giver.visible_message(SPAN_INFO("[giver] handed \the [I] to [src]."))