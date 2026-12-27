/*
 * Overview:
 *	Used to create objects that need a per step proc call. Default definition of 'initialize()'
 *	stores a reference to src machine in global 'machines list'. Default definition
 *	of 'Destroy' removes reference to src machine in global 'machines list'.
 *
 * Class Variables:
 *	power_state (num)
 *		Which constant power usage currently applies.
 *		Possible Values:
 *			USE_POWER_OFF -- machine isn't constantly using any power
 *			USE_POWER_IDLE -- machine is using power at its idle power level
 *			USE_POWER_ACTIVE -- machine is using power at its active power level
 *
 *	power_usage (associative list)
 *		USE_POWER_IDLE (num)
 *			Value for the amount of power to use when in idle power mode.
 *		USE_POWER_ACTIVE (num)
 *			Value for the amount of power to use when in active power mode
 *
 *	power_channel (string)
 *		What channel to draw from when drawing power for power mode
 *		Possible Values:
 *			EQUIP -- Equipment Channel
 *			LIGHT -- Lighting Channel
 *			ENVIRON -- Environment Channel
 *
 *	component_parts (list)
 *		A list of component parts of machine used by frame based machines.
 *
 *	uid (num)
 *		Unique id of machine across all machines.
 *
 *	gl_uid (global num)
 *		Next uid value in sequence.
 *
 *	stat (bitflag)
 *		Machine status bit flags.
 *		Possible bit flags:
 *			BROKEN -- Machine is broken.
 *			NOPOWER -- No power is being supplied to machine.
 *			POWEROFF -- tbd
 *			MAINT -- Machine is currently undergoing maintenance.
 *			EMPED: -- Temporary broken by EMP pulse.
 *
 * Class Procs:
 *	initialize()	'game/machinery/machine.dm'
 *
 *	Destroy()	'game/machinery/machine.dm'
 *
 *	get_power_usage()	'game/machinery/machine.dm'
 *		Returns how much power the machine constantly uses, based on 'power_state' and 'power_usage'.
 *		This is included in the area's running total for as long as the machine is in it.
 *
 *	update_power_state(), update_power_usage(), update_power_channel()	'game/machinery/machine.dm'
 *		These are the only ways that 'power_state', 'power_usage' and 'power_channel' should be changed,
 *		because otherwise the area's running total won't match. See 'retally_power()' to check it.
 *
 *	powered(chan = EQUIP)	'modules/power/power.dm'
 * 		Checks to see if area that contains the object has power available for power
 * 		channel given in 'chan'.
 *
 *	use_power(amount, chan=EQUIP)	'modules/power/power.dm'
 *		Uses 'amount' once from the power channel 'chan' of the area that contains the object.
 *		This is in addition to the power that the machine constantly uses.
 *
 *	power_change()	'modules/power/power.dm'
 *		Called by the area that contains the object when ever that area under goes a
 *		power state change (area runs out of power, or area channel is turned off).
 *
 *	RefreshParts()	'game/machinery/machine.dm'
 *		Called to refresh the variables in the machine that are contributed to by parts
 *		contained in the component_parts list. (example: glass and material amounts for
 *		the autolathe)
 *		Default definition does nothing.
 *
 *	assign_uid()	'game/machinery/machine.dm'
 *		Called by machine to assign a value to the uid variable.
 *
 *	process()	'game/machinery/machine.dm'
 *		Called by the machinery process once per game tick for each machine that is listed in the 'machines' list.
 *		Returning PROCESS_KILL removes the machine from that list, which is all that the default definition does.
 *
 * Originally compiled by Aygar, reformatted by Frenjo.
 */
/obj/machinery
	name = "machinery"
	icon = 'icons/obj/stationobjs.dmi'

	// Unique IDs.
	var/static/static_uid = 0
	var/uid

	// The area whose machines_list this is currently in, see update_area().
	var/area/current_area = null

	// Power.
	var/power_channel = EQUIP // This can be either EQUIP, LIGHT or ENVIRON.
	var/power_state = USE_POWER_IDLE // This one used to be called use_power.
	var/alist/power_usage = alist(
		USE_POWER_IDLE = 0, // Power usage while in the USE_POWER_IDLE state.
		USE_POWER_ACTIVE = 0 // Power usage while in the USE_POWER_ACTIVE state.
	)

	// Stores machinery-specific bitflag values.
	// Overridden on subtypes or manipulated with *_MACHINERY_FLAGS(MACHINE, FLAGS) macros.
	var/machinery_flags

	var/panel_open = FALSE // Whether the maintenance panel is open, used by MACHINERY_FLAG_HAS_PANEL.

	var/stat = 0
	var/emagged = 0

	var/list/obj/item/component_parts = null //list of all the parts used to build it, if made from certain kinds of frames.
	var/board_path = null // The circuit board that this is built from, which also decides which parts it starts with.
	var/list/starting_parts = null // An associative list of part types to amounts, only needed if it starts with different parts to the ones on its board.

	var/newly_built = FALSE // Whether this was built from a frame. It's already set by the time that initialise() is called.

	// The component with the steps for taking this apart, used by MACHINERY_FLAG_CAN_DISMANTLE. Subtypes of it can have extra steps.
	var/dismantling_type = /datum/component/construction/machinery/dismantling

/obj/machinery/New()
	SHOULD_CALL_PARENT(TRUE)

	. = ..()
	add_parts()
	update_area()

/obj/machinery/initialise()
	. = ..()
	global.PCmachinery.register_machine(src)
	return INITIALISE_LATE

/obj/machinery/late_initialise()
	. = ..()
	refresh_parts()
	// When a map is being set up, its areas tell all of their machines whether there's any power instead.
	if(!global.PCinitialisation.initialising_map && isnotnull(current_area))
		power_change()

/obj/machinery/Destroy()
	set_current_area(null)
	global.PCmachinery.unregister_machine(src)

	for_no_type_check(var/obj/item/part, component_parts)
		if(part.loc == src || isnull(part.loc)) // Any that are somewhere else were dropped when this was taken apart.
			qdel(part)
	component_parts = null
	if(length(contents)) // The same for contents, apart from anybody who's inside.
		var/turf/T = GET_TURF(src)
		for_no_type_check(var/atom/movable/mover, src)
			if(isliving(mover) && isnotnull(T))
				var/mob/living/occupant = mover
				occupant.client?.set_eye(occupant, MOB_PERSPECTIVE)
				occupant.forceMove(T)
			else
				qdel(mover)
	return ..()

/obj/machinery/on_moved(atom/old_loc)
	. = ..()
	if(!GC_DESTROYED(src) && update_area())
		power_change()

/*
 * update_area()
 *
 * Makes sure that this is in the machines_list of the area that it's in, and not in any others.
 * This needs to be called whenever the machine or the turf under it changes area.
 * Machines which aren't directly on a turf, such as cyborg cameras, don't belong to any area or use its power.
 * Returns TRUE if it's now in a different area, power_change() should usually be called afterwards.
 */
/obj/machinery/proc/update_area()
	var/area/new_area = isturf(loc) ? loc.loc : null
	if(new_area == current_area)
		return FALSE
	set_current_area(new_area)
	return isnotnull(new_area)

// Moves this and its power usage from current_area to new_area, either of which can be null.
/obj/machinery/proc/set_current_area(area/new_area)
	PRIVATE_PROC(TRUE)

	var/usage = get_power_usage()
	if(isnotnull(current_area))
		current_area.machines_list.Remove(src)
		current_area.power_use_change(-usage, power_channel)
	current_area = new_area
	if(isnotnull(current_area))
		current_area.machines_list.Add(src)
		current_area.power_use_change(usage, power_channel)

// Machines only need to process if they override this, using power doesn't count as the area handles it.
// Overrides that need to keep processing shouldn't return ..().
/obj/machinery/process()
	return PROCESS_KILL

/obj/machinery/emp_act(severity)
	if(power_state && stat == 0)
		use_power(7500 / severity)

		var/obj/effect/overlay/pulse2 = new /obj/effect/overlay(loc)
		pulse2.icon = 'icons/effects/effects.dmi'
		pulse2.icon_state = "empdisable"
		pulse2.name = "emp sparks"
		pulse2.anchored = TRUE
		pulse2.set_dir(pick(GLOBL.cardinal))

		QDEL_IN(pulse2, 1 SECOND)
	..()

/obj/machinery/ex_act(severity)
	destroy_by_explosion(severity, 25)

/obj/machinery/blob_act()
	if(prob(50))
		qdel(src)

/obj/machinery/Topic(href, href_list) // DEPRECATED
	..()
	if(stat & (NOPOWER | BROKEN))
		return TRUE
	if(usr.is_helpless())
		return TRUE
	if(!usr.is_advanced_tool_user())
		FEEDBACK_NOT_ENOUGH_DEXTERITY(usr)
		return TRUE
	if(issilicon(usr) && !allowed(usr)) // Not every silicon has access to the station.
		FEEDBACK_ACCESS_DENIED(usr)
		return TRUE

	var/norange = 0
	if(ishuman(usr))
		var/mob/living/carbon/human/H = usr
		if(istype(H.l_hand, /obj/item/tk_grab))
			norange = 1
		else if(istype(H.r_hand, /obj/item/tk_grab))
			norange = 1

	if(!norange)
		if((!in_range(src, usr) || !isturf(loc)) && !issilicon(usr))
			return TRUE

	add_fingerprint(usr)
	return FALSE

/obj/machinery/can_handle_topic(mob/user)
	. = ..()
	if(!.)
		return
	if(stat & BROKEN)
		return FALSE
	if((stat & NOPOWER) && power_usage[power_state] != 0)
		return FALSE
	if(user.is_helpless())
		return FALSE
	if(!can_access_topic(user))
		FEEDBACK_ACCESS_DENIED(user)
		return FALSE
	if(!user.is_advanced_tool_user())
		FEEDBACK_NOT_ENOUGH_DEXTERITY(user)
		return FALSE

	var/bypass_range = FALSE
	if(ishuman(user))
		var/mob/living/carbon/human/human_user = user
		if(istype(human_user.l_hand, /obj/item/tk_grab) || istype(human_user.r_hand, /obj/item/tk_grab))
			bypass_range = TRUE

	if(!bypass_range)
		if((!in_range(src, user) || !isturf(loc)) && !issilicon(user))
			return FALSE

/*
 * can_access_topic()
 *
 * Returns TRUE if the user has enough access to use the machine's interface at all.
 * Overridden on subtypes which only need access for some actions, these must check it themselves in handle_topic().
 */
/obj/machinery/proc/can_access_topic(mob/user)
	return allowed(user)

/obj/machinery/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	add_fingerprint(user)
	user.set_machine(src)

/obj/machinery/attack_ai(mob/user)
	if(isrobot(user))
		// For some reason attack_robot doesn't work
		// This is to stop robots from using cameras to remotely control machines.
		if(user.client?.eye == user)
			return attack_hand(user)
	else
		return attack_hand(user)

/obj/machinery/attack_paw(mob/user)
	return attack_hand(user)

/obj/machinery/attack_hand(mob/user)
	if(stat & (NOPOWER | BROKEN | MAINT))
		return TRUE
	if(user.is_lying_down() || user.stat)
		return TRUE
	if(!user.is_advanced_tool_user())
		FEEDBACK_NOT_ENOUGH_DEXTERITY(user)
		return TRUE
/*
	//distance checks are made by atom/proc/DblClick
	if((get_dist(src, user) > 1 || !isturf(loc)) && !issilicon(user))
		return 1
*/
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		if(H.getBrainLoss() >= 60)
			visible_message(SPAN_WARNING("[H] stares cluelessly at [src] and drools."))
			return TRUE
		else if(prob(H.getBrainLoss()))
			to_chat(H, SPAN_WARNING("You momentarily forget how to use [src]."))
			return TRUE

	add_fingerprint(user)
	return FALSE

/obj/machinery/attack_tool(obj/item/tool, mob/user)
	var/datum/component/construction/machinery/dismantling/dismantling = null
	if(isnotnull(board_path) && can_reach_parts() && HAS_MACHINERY_FLAGS(src, MACHINERY_FLAG_CAN_DISMANTLE))
		// Most machines are never taken apart, so this is only added when it's needed.
		dismantling = get_component(dismantling_type) || add_component(dismantling_type)
		if(dismantling.check_step(tool, user))
			return TRUE

	if(HAS_MACHINERY_FLAGS(src, MACHINERY_FLAG_HAS_PANEL) && isscrewdriver(tool) && !dismantling?.has_started())
		var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(screwdriver.do_job(tool, user, src, volume = 100))
			toggle_panel(user)
		return TRUE

	return ..()

/*
 * short_out_lock()
 *
 * The usual result of using a cryptographic sequencer on something with a control lock.
 * Returns TRUE if it worked, the actual lock is up to whatever called this.
 */
/obj/machinery/proc/short_out_lock(mob/user)
	if(stat & (BROKEN | NOPOWER))
		FEEDBACK_MACHINE_UNRESPONSIVE(user)
		return FALSE
	if(emagged)
		FEEDBACK_ALREADY_EMAGGED(user)
		return FALSE

	user.visible_message(
		SPAN_WARNING("[user] emags \the [src]."),
		SPAN_WARNING("You short out the lock on \the [src].")
	)
	emagged = TRUE
	return TRUE

/*
 * shock()
 *
 * Has the provided chance to shock the user, as long as we're working.
 * Returns TRUE if they were shocked.
 */
/obj/machinery/proc/shock(mob/user, prb)
	if(stat & (BROKEN | NOPOWER)) // Unpowered, no shock.
		return FALSE
	if(!prob(prb))
		return FALSE
	make_sparks(5, TRUE, src)
	return electrocute_mob(user, GET_AREA(src), src, 0.7) ? TRUE : FALSE

/*
 * toggle_panel()
 *
 * Opens or closes the machine's maintenance panel.
 * Calls on_panel_toggled() afterwards for any subtype-specific updates.
 */
/obj/machinery/proc/toggle_panel(mob/user)
	panel_open = !panel_open
	FEEDBACK_TOGGLE_MAINTENANCE_PANEL(user, panel_open)
	on_panel_toggled(user)

/*
 * on_panel_toggled()
 *
 * Called by toggle_panel() after the maintenance panel has been opened or closed.
 * Overridden on subtypes to update icons, dialogs, etc.
 */
/obj/machinery/proc/on_panel_toggled(mob/user)
	return

// Returns TRUE if there's no maintenance panel in the way of the machine's parts.
/obj/machinery/proc/can_reach_parts()
	return panel_open || !HAS_MACHINERY_FLAGS(src, MACHINERY_FLAG_HAS_PANEL)

/*
 * can_dismantle()
 *
 * Returns TRUE if the machine can currently be dismantled, otherwise tells the user why not and returns FALSE.
 */
/obj/machinery/proc/can_dismantle(mob/user)
	return TRUE

/*
 * dismantle()
 *
 * Called by the dismantling component once it's left a frame behind.
 * Deletes the machine, after dropping its component parts, any stored materials and everything else inside.
 */
/obj/machinery/proc/dismantle()
	for_no_type_check(var/obj/item/part, component_parts)
		part.forceMove(loc)
	for_no_type_check(var/atom/movable/mover, src) // Anything that's left isn't one of its parts.
		mover.forceMove(loc)
	GET_COMPONENT(container, /datum/component/material_container)
	container?.eject_all_sheets()
	qdel(src)

// Returns how much power this constantly uses in its current state.
/obj/machinery/proc/get_power_usage()
	return power_state ? power_usage[power_state] : 0

// Changes the power state, and how much of the area's power this is using to match.
/obj/machinery/proc/update_power_state(new_power_state)
	if(power_state == new_power_state)
		return
	var/old_usage = get_power_usage()
	power_state = new_power_state
	current_area?.power_use_change(get_power_usage() - old_usage, power_channel)

// Changes how much power this uses in the provided state, which doesn't have to be the current one.
/obj/machinery/proc/update_power_usage(state, new_usage)
	if(power_usage[state] == new_usage)
		return
	var/old_usage = get_power_usage()
	power_usage[state] = new_usage
	current_area?.power_use_change(get_power_usage() - old_usage, power_channel)

// Changes which of the area's channels this uses power from.
/obj/machinery/proc/update_power_channel(new_power_channel)
	if(power_channel == new_power_channel)
		return
	var/usage = get_power_usage()
	current_area?.power_use_change(-usage, power_channel)
	power_channel = new_power_channel
	current_area?.power_use_change(usage, power_channel)

/*
 * add_parts()
 *
 * Gives the machine its circuit board and starting parts, if it has a board.
 * Machines which are built from a frame have these replaced with the parts that were used.
 */
/obj/machinery/proc/add_parts()
	if(isnull(board_path))
		return FALSE

	var/obj/item/circuitboard/board_type = board_path
	var/atom/parts_loc = board_type::contain_parts ? src : null
	var/obj/item/circuitboard/board = new board_path(parts_loc)
	if(type in board.build_choices)
		board.set_build_choice(type)
	component_parts = list(board)
	for(var/part_type, amount in (starting_parts || board.req_components))
		if(ispath(part_type, /obj/item/stack))
			component_parts.Add(new part_type(parts_loc, amount))
			continue
		for(var/i in 1 to amount)
			component_parts.Add(new part_type(parts_loc))
	return TRUE

// Replaces the machine's parts with everything inside of the frame that it was just built from.
/obj/machinery/proc/take_frame_parts(atom/frame, keep_inside = TRUE)
	newly_built = TRUE
	QDEL_LIST(component_parts)
	component_parts = list()
	for_no_type_check(var/atom/movable/mover, frame)
		mover.forceMove(keep_inside ? src : null)
		component_parts.Add(mover)

/*
 * get_board_settings()
 *
 * Returns the names of the vars that a computer's circuit board should remember when it's taken apart.
 * This is for things which nobody could set again once it's been rebuilt.
 */
/obj/machinery/proc/get_board_settings()
	return list(nameof(name), nameof(desc))

/*
 * heat_surroundings()
 *
 * Warms the surrounding air towards the provided temperature, using the machine's idle power.
 * This heats the room's air directly, as merging a small amount of warm air back into it can lose the heat.
 */
/obj/machinery/proc/heat_surroundings(target_temperature)
	if(stat & (NOPOWER | BROKEN))
		return
	var/turf/open/T = loc
	if(!istype(T))
		return
	var/datum/gas_mixture/environment = T.return_air()
	if(environment.temperature >= target_temperature)
		return

	// This can't produce more heat than the power that it draws.
	environment.add_thermal_energy(min(environment.get_thermal_energy_change(target_temperature), power_usage[USE_POWER_IDLE]))

/obj/machinery/proc/refresh_parts() //Placeholder proc for machines that are built using frames.
	return FALSE