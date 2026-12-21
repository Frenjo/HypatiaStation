/obj/structure/door_assembly
	icon = 'icons/obj/doors/door_assembly.dmi'

	name = "airlock assembly"
	icon_state = "door_as_0"
	anchored = FALSE
	density = TRUE
	var/state = 0
	var/base_icon_state = ""
	var/base_name = "Airlock"
	var/obj/item/airlock_electronics/electronics = null
	var/airlock_type = /obj/machinery/door/airlock //the type path of the airlock once completed
	var/glass_type = /obj/machinery/door/airlock/glass
	var/glass = 0 // 0 = glass can be installed. -1 = glass can't be installed. 1 = glass is already installed. Text = mineral plating is installed instead.
	var/created_name = null

/obj/structure/door_assembly/initialise()
	. = ..()
	add_component(/datum/component/renameable/unfinished, nameof(created_name))
	update_state()

/obj/structure/door_assembly/door_assembly_com
	base_icon_state = "com"
	base_name = "Command Airlock"
	airlock_type = /obj/machinery/door/airlock/command
	glass_type = /obj/machinery/door/airlock/glass/command

/obj/structure/door_assembly/door_assembly_sec
	base_icon_state = "sec"
	base_name = "Security Airlock"
	airlock_type = /obj/machinery/door/airlock/security
	glass_type = /obj/machinery/door/airlock/glass/security

/obj/structure/door_assembly/door_assembly_eng
	base_icon_state = "eng"
	base_name = "Engineering Airlock"
	airlock_type = /obj/machinery/door/airlock/engineering
	glass_type = /obj/machinery/door/airlock/glass/engineering

/obj/structure/door_assembly/door_assembly_min
	base_icon_state = "min"
	base_name = "Mining Airlock"
	airlock_type = /obj/machinery/door/airlock/mining
	glass_type = /obj/machinery/door/airlock/glass/mining

/obj/structure/door_assembly/door_assembly_atmo
	base_icon_state = "atmo"
	base_name = "Atmospherics Airlock"
	airlock_type = /obj/machinery/door/airlock/atmos
	glass_type = /obj/machinery/door/airlock/glass/atmos

/obj/structure/door_assembly/door_assembly_research
	base_icon_state = "res"
	base_name = "Research Airlock"
	airlock_type = /obj/machinery/door/airlock/research
	glass_type = /obj/machinery/door/airlock/glass/research

/obj/structure/door_assembly/door_assembly_science
	base_icon_state = "sci"
	base_name = "Science Airlock"
	airlock_type = /obj/machinery/door/airlock/science
	glass_type = /obj/machinery/door/airlock/glass/science

/obj/structure/door_assembly/door_assembly_med
	base_icon_state = "med"
	base_name = "Medical Airlock"
	airlock_type = /obj/machinery/door/airlock/medical
	glass_type = /obj/machinery/door/airlock/glass/medical

/obj/structure/door_assembly/door_assembly_mai
	base_icon_state = "mai"
	base_name = "Maintenance Airlock"
	airlock_type = /obj/machinery/door/airlock/maintenance
	glass = -1

/obj/structure/door_assembly/door_assembly_ext
	base_icon_state = "ext"
	base_name = "External Airlock"
	airlock_type = /obj/machinery/door/airlock/external
	glass = -1

/obj/structure/door_assembly/door_assembly_fre
	base_icon_state = "fre"
	base_name = "Freezer Airlock"
	airlock_type = /obj/machinery/door/airlock/freezer
	glass = -1

/obj/structure/door_assembly/door_assembly_hatch
	base_icon_state = "hatch"
	base_name = "Airtight Hatch"
	airlock_type = /obj/machinery/door/airlock/hatch
	glass = -1

/obj/structure/door_assembly/door_assembly_mhatch
	base_icon_state = "mhatch"
	base_name = "Airtight Maintenance Hatch"
	airlock_type = /obj/machinery/door/airlock/hatch/maintenance
	glass = -1

/obj/structure/door_assembly/door_assembly_highsecurity // Borrowing this until WJohnston makes sprites for the assembly
	base_icon_state = "highsec"
	base_name = "High-Tech Security Airlock"
	airlock_type = /obj/machinery/door/airlock/highsecurity
	glass = -1

/obj/structure/door_assembly/multi_tile
	icon = 'icons/obj/doors/door_assembly2x1.dmi'
	dir = EAST
	var/width = 1

/*Temporary until we get sprites.
	glass_type = "/multi_tile/glass"
	airlock_type = "/multi_tile/maint"
	glass = 1*/
	base_icon_state = "g" //Remember to delete this line when reverting "glass" var to 1.
	airlock_type = /obj/machinery/door/airlock/multi_tile/glass
	glass = -1 //To prevent bugs in deconstruction process.

/obj/structure/door_assembly/multi_tile/initialise()
	. = ..()
	if(dir in list(EAST, WEST))
		bound_width = width * world.icon_size
		bound_height = world.icon_size
	else
		bound_width = world.icon_size
		bound_height = width * world.icon_size

/obj/structure/door_assembly/multi_tile/Move()
	. = ..()
	if(dir in list(EAST, WEST))
		bound_width = width * world.icon_size
		bound_height = world.icon_size
	else
		bound_width = world.icon_size
		bound_height = width * world.icon_size

/obj/structure/door_assembly/attack_tool(obj/item/tool, mob/user)
	if(iswelder(tool) && (istext(glass) || glass == 1 || !anchored))
		cut_with(tool, user)
		return TRUE

	switch(state)
		if(0)
			if(iswrench(tool))
				var/was_anchored = anchored
				var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(wrench.do_job(
					tool, user, src, 4 SECONDS,
					message = "You start to [anchored ? "unsecure the airlock assembly from" : "secure the airlock assembly to"] the floor.",
					others_message = "[user] [anchored ? "unsecures the airlock assembly from" : "secures the airlock assembly to"] the floor.",
					volume = 100
				) && state == 0 && anchored == was_anchored)
					anchored = !anchored
					to_chat(user, SPAN_INFO("You [anchored ? "" : "un"]secured the airlock assembly!"))
					update_state()
				return TRUE

			if(iscable(tool) && anchored)
				var/decl/tool/cable_coil/cable = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(cable.do_job(
					tool, user, src, 4 SECONDS,
					message = "You start to wire the airlock assembly.",
					others_message = "[user] wires the airlock assembly.",
					amount = 1
				) && state == 0 && anchored && cable.use_up(tool, 1))
					to_chat(user, SPAN_INFO("You wire the Airlock!"))
					state = 1
					update_state()
				return TRUE

		if(1)
			if(iswirecutter(tool))
				var/decl/tool/wirecutters/wirecutters = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(wirecutters.do_job(
					tool, user, src, 4 SECONDS,
					message = "You start to cut the wires from airlock assembly.",
					others_message = "[user] cuts the wires from the airlock assembly.",
					volume = 100
				) && state == 1)
					to_chat(user, SPAN_INFO("You cut the airlock wires!"))
					new /obj/item/stack/cable_coil(loc, 1)
					state = 0
					update_state()
				return TRUE

		if(2)
			if(iscrowbar(tool))
				var/decl/tool/crowbar/crowbar = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(crowbar.do_job(
					tool, user, src, 4 SECONDS,
					message = "You start to remove the electronics from the airlock assembly.",
					others_message = "[user] removes the electronics from the airlock assembly.",
					volume = 100
				) && state == 2)
					to_chat(user, SPAN_INFO("You removed the airlock electronics!"))
					state = 1
					if(isnull(electronics))
						new /obj/item/airlock_electronics(loc)
					else
						electronics.forceMove(loc)
						electronics = null
					update_state()
				return TRUE

			if(isscrewdriver(tool))
				var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(screwdriver.do_job(tool, user, src, 4 SECONDS, SPAN_INFO("Now finishing the airlock."), volume = 100) && state == 2)
					to_chat(user, SPAN_INFO("You finish the airlock!"))
					finish()
				return TRUE

	return ..()

/obj/structure/door_assembly/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/airlock_electronics) && state == 1 && I.icon_state != "door_electronics_smoked")
		playsound(src, 'sound/items/Screwdriver.ogg', 100, 1)
		user.visible_message(
			"[user] installs the electronics into the airlock assembly.",
			"You start to install electronics into the airlock assembly."
		)
		if(do_after(user, 4 SECONDS, src, bar_over_user = TRUE) && !GC_DESTROYED(src) && !GC_DESTROYED(I) && state == 1)
			user.drop_item()
			I.forceMove(src)
			to_chat(user, SPAN_INFO("You installed the airlock electronics!"))
			electronics = I
			state = 2
			update_state()
		return TRUE

	if(istype(I, /obj/item/stack/sheet) && !glass)
		var/obj/item/stack/sheet/sheets = I
		var/is_glass = istype(sheets, /obj/item/stack/sheet/glass/reinforced)
		if(!is_glass && !sheets.material?.can_make_airlock)
			return ..()

		var/needed = is_glass ? 1 : 2
		if(sheets.amount < needed)
			to_chat(user, SPAN_WARNING("You need [needed] sheets of [sheets.name] to do this."))
			return TRUE
		playsound(src, 'sound/items/Crowbar.ogg', 100, 1)
		user.visible_message(
			"[user] adds [sheets.name] to the airlock assembly.",
			"You start to install [sheets.name] into the airlock assembly."
		)
		var/plating = is_glass ? 1 : lowertext(sheets.material.name)
		if(do_after(user, 4 SECONDS, src, bar_over_user = TRUE) && !GC_DESTROYED(src) && !glass && sheets.use(needed))
			to_chat(user, SPAN_INFO("You installed [is_glass ? "reinforced glass windows" : "the [plating] plating"] into the airlock assembly!"))
			glass = plating
			update_state()
		return TRUE

	return ..()

// Cuts off the plating or the glass if there is any, otherwise cuts the whole thing apart.
/obj/structure/door_assembly/proc/cut_with(obj/item/tool, mob/user)
	var/message
	var/others_message
	if(istext(glass))
		message = "You start to weld the [glass] plating off the airlock assembly."
		others_message = "[user] welds the [glass] plating off the airlock assembly."
	else if(glass == 1)
		message = "You start to weld the glass panel out of the airlock assembly."
		others_message = "[user] welds the glass panel out of the airlock assembly."
	else
		message = "You start to disassemble the airlock assembly."
		others_message = "[user] disassembles the airlock assembly."

	var/old_glass = glass
	var/decl/tool/welder/welder = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	if(!welder.do_job(tool, user, src, 4 SECONDS, message, others_message) || glass != old_glass)
		return

	if(istext(glass))
		to_chat(user, SPAN_INFO("You welded the [glass] plating off!"))
		var/sheet_path = text2path("/obj/item/stack/sheet/[glass]")
		new sheet_path(loc, 2)
		glass = 0
		update_state()
	else if(glass == 1)
		to_chat(user, SPAN_INFO("You welded the glass panel out!"))
		new /obj/item/stack/sheet/glass/reinforced(loc)
		glass = 0
		update_state()
	else if(!anchored)
		to_chat(user, SPAN_INFO("You disassembled the airlock assembly!"))
		new /obj/item/stack/sheet/steel(loc, 4)
		qdel(src)

// Replaces this with the finished airlock.
/obj/structure/door_assembly/proc/finish()
	var/path
	if(istext(glass))
		path = text2path("/obj/machinery/door/airlock/[glass]")
	else if(glass == 1)
		path = glass_type
	else
		path = airlock_type
	var/obj/machinery/door/airlock/door = new path(loc)
	door.assembly_type = type
	door.electronics = electronics
	if(electronics.one_access)
		door.req_access = null
		door.req_one_access = electronics.conf_access
	else
		door.req_access = electronics.conf_access
	if(created_name)
		door.name = created_name
	else
		door.name = "[istext(glass) ? "[glass] airlock" : base_name]"
	electronics.forceMove(door)
	qdel(src)

/obj/structure/door_assembly/proc/update_state()
	icon_state = "door_as_[glass == 1 ? "g" : ""][istext(glass) ? glass : base_icon_state][state]"
	name = ""
	switch (state)
		if(0)
			if (anchored)
				name = "Secured "
		if(1)
			name = "Wired "
		if(2)
			name = "Near Finished "
	name += "[glass == 1 ? "Window " : ""][istext(glass) ? "[glass] Airlock" : base_name] Assembly"