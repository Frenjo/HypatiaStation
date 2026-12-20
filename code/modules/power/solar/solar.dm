/obj/machinery/power/solar
	name = "solar panel"
	desc = "A solar electrical generator."
	icon = 'icons/obj/power.dmi'
	icon_state = "sp_base"
	anchored = TRUE
	density = TRUE
	dir = NORTH

	var/id = 0
	var/health = 10
	var/generated_power = 0 // How much power it generates, which the control computer adds to the powernet.
	var/obj/machinery/power/solar_control/control = null

	var/static/alist/health_multiplier_by_glass_type = alist(
		/obj/item/stack/sheet/glass = 1,
		/obj/item/stack/sheet/glass/reinforced = 2
	)

/obj/machinery/power/solar/New(turf/loc, obj/item/solar_assembly/assembly)
	. = ..(loc)
	make_panel(assembly)
	connect_to_network()

/obj/machinery/power/solar/Destroy()
	unset_control() // Removes ourselves from the attached control computer.
	control = null
	return ..()

/obj/machinery/power/solar/attack_tool(obj/item/tool, mob/user)
	if(iscrowbar(tool))
		playsound(src, 'sound/machines/click.ogg', 50, 1)
		user.visible_message(
			SPAN_NOTICE("[user] begins to take the glass off of \the [src]..."),
			SPAN_NOTICE("You begin to take the glass off of \the [src]...")
		)
		if(do_after(user, 5 SECONDS))
			var/obj/item/solar_assembly/assembly = locate() in src
			if(isnotnull(assembly))
				assembly.forceMove(loc)
				assembly.give_glass()
			playsound(src, 'sound/items/Deconstruct.ogg', 50, 1)
			user.visible_message(
				SPAN_NOTICE("[user] takes the glass off \the [src]."),
				SPAN_NOTICE("You take the glass off \the [src].")
			)
			qdel(src)
		return TRUE

	return ..()

/obj/machinery/power/solar/attack_weapon(obj/item/W, mob/user)
	. = ..()
	if(.)
		add_fingerprint(user)
		health -= W.force
		healthcheck()

/obj/machinery/power/solar/blob_act()
	health--
	healthcheck()

/obj/machinery/power/solar/update_icon()
	. = ..()
	cut_overlays()
	if(stat & BROKEN)
		add_overlay(mutable_appearance(icon, "solar_panel-b", layer = FLY_LAYER))
	else
		add_overlay(mutable_appearance(icon, "solar_panel", layer = FLY_LAYER))

/obj/machinery/power/solar/ex_act(severity)
	switch(severity)
		if(EX_ACT_DEVASTATING)
			qdel(src)
			if(prob(15))
				new /obj/item/shard(src.loc)
			return
		if(EX_ACT_HEAVY)
			if(prob(25))
				new /obj/item/shard(src.loc)
				qdel(src)
				return
			if(prob(50))
				broken()
		if(EX_ACT_LIGHT)
			if(prob(25))
				broken()
	return

/obj/machinery/power/solar/blob_act()
	if(prob(75))
		broken()
		src.density = FALSE

//set the control of the panel to null and removes it from the control list of the previous control computer if needed
/obj/machinery/power/solar/proc/unset_control()
	control?.connected_panels.Remove(src)
	control = null

/obj/machinery/power/solar/proc/make_panel(obj/item/solar_assembly/assembly)
	if(isnull(assembly))
		assembly = new /obj/item/solar_assembly(src)
		assembly.glass_type = /obj/item/stack/sheet/glass
		assembly.anchored = TRUE
	assembly.forceMove(src)
	health *= health_multiplier_by_glass_type[assembly.glass_type] // Updates the health based on the glass type's multiplier.
	update_icon()

/obj/machinery/power/solar/proc/healthcheck()
	if(src.health <= 0)
		if(!(stat & BROKEN))
			broken()
		else
			new /obj/item/shard(src.loc)
			new /obj/item/shard(src.loc)
			qdel(src)
			return
	return

// Turns to face the provided angle, then updates how much power is being generated.
// This is called by the control computer whenever it or the sun moves.
/obj/machinery/power/solar/proc/face_angle(angle)
	set_dir(angle2dir(angle))
	generated_power = get_generated_power(angle)

// Returns how much power is generated from the current position of the sun while facing the provided angle.
/obj/machinery/power/solar/proc/get_generated_power(angle)
	// Finds the smaller angle between the panel and the sun.
	var/sun_offset = abs(angle - global.PCsun.angle)
	sun_offset = min(sun_offset, 360 - sun_offset)
	if(sun_offset > 90 || is_shaded()) // It's facing away from the sun, or something's in the way.
		return 0
	return SOLARGENRATE * cos(sun_offset) ** 2

/obj/machinery/power/solar/proc/broken()
	stat |= BROKEN
	unset_control()
	update_icon()
	return

// Returns TRUE if there's a solid turf between the panel and the sun.
/obj/machinery/power/solar/proc/is_shaded()
	var/ax = x // Starts at the panel.
	var/ay = y
	var/dx = global.PCsun.dx
	var/dy = global.PCsun.dy
	for(var/i in 1 to 20) // 20 steps is enough.
		ax += dx
		ay += dy
		var/turf/T = locate(round(ax, 0.5), round(ay, 0.5), z)
		if(isnull(T) || T.x == 1 || T.x == world.maxx || T.y == 1 || T.y == world.maxy) // It reached the edge of the map.
			return FALSE
		if(T.density)
			return TRUE
	return FALSE

// Fake variant.
/obj/machinery/power/solar/fake/get_generated_power()
	return 0