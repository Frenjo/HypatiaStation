/obj/machinery/light_frame
	name = "light fixture frame"
	desc = "A light fixture under construction."
	icon = 'icons/obj/lighting.dmi'
	icon_state = "tube-construct-stage1"
	anchored = TRUE
	layer = 5

	var/stage = LIGHT_STAGE_ONE
	var/fixture_type = /obj/machinery/light
	var/sheets_refunded = 2
	var/obj/machinery/light/newlight = null

/obj/machinery/light_frame/New(atom/newloc, obj/machinery/light/fixture = null)
	. = ..(newloc)
	if(isnotnull(fixture))
		fixture_type = fixture.type
		fixture.transfer_fingerprints_to(src)
		set_dir(fixture.dir)
		stage = LIGHT_STAGE_TWO
	update_icon()

/obj/machinery/light_frame/update_icon()
	switch(stage)
		if(LIGHT_STAGE_ONE)
			icon_state = "tube-construct-stage1"
		if(LIGHT_STAGE_TWO)
			icon_state = "tube-construct-stage2"
		if(LIGHT_STAGE_THREE)
			icon_state = "tube-empty"

/obj/machinery/light_frame/get_examine_text(mob/user)
	. = ..()
	if(!in_range(src, user))
		return

	switch(stage)
		if(LIGHT_STAGE_ONE)
			. += SPAN_INFO("It is empty.")
		if(LIGHT_STAGE_TWO)
			. += SPAN_INFO("It is wired.")
		if(LIGHT_STAGE_THREE)
			. += SPAN_INFO("The casing is closed.")

/obj/machinery/light_frame/attack_tool(obj/item/tool, mob/user)
	add_fingerprint(user)
	if(iswrench(tool))
		if(stage == LIGHT_STAGE_ONE)
			var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
			if(wrench.do_job(tool, user, src, 3 SECONDS, message = "You begin deconstructing [src].", volume = 75) && stage == LIGHT_STAGE_ONE)
				new /obj/item/stack/sheet/steel(GET_TURF(src), sheets_refunded)
				user.visible_message(
					"[user.name] deconstructs [src].",
					"You deconstruct [src].",
					"You hear a noise."
				)
				playsound(src, 'sound/items/Deconstruct.ogg', 75, 1)
				qdel(src)
		else if(stage == LIGHT_STAGE_TWO)
			to_chat(user, "You have to remove the wires first.")
		else if(stage == LIGHT_STAGE_THREE)
			to_chat(user, "You have to unscrew the case first.")
		return TRUE

	if(iswirecutter(tool) && stage == LIGHT_STAGE_TWO)
		var/decl/tool/wirecutters/wirecutters = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(wirecutters.do_job(
			tool, user, src,
			message = "You remove the wiring from [src].",
			others_message = "[user.name] removes the wiring from [src].",
			heard_message = "You hear a noise.",
			volume = 100
		))
			stage = LIGHT_STAGE_ONE
			update_icon()
			new /obj/item/stack/cable_coil(GET_TURF(src), 1, "red")
		return TRUE

	if(isscrewdriver(tool) && stage == LIGHT_STAGE_TWO)
		var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(screwdriver.do_job(
			tool, user, src,
			message = "You close [src]'s casing.",
			others_message = "[user.name] closes [src]'s casing.",
			heard_message = "You hear a noise.",
			volume = 75
		))
			update_icon()
			stage = LIGHT_STAGE_THREE

			var/obj/machinery/light/newlight = new fixture_type(loc, src)
			newlight.set_dir(dir)
			transfer_fingerprints_to(newlight)
			qdel(src)
		return TRUE

	return ..()

/obj/machinery/light_frame/attack_by(obj/item/I, mob/user)
	add_fingerprint(user)
	if(iscable(I) && stage == LIGHT_STAGE_ONE)
		var/obj/item/stack/cable_coil/coil = I
		coil.use(1)
		update_icon()
		stage = LIGHT_STAGE_TWO
		user.visible_message(
			"[user.name] adds wires to [src].",
			"You add wires to [src]."
		)
		return TRUE

	return ..()

/obj/machinery/light_frame/small
	name = "small light fixture frame"
	desc = "A small light fixture under construction."
	icon = 'icons/obj/lighting.dmi'
	icon_state = "bulb-construct-stage1"
	anchored = TRUE

	stage = LIGHT_STAGE_ONE
	fixture_type = /obj/machinery/light/small
	sheets_refunded = 1

/obj/machinery/light_frame/small/update_icon()
	switch(stage)
		if(LIGHT_STAGE_ONE)
			icon_state = "bulb-construct-stage1"
		if(LIGHT_STAGE_TWO)
			icon_state = "bulb-construct-stage2"
		if(LIGHT_STAGE_THREE)
			icon_state = "bulb-empty"