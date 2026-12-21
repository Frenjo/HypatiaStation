/obj/structure/coatrack
	name = "coat rack"
	desc = "Rack that holds coats."
	icon = 'icons/obj/coatrack.dmi'
	icon_state = "coatrack0"
	var/obj/item/clothing/suit/coat
	var/list/allowed = list(/obj/item/clothing/suit/storage/labcoat, /obj/item/clothing/suit/storage/det_suit)

/obj/structure/coatrack/attack_hand(mob/user)
	if(isnull(coat))
		return
	user.visible_message("[user] takes [coat] off \the [src].", "You take [coat] off \the [src].")
	if(!user.put_in_active_hand(coat))
		coat.forceMove(GET_TURF(user))
	coat = null
	update_icon()

/obj/structure/coatrack/attack_by(obj/item/I, mob/user)
	if(..())
		return TRUE

	if(can_hang(I))
		user.visible_message("[user] hangs [I] on \the [src].", "You hang [I] on \the [src].")
		coat = I
		user.drop_item(src)
		coat.forceMove(src)
		update_icon()
		return TRUE

	to_chat(user, SPAN_NOTICE("You cannot hang [I] on [src]."))
	return I.would_hit(user)

// Returns TRUE if there's room for the provided thing, and it's something which can be hung on this.
/obj/structure/coatrack/proc/can_hang(atom/movable/thing)
	if(isnotnull(coat))
		return FALSE
	for(var/coat_type in allowed)
		if(istype(thing, coat_type))
			return TRUE
	return FALSE

/obj/structure/coatrack/CanPass(atom/movable/mover, turf/target, height=0, air_group=0)
	if(!can_hang(mover))
		return TRUE

	visible_message("[mover] lands on \the [src].")
	coat = mover
	coat.forceMove(src)
	update_icon()
	return FALSE

/obj/structure/coatrack/update_icon()
	cut_overlays()
	if(istype(coat, /obj/item/clothing/suit/storage/labcoat))
		add_overlay("coat_lab")
	if(istype(coat, /obj/item/clothing/suit/storage/labcoat/cmo))
		add_overlay("coat_cmo")
	if(istype(coat, /obj/item/clothing/suit/storage/det_suit))
		add_overlay("coat_det")