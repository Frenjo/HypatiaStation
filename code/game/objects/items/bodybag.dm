//Also contains /obj/structure/closet/body_bag because I doubt anyone would think to look for bodybags in /object/structures

/obj/item/bodybag
	name = "body bag"
	desc = "A folded bag designed for the storage and transportation of cadavers."
	icon = 'icons/obj/bodybag.dmi'
	icon_state = "bodybag_folded"
	w_class = WEIGHT_CLASS_SMALL

/obj/item/bodybag/attack_self(mob/user)
	var/obj/structure/closet/body_bag/R = new /obj/structure/closet/body_bag(user.loc)
	R.add_fingerprint(user)
	qdel(src)


/obj/item/box/bodybags
	name = "body bags"
	desc = "This box contains body bags."
	icon_state = "bodybags"

	starts_with = list(
		/obj/item/bodybag = 7
	)


/obj/structure/closet/body_bag
	name = "body bag"
	desc = "A plastic bag designed for the storage and transportation of cadavers."
	icon = 'icons/obj/bodybag.dmi'
	icon_state = "bodybag_closed"
	icon_closed = "bodybag_closed"
	icon_opened = "bodybag_open"
	var/item_path = /obj/item/bodybag
	density = FALSE

/obj/structure/closet/body_bag/initialise()
	. = ..()
	add_component(/datum/component/renameable, "%NAME% - %LABEL%", MAX_MESSAGE_LEN)

/obj/structure/closet/body_bag/on_labelled(label)
	cut_overlays()
	if(isnotnull(label))
		add_overlay("bodybag_label")

/obj/structure/closet/body_bag/attack_tool(obj/item/tool, mob/user)
	if(iswirecutter(tool) && name != initial(name))
		var/decl/tool/wirecutters/wirecutters = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(wirecutters.do_job(tool, user, src, message = SPAN_NOTICE("You cut the tag off \the [src].")))
			GET_COMPONENT(tag, /datum/component/renameable)
			tag.remove_label()
			name = initial(name) // This also removes anything added by a hand labeler.
		return TRUE

	return ..()

/obj/structure/closet/body_bag/can_weld()
	return FALSE // Since when can fucking bodybags be welded shut? -Agouri

/obj/structure/closet/body_bag/attack_grab(obj/item/grab/grab, mob/user, mob/grabbed)
	return FALSE

/obj/structure/closet/body_bag/put_in(obj/item/I, mob/user)
	return FALSE

/obj/structure/closet/body_bag/use_on_closed(obj/item/I, mob/user)
	return FALSE

/obj/structure/closet/body_bag/close()
	if(..())
		density = FALSE
		return TRUE
	return FALSE

/obj/structure/closet/body_bag/MouseDrop(over_object, src_location, over_location)
	..()
	if((over_object == usr && (in_range(src, usr) || usr.contents.Find(src))))
		if(!usr.is_person())
			return
		if(opened)
			return FALSE
		if(length(contents))
			return FALSE
		visible_message("[usr] folds up the [src.name]")
		new item_path(GET_TURF(src))
		QDEL_IN(src, 0)

/obj/structure/closet/bodybag/update_icon()
	if(!opened)
		icon_state = icon_closed
	else
		icon_state = icon_opened


/obj/item/bodybag/cryo
	name = "stasis bag"
	desc = "A folded, non-reusable bag designed to prevent additional damage to an occupant at the cost of genetic damage."
	icon = 'icons/obj/cryobag.dmi'
	icon_state = "bodybag_folded"
	matter_amounts = /datum/design/medical/stasis_bag::materials
	origin_tech = /datum/design/medical/stasis_bag::req_tech

/obj/item/bodybag/cryo/attack_self(mob/user)
	var/obj/structure/closet/body_bag/cryo/R = new /obj/structure/closet/body_bag/cryo(user.loc)
	R.add_fingerprint(user)
	qdel(src)


/obj/structure/closet/body_bag/cryo
	name = "stasis bag"
	desc = "A non-reusable plastic bag designed to prevent additional damage to an occupant at the cost of genetic damage."
	icon = 'icons/obj/cryobag.dmi'
	item_path = /obj/item/bodybag/cryo
	var/used = 0

/obj/structure/closet/body_bag/cryo/open()
	. = ..()
	if(used)
		var/obj/item/O = new/obj/item(src.loc)
		O.name = "used stasis bag"
		O.icon = src.icon
		O.icon_state = "bodybag_used"
		O.desc = "Pretty useless now.."
		qdel(src)

/obj/structure/closet/body_bag/cryo/MouseDrop(over_object, src_location, over_location)
	if((over_object == usr && (in_range(src, usr) || usr.contents.Find(src))))
		if(!usr.is_person())
			return
		to_chat(usr, SPAN_WARNING("You can't fold that up anymore..."))
	..()