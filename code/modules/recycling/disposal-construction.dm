/*
 * Disposal Construct
 *
 * This is the pipe or machine that you drag around, not the finished one that's attached to the floor.
 */
/obj/structure/disposalconstruct
	name = "disposal pipe segment"
	desc = "A huge pipe segment used for constructing disposal systems."
	icon = 'icons/obj/pipes/disposal.dmi'
	icon_state = "conpipe-s"
	anchored = FALSE
	density = FALSE
	pressure_resistance = 5 * ONE_ATMOSPHERE
	matter_amounts = alist(/decl/material/steel = 1850)
	level = 2

	var/decl/disposal_fitting/fitting // What this turns into when it's welded in place.

/obj/structure/disposalconstruct/New(loc, fitting_type = /decl/disposal_fitting/pipe/straight, new_dir = SOUTH, is_anchored = FALSE)
	. = ..()
	fitting = GET_DECL_INSTANCE(fitting_type)
	set_dir(new_dir)
	anchored = is_anchored
	density = !fitting.under_floor
	update()

// Updates the icon to match the type of fitting.
/obj/structure/disposalconstruct/proc/update()
	icon_state = fitting.get_construct_icon_state(anchored)
	if(invisibility) // If it's invisible, fade the icon.
		icon -= rgb(0, 0, 0, 128)

// hide called by levelupdate if turf intact status changes
// change visibility status and force update of icon
/obj/structure/disposalconstruct/hide(intact)
	invisibility = (intact && level == 1) ? 101 : 0	// hide if floor is intact
	update()

// flip and rotate verbs
/obj/structure/disposalconstruct/verb/rotate()
	set category = null
	set name = "Rotate Pipe"
	set src in oview(1)

	if(usr.stat)
		return

	if(anchored)
		to_chat(usr, "You must unfasten the pipe before rotating it.")
		return

	set_dir(turn(dir, -90))
	update()

/obj/structure/disposalconstruct/verb/flip()
	set category = null
	set name = "Flip Pipe"
	set src in oview(1)

	if(usr.stat)
		return

	if(anchored)
		to_chat(usr, "You must unfasten the pipe before flipping it.")
		return

	set_dir(turn(dir, 180))
	if(isnotnull(fitting.flipped_type))
		fitting = GET_DECL_INSTANCE(fitting.flipped_type)
	update()

/obj/structure/disposalconstruct/attack_tool(obj/item/tool, mob/user)
	if(iswrench(tool))
		add_fingerprint(user)
		if(can_attach(user))
			toggle_anchored(tool, user)
		return TRUE
	if(iswelder(tool))
		add_fingerprint(user)
		if(can_attach(user))
			weld_in_place(tool, user)
		return TRUE
	return ..()

// Returns TRUE if there's nothing stopping this from being attached here, otherwise tells the user why not.
/obj/structure/disposalconstruct/proc/can_attach(mob/user)
	var/turf/T = loc
	if(T.intact)
		to_chat(user, "You can only attach the [fitting.name] if the floor plating is removed.")
		return FALSE

	var/obj/structure/disposalpipe/pipe = locate() in T
	if(!fitting.under_floor)
		if(!istype(pipe, /obj/structure/disposalpipe/trunk))
			to_chat(user, "The [fitting.name] requires a trunk underneath it in order to work.")
			return FALSE
		return TRUE

	if(isnull(pipe))
		return TRUE
	var/pipe_directions = istype(pipe, /obj/structure/disposalpipe/broken) ? pipe.dir : pipe.dpdir
	if(pipe_directions & get_pipe_end_directions(dir, fitting.ends))
		to_chat(user, "There is already a [fitting.name] at that location.")
		return FALSE
	return TRUE

// Attaches this to the floor, or detaches it if it already is.
/obj/structure/disposalconstruct/proc/toggle_anchored(obj/item/tool, mob/user)
	var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	if(!wrench.do_job(tool, user, src, message = "You [anchored ? "detach" : "attach"] the [fitting.name] [anchored ? "from" : "to"] the underfloor.", volume = 100))
		return

	anchored = !anchored
	density = !fitting.under_floor
	if(fitting.under_floor) // Disposal bins shouldn't disappear under the floor.
		level = anchored ? 1 : 2
	update()

// Turns this into the finished pipe or machine.
/obj/structure/disposalconstruct/proc/weld_in_place(obj/item/tool, mob/user)
	if(!anchored)
		to_chat(user, "You need to attach it to the plating first!")
		return

	var/decl/tool/welder/welder = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	if(!welder.do_job(tool, user, src, 2 SECONDS, "Welding the [fitting.name] in place.", volume = 100))
		return
	if(!anchored || !can_attach(user))
		return

	to_chat(user, "The [fitting.name] has been welded in place!")
	fitting.build(src)
	qdel(src)