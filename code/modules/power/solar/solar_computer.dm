/proc/rate_control(S, V, C, Min = 1, Max = 5, Limit = null) //How not to name vars
	var/href = "<A href='byond://?src=\ref[S];rate control=1;[V]"
	var/rate = "[href]=-[Max]'>-</A>[href]=-[Min]'>-</A> [(C?C : 0)] [href]=[Min]'>+</A>[href]=[Max]'>+</A>"
	if(Limit)
		return "[href]=-[Limit]'>-</A>" + rate + "[href]=[Limit]'>+</A>"
	return rate

//
// Solar Control Computer
//
/obj/machinery/power/solar_control
	name = "solar panel control"
	desc = "A controller for solar panel arrays."
	icon = 'icons/obj/machines/computer.dmi'
	icon_state = "solar"
	anchored = TRUE
	density = TRUE

	power_state = USE_POWER_IDLE
	power_usage = alist(
		USE_POWER_IDLE = 250
	)

	var/id = 0
	var/cdir = 0
	var/targetdir = 0		// target angle in manual tracking (since it updates every game minute)
	var/gen = 0 // How much power the connected panels are generating.
	var/track = TRACKING_OFF
	var/trackrate = 600		// 300-900 seconds
	var/nexttime = 0		// time for a panel to rotate of 1° in manual tracking
	var/obj/machinery/power/tracker/connected_tracker = null
	var/list/obj/machinery/power/solar/connected_panels = list()

/obj/machinery/power/solar_control/initialise()
	. = ..()
	if(isnull(powernet))
		connect_to_network()

/obj/machinery/power/solar_control/Destroy()
	for_no_type_check(var/obj/machinery/power/solar/M, connected_panels)
		connected_panels.Remove(M)
		M.unset_control()
	connected_tracker?.unset_control()
	connected_tracker = null
	return ..()

/obj/machinery/power/solar_control/update_icon()
	if(stat & BROKEN)
		icon_state = "broken"
		cut_overlays()
		return
	if(stat & NOPOWER)
		icon_state = "c_unpowered"
		cut_overlays()
		return
	icon_state = "solar"
	cut_overlays()
	if(cdir > -1)
		set_dir(angle2dir(cdir))
		add_overlay(mutable_appearance(icon, "solcon-o", layer = FLY_LAYER))
	return

/obj/machinery/power/solar_control/attack_ai(mob/user)
	add_fingerprint(user)
	if(stat & (BROKEN | NOPOWER))
		return
	interact(user)

/obj/machinery/power/solar_control/attack_hand(mob/user)
	if(!..())
		interact(user)

/obj/machinery/power/solar_control/interact(mob/user)
	user.set_machine(src)

	var/html = "<B><span class='highlight'>Generated power</span></B> : [round(gen)] W<BR>"
	html += "<B><span class='highlight'>Orientation</span></B>: [rate_control(src,"cdir","[cdir]&deg",1,15)] ([angle2text(cdir)])<BR>"
	html += "<B><span class='highlight'>Tracking:</B><div class='statusDisplay'>"
	switch(track)
		if(TRACKING_OFF)
			html += "<span class='linkOn'>Off</span> <A href='byond://?src=\ref[src];track=1'>Timed</A> <A href='byond://?src=\ref[src];track=2'>Auto</A><BR>"
		if(TRACKING_MANUAL)
			html += "<A href='byond://?src=\ref[src];track=0'>Off</A> <span class='linkOn'>Timed</span> <A href='byond://?src=\ref[src];track=2'>Auto</A><BR>"
		if(TRACKING_AUTO)
			html += "<A href='byond://?src=\ref[src];track=0'>Off</A> <A href='byond://?src=\ref[src];track=1'>Timed</A> <span class='linkOn'>Auto</span><BR>"

	html += "Tracking Rate: [rate_control(src,"tdir","[trackrate] deg/h ([trackrate<0 ? "CCW" : "CW"])",1,30,180)]</div><BR>"

	html += "<B><span class='highlight'>Connected devices:</span></B><div class='statusDisplay'>"

	html += "<A href='byond://?src=\ref[src];search_connected=1'>Search for devices</A><BR>"
	html += "Solar panels : [length(connected_panels)] connected<BR>"
	html += "Solar tracker : [connected_tracker ? "<span class='good'>Found</span>" : "<span class='bad'>Not found</span>"]</div><BR>"

	var/datum/browser/popup = new /datum/browser(user, "solcon", name)
	popup.set_content(html)
	popup.open()

/obj/machinery/power/solar_control/attack_tool(obj/item/tool, mob/user)
	if(isscrewdriver(tool))
		var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(screwdriver.do_job(tool, user, src, 2 SECONDS))
			if(stat & BROKEN)
				FEEDBACK_BROKEN_GLASS_FALLS(user)
				var/obj/structure/computerframe/frame = new /obj/structure/computerframe(GET_TURF(src))
				new /obj/item/shard(GET_TURF(src))
				frame.circuit = new /obj/item/circuitboard/solar_control(frame)
				frame.state = 3
				frame.icon_state = "3"
				frame.anchored = TRUE
				for(var/obj/C in src)
					C.forceMove(loc)
				qdel(src)
			else
				FEEDBACK_DISCONNECT_MONITOR(user)
				var/obj/structure/computerframe/frame = new /obj/structure/computerframe(GET_TURF(src))
				frame.circuit = new /obj/item/circuitboard/solar_control(frame)
				frame.state = 4
				frame.icon_state = "4"
				frame.anchored = TRUE
				for(var/obj/C in src)
					C.forceMove(loc)
				qdel(src)
		return TRUE

	return ..()

/obj/machinery/power/solar_control/process()
	// Panels keep generating power even if the computer is broken or doesn't have any.
	gen = 0
	for_no_type_check(var/obj/machinery/power/solar/panel, connected_panels)
		if(isnull(panel.powernet))
			continue
		if(panel.powernet == powernet)
			gen += panel.generated_power
		else
			panel.unset_control()
	add_avail(gen)

	if(stat & (NOPOWER | BROKEN))
		return

	if(isnotnull(connected_tracker) && connected_tracker.powernet != powernet) //NOTE : handled here so that we don't add trackers to the processing list
		connected_tracker.unset_control()

	// Timed tracking turns by a single degree each time, the panels catch up the next time that the sun moves.
	if(track == TRACKING_MANUAL && trackrate && nexttime <= world.time)
		targetdir = WRAP(targetdir + (trackrate > 0 ? 1 : -1), 0, 360)
		nexttime += 36000 / abs(trackrate)

	updateDialog()

/obj/machinery/power/solar_control/Topic(href, href_list)
	if(..())
		CLOSE_BROWSER(usr, "window=solcon")
		usr.unset_machine()
		return

	if(href_list["rate control"])
		if(href_list["cdir"])
			cdir = WRAP(cdir + text2num(href_list["cdir"]), 0, 360)
			targetdir = cdir
			if(track == TRACKING_AUTO) //manual update, so losing auto-tracking
				track = TRACKING_OFF
			update()
		if(href_list["tdir"])
			src.trackrate = dd_range(-7200, 7200, src.trackrate + text2num(href_list["tdir"]))
			if(src.trackrate)
				nexttime = world.time + 36000 / abs(trackrate)

	if(href_list["track"])
		track = text2num(href_list["track"])
		if(track == TRACKING_MANUAL) //begin manual tracking
			targetdir = cdir
			if(trackrate)
				nexttime = world.time + 36000 / abs(trackrate)
		update()

	if(href_list["search_connected"])
		search_for_connected()
		update()

	interact(usr)
	return TRUE

/obj/machinery/power/solar_control/power_change()
	. = ..()
	update_icon()

/obj/machinery/power/solar_control/ex_act(severity)
	switch(severity)
		if(EX_ACT_DEVASTATING)
			qdel(src)
			return
		if(EX_ACT_HEAVY)
			if(prob(50))
				broken()
		if(EX_ACT_LIGHT)
			if(prob(25))
				broken()
	return

/obj/machinery/power/solar_control/blob_act()
	if(prob(75))
		broken()
		src.density = FALSE

// Connects every unconnected panel on the same powernet, along with a tracker if there isn't one already.
/obj/machinery/power/solar_control/proc/search_for_connected()
	if(isnull(powernet))
		return

	for(var/obj/machinery/power/solar/panel in powernet.nodes)
		if(isnull(panel.control) && !(panel.stat & BROKEN))
			panel.control = src
			connected_panels.Add(panel)

	if(isnotnull(connected_tracker))
		return
	for(var/obj/machinery/power/tracker/tracker in powernet.nodes)
		if(isnull(tracker.control))
			tracker.control = src
			connected_tracker = tracker
			return

// Works out which way to face, then turns every connected panel. Called whenever the sun moves or a setting is changed.
// The panels are always updated, as their power and shade change even if they don't turn.
/obj/machinery/power/solar_control/proc/update()
	if(!(stat & (NOPOWER | BROKEN)))
		switch(track)
			if(TRACKING_MANUAL)
				cdir = targetdir
			if(TRACKING_AUTO)
				connected_tracker?.set_angle(global.PCsun.angle) // This also updates cdir.

	for_no_type_check(var/obj/machinery/power/solar/panel, connected_panels)
		panel.face_angle(cdir)
	update_icon()

/obj/machinery/power/solar_control/proc/broken()
	stat |= BROKEN
	update_icon()

// Variant that activates itself automatically on spawning.
/obj/machinery/power/solar_control/tracking
	track = TRACKING_AUTO

// Powernets don't exist yet when this is initialised, so it has to wait for the sun to move.
/obj/machinery/power/solar_control/tracking/update()
	if(!length(connected_panels))
		search_for_connected()
	. = ..()