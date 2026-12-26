/obj/machinery/gateway
	name = "gateway"
	desc = "A mysterious gateway built by unknown hands, it allows for faster than light travel to far-flung locations."
	icon = 'icons/obj/machines/gateway.dmi'
	icon_state = "off"
	density = TRUE
	anchored = TRUE

	var/active = FALSE

/obj/machinery/gateway/initialise()
	. = ..()
	update_icon()
	if(dir == 2)
		density = FALSE

/obj/machinery/gateway/update_icon()
	if(active)
		icon_state = "on"
		return
	icon_state = "off"

/*
 * Gateway Centres
 *
 * These need all eight of the surrounding pieces before they can be turned on.
 */
/obj/machinery/gateway/centre
	icon_state = "offcenter"

	var/list/obj/machinery/gateway/linked = list() // All of the pieces around this.
	var/ready = FALSE // Whether we've got all of the pieces.

/obj/machinery/gateway/centre/initialise()
	. = ..()
	density = TRUE // Things have to bump into this to go through, the only piece they can walk over is the southern one.

/obj/machinery/gateway/centre/update_icon()
	icon_state = active ? "oncenter" : "offcenter"

/obj/machinery/gateway/centre/attack_hand(mob/user)
	if(!ready)
		detect()
	else if(!active)
		if(length(linked) == 8 && can_activate(user))
			set_active(TRUE)
	else
		set_active(FALSE)

// Finds all of the pieces around this, and turns everything off if any are missing.
/obj/machinery/gateway/centre/proc/detect()
	linked = list()
	for(var/direction in GLOBL.alldirs)
		var/obj/machinery/gateway/piece = locate() in get_step(src, direction)
		if(isnull(piece))
			ready = FALSE
			set_active(FALSE)
			return
		linked.Add(piece)
	ready = TRUE

// Returns TRUE if this can be turned on, otherwise tells the user why not.
/obj/machinery/gateway/centre/proc/can_activate(mob/user)
	return TRUE

// Turns this and all of the pieces around it on or off.
/obj/machinery/gateway/centre/proc/set_active(new_active)
	for_no_type_check(var/obj/machinery/gateway/piece, linked)
		piece.active = new_active
		piece.update_icon()
	active = new_active
	update_icon()

/*
 * Station
 */
/obj/machinery/gateway/centre/station
	var/wait = 0 // The world.time that this can first be turned on at.
	var/obj/machinery/gateway/centre/away/awaygate = null

/obj/machinery/gateway/centre/station/initialise()
	. = ..()
	wait = world.time + CONFIG_GET(/decl/configuration_entry/gateway_delay)	//+ thirty minutes default
	awaygate = locate(/obj/machinery/gateway/centre/away)

/obj/machinery/gateway/centre/station/process()
	if(stat & (NOPOWER))
		if(active)
			set_active(FALSE)
		return

	if(active)
		use_power(5000)

/obj/machinery/gateway/centre/station/can_activate(mob/user)
	if(!powered())
		return FALSE
	if(isnull(awaygate))
		to_chat(user, SPAN_NOTICE("Error: No destination found."))
		return FALSE
	if(world.time < wait)
		to_chat(user, SPAN_NOTICE("Error: Warpspace triangulation in progress. Estimated time to completion: [round(((wait - world.time) / 10) / 60)] minutes."))
		return FALSE
	return TRUE

//okay, here's the good teleporting stuff
/obj/machinery/gateway/centre/station/Bumped(atom/movable/M)
	if(!ready)
		return
	if(!active)
		return
	if(!awaygate)
		return
	if(awaygate.calibrated)
		M.forceMove(get_step(awaygate.loc, SOUTH))
		M.set_dir(SOUTH)
		return
	else
		var/obj/effect/landmark/dest = pick(GLOBL.awaydestinations)
		if(dest)
			M.forceMove(dest.loc)
			M.set_dir(SOUTH)
			use_power(5000)
		return

/obj/machinery/gateway/centre/station/attack_tool(obj/item/tool, mob/user)
	if(ismultitool(tool))
		to_chat(user, "\black The gate is already calibrated, there is no work for you to do here.")
		return TRUE
	return ..()

/*
 * Away
 */
/obj/machinery/gateway/centre/away
	power_state = USE_POWER_OFF

	var/calibrated = TRUE
	var/obj/machinery/gateway/centre/station/stationgate = null

/obj/machinery/gateway/centre/away/initialise()
	. = ..()
	stationgate = locate(/obj/machinery/gateway/centre/station)

/obj/machinery/gateway/centre/away/can_activate(mob/user)
	if(isnull(stationgate))
		to_chat(user, SPAN_NOTICE("Error: No destination found."))
		return FALSE
	return TRUE

/obj/machinery/gateway/centre/away/Bumped(atom/movable/M)
	if(!ready)
		return
	if(!active)
		return
	if(iscarbon(M))
		for(var/obj/item/implant/exile/E in M)//Checking that there is an exile implant in the contents
			if(E.imp_in == M)//Checking that it's actually implanted vs just in their pocket
				to_chat(M, "\black The station gate has detected your exile implant and is blocking your entry.")
				return
	M.forceMove(get_step(stationgate.loc, SOUTH))
	M.set_dir(SOUTH)

/obj/machinery/gateway/centre/away/attack_tool(obj/item/tool, mob/user)
	if(ismultitool(tool))
		if(calibrated)
			to_chat(user, "\black The gate is already calibrated, there is no work for you to do here.")
		else
			to_chat(user, "\blue <b>Recalibration successful!</b>: \black This gate's systems have been fine tuned. Travel to this gate will now be on target.")
			calibrated = TRUE
		return TRUE
	return ..()