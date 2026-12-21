//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:32

/obj/item/implantcase
	name = "glass case"
	desc = "A case containing an implant."
	icon_state = "implantcase-0"
	item_state = "implantcase"
	throw_speed = 1
	throw_range = 5
	w_class = WEIGHT_CLASS_TINY

	var/imp_type = null
	var/obj/item/implant/imp = null

/obj/item/implantcase/New()
	. = ..()
	if(isnotnull(imp_type))
		imp = new imp_type()
		update()

/obj/item/implantcase/initialise()
	. = ..()
	add_component(/datum/component/renameable, "%NAME% - '%LABEL%'", MAX_MESSAGE_LEN)

/obj/item/implantcase/proc/update()
	if(src.imp)
		src.icon_state = "implantcase-[src.imp.item_color]"
	else
		src.icon_state = "implantcase-0"
	return

/obj/item/implantcase/attackby(obj/item/I, mob/user)
	..()
	if(istype(I, /obj/item/reagent_holder/syringe))
		if(!src.imp)
			return
		if(!src.imp.allow_reagents)
			return
		if(src.imp.reagents.total_volume >= src.imp.reagents.maximum_volume)
			to_chat(user, SPAN_WARNING("[src] is full."))
		else
			spawn(5)
				I.reagents.trans_to(src.imp, 5)
				to_chat(user, SPAN_INFO("You inject 5 units of the solution. The syringe now contains [I.reagents.total_volume] units."))
	else if(istype(I, /obj/item/implanter))
		var/obj/item/implanter/implanter = I
		if(implanter.imp)
			if(src.imp || implanter.imp.implanted)
				return
			implanter.imp.forceMove(src)
			src.imp = implanter.imp
			implanter.imp = null
			src.update()
			implanter.update()
		else
			if(src.imp)
				if(implanter.imp)
					return
				imp.forceMove(implanter)
				implanter.imp = src.imp
				src.imp = null
				update()
			implanter.update()
	return