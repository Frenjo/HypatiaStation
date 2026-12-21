/obj/structure/sign
	icon = 'icons/obj/effects/decals.dmi'
	anchored = TRUE
	opacity = FALSE
	density = FALSE
	layer = 3.5

	var/can_unfasten = TRUE // Whether this can be taken down with a screwdriver.

// These are made out of two halves, so they can't be taken down.
/obj/structure/sign/double
	can_unfasten = FALSE

/obj/structure/sign/ex_act(severity)
	switch(severity)
		if(EX_ACT_DEVASTATING)
			qdel(src)
			return
		if(EX_ACT_HEAVY)
			qdel(src)
			return
		if(EX_ACT_LIGHT)
			qdel(src)
			return
		else
	return

/obj/structure/sign/blob_act()
	qdel(src)
	return

/obj/structure/sign/attack_tool(obj/item/tool, mob/user)	//deconstruction
	if(isscrewdriver(tool) && can_unfasten)
		var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(screwdriver.do_job(tool, user, src, message = "You unfasten the sign with \the [tool]."))
			var/obj/item/sign/S = new(src.loc)
			S.name = name
			S.desc = desc
			S.icon_state = icon_state
			//var/icon/I = icon('icons/obj/effects/decals.dmi', icon_state)
			//S.icon = I.Scale(24, 24)
			S.sign_state = icon_state
			qdel(src)
		return TRUE

	return ..()


/obj/item/sign
	name = "sign"
	desc = ""
	icon = 'icons/obj/effects/decals.dmi'
	var/sign_state = ""

/obj/item/sign/attackby(obj/item/tool, mob/user)	//construction
	if(isscrewdriver(tool) && isturf(user.loc))
		var/direction = input(user, "In which direction?", "Select direction.") in list("North", "East", "South", "West", "Cancel")
		if(direction == "Cancel")
			return
		var/obj/structure/sign/S = new(user.loc)
		switch(direction)
			if("North")
				S.pixel_y = 32
			if("East")
				S.pixel_x = 32
			if("South")
				S.pixel_y = -32
			if("West")
				S.pixel_x = -32
			else
				return
		S.name = name
		S.desc = desc
		S.icon_state = sign_state
		to_chat(user, "You fasten \the [S] with your [tool].")
		qdel(src)
	else
		..()