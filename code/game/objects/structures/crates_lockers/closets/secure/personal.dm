/obj/structure/closet/secure/personal
	desc = "It's a secure locker for personnel. The first card swiped gains control."
	name = "personal closet"
	req_access = list(ACCESS_ALL_PERSONAL_LOCKERS)

	var/registered_name = null

/obj/structure/closet/secure/personal/can_weld()
	return FALSE

/obj/structure/closet/secure/personal/use_on_closed(obj/item/I, mob/user)
	if(istype(I, /obj/item/card/id))
		swipe_id(I, user)
		return TRUE
	if(istype(I, /obj/item/package_wrap) || (istype(I, /obj/item/melee/energy/blade) && !broken))
		return ..()

	FEEDBACK_ACCESS_DENIED(user)
	return I.would_hit(user)

/obj/structure/closet/secure/personal/proc/swipe_id(obj/item/card/id/card, mob/user)
	if(broken)
		to_chat(user, SPAN_WARNING("It appears to be broken."))
		return
	if(!card.registered_name)
		return
	// They can open all lockers, or nobody owns this, or they own this locker.
	if(!allowed(user) && registered_name && registered_name != card.registered_name)
		FEEDBACK_ACCESS_DENIED(user)
		return

	locked = !locked
	update_icon()
	if(!registered_name)
		registered_name = card.registered_name
		desc = "Owned by [card.registered_name]."

/obj/structure/closet/secure/personal/standard
	starts_with = list(
		/obj/item/radio/headset
	)

/obj/structure/closet/secure/personal/standard/New()
	if(prob(50))
		starts_with.Add(/obj/item/backpack)
	else
		starts_with.Add(/obj/item/satchel/norm)
	. = ..()

/obj/structure/closet/secure/personal/patient
	name = "patient's closet"

	starts_with = list(
		/obj/item/clothing/under/color/white,
		/obj/item/clothing/shoes/white
	)

/obj/structure/closet/secure/personal/cabinet
	icon_state = "cabinetdetective_locked"
	icon_closed = "cabinetdetective"
	icon_locked = "cabinetdetective_locked"
	icon_opened = "cabinetdetective_open"
	icon_broken = "cabinetdetective_broken"
	icon_off = "cabinetdetective_broken"

	starts_with = list(
		/obj/item/satchel/withwallet,
		/obj/item/radio/headset
	)

/obj/structure/closet/secure/personal/cabinet/update_icon()
	if(broken)
		icon_state = icon_broken
	else
		if(!opened)
			if(locked)
				icon_state = icon_locked
			else
				icon_state = icon_closed
		else
			icon_state = icon_opened