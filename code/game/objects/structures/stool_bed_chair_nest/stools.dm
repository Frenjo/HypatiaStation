/obj/structure/stool
	name = "stool"
	desc = "Apply butt."
	icon = 'icons/obj/structures/chairs.dmi'
	icon_state = "stool"
	anchored = TRUE
	pressure_resistance = 15

	var/dismantle_path = /obj/item/stack/sheet/steel // What this leaves when it's taken apart with a wrench. If null, it can't be.

/obj/structure/stool/ex_act(severity)
	switch(severity)
		if(EX_ACT_DEVASTATING)
			qdel(src)
			return
		if(EX_ACT_HEAVY)
			if(prob(50))
				qdel(src)
				return
		if(EX_ACT_LIGHT)
			if(prob(5))
				qdel(src)
				return
	return

/obj/structure/stool/blob_act()
	if(prob(75))
		new /obj/item/stack/sheet/steel(loc)
		qdel(src)

/obj/structure/stool/attack_tool(obj/item/tool, mob/user)
	if(iswrench(tool) && isnotnull(dismantle_path))
		var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(wrench.do_job(tool, user, src))
			new dismantle_path(loc)
			qdel(src)
		return TRUE

	return ..()

/obj/structure/stool/MouseDrop(atom/over_object)
	if(ishuman(over_object))
		var/mob/living/carbon/human/H = over_object
		if(H == usr && !H.restrained() && !H.stat && in_range(src, over_object))
			var/obj/item/stool/S = new/obj/item/stool()
			S.origin = src
			forceMove(S)
			H.put_in_hands(S)
			H.visible_message(
				SPAN_WARNING("[H] grabs [src] from the floor!"),
				SPAN_WARNING("You grab [src] from the floor!")
			)

/obj/item/stool
	name = "stool"
	desc = "Uh-hoh, bar is heating up."
	icon = 'icons/obj/structures/chairs.dmi'
	icon_state = "stool"
	force = 10
	throwforce = 10
	w_class = WEIGHT_CLASS_HUGE
	var/obj/structure/stool/origin = null

/obj/item/stool/attack_self(mob/user)
	..()
	origin.forceMove(GET_TURF(src))
	user.u_equip(src)
	user.visible_message(
		SPAN_INFO("[user] puts [src] down."),
		SPAN_INFO("You put [src] down.")
	)
	qdel(src)

/obj/item/stool/attack(mob/M, mob/user)
	if(prob(5) && isliving(M))
		user.visible_message(SPAN_WARNING("[user] breaks [src] over [M]'s back!"))
		user.u_equip(src)
		new /obj/item/stack/sheet/steel(GET_TURF(src))
		qdel(src)
		var/mob/living/T = M
		T.Weaken(10)
		T.apply_damage(20)
		return
	..()