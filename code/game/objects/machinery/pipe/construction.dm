/*
 * Contents:
 *	Buildable pipes
 *	Buildable meters
 */

/*
 * Pipe Fitting
 */
/obj/item/pipe
	name = "pipe"
	desc = "A pipe"
	icon = 'icons/obj/pipes/pipe_item.dmi'
	icon_state = "simple"
	item_state = "buildpipe"

	force = 7
	level = 2

	var/decl/pipe_fitting/fitting // What this turns into when it's fastened.
	var/pipename // The name of the machine that this was made from, if any.

/obj/item/pipe/New(loc, fitting_type = /decl/pipe_fitting/simple, new_dir = NORTH, obj/machinery/atmospherics/make_from = null)
	. = ..()
	if(isnotnull(make_from))
		fitting_type = get_pipe_fitting_type(make_from)
		new_dir = make_from.dir
		pipename = make_from.name
		color = make_from.color

	fitting = GET_DECL_INSTANCE(fitting_type)
	name = "[fitting.name] fitting"
	icon_state = fitting.icon_state
	set_dir(new_dir)
	pixel_x = rand(-5, 5)
	pixel_y = rand(-5, 5)

// Rotates the pipe item clockwise.
/obj/item/pipe/verb/rotate()
	set category = null
	set name = "Rotate Pipe"
	set src in oview(1)

	if(usr.stat || usr.restrained())
		return
	set_dir(fitting.get_allowed_dir(turn(dir, -90)))

/obj/item/pipe/Move()
	. = ..()
	set_dir(fitting.get_allowed_dir(dir))

/obj/item/pipe/attack_self(mob/user)
	return rotate()

/obj/item/pipe/attack_tool(obj/item/tool, mob/user)
	if(iswrench(tool))
		if(isturf(loc))
			fasten(tool, user)
		return TRUE
	return ..()

// Turns this into the machine that it's for, unless there's already something in the way.
/obj/item/pipe/proc/fasten(obj/item/tool, mob/user)
	set_dir(fitting.get_allowed_dir(dir))
	var/pipe_directions = get_pipe_end_directions(dir, fitting.ends | fitting.heat_ends)
	for(var/obj/machinery/atmospherics/machine in loc)
		if(machine.initialize_directions & pipe_directions) // Matches at least one direction on either type of pipe.
			to_chat(user, SPAN_WARNING("There is already a pipe at that location."))
			return

	var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	if(!wrench.do_job(tool, user, src))
		return
	if(!fitting.build(loc, dir, color, pipename))
		to_chat(user, SPAN_WARNING("There's nothing to connect \the [src] to!"))
		return

	user.visible_message(
		"[user] fastens \the [src].",
		SPAN_INFO("You have fastened \the [src]."),
		"You hear a ratchet."
	)
	qdel(src)

/*
 * Meter
 */
/obj/item/pipe_meter
	name = "meter"
	desc = "A meter that can be laid on pipes"
	icon = 'icons/obj/pipes/pipe_item.dmi'
	icon_state = "meter"
	item_state = "buildpipe"
	w_class = WEIGHT_CLASS_BULKY

/obj/item/pipe_meter/attack_tool(obj/item/tool, mob/user)
	if(iswrench(tool))
		if(!locate(/obj/machinery/atmospherics/pipe, loc))
			to_chat(user, SPAN_WARNING("You need to fasten it to a pipe."))
			return TRUE
		var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(wrench.do_job(tool, user, src, message = SPAN_NOTICE("You fasten the meter to the pipe.")))
			new /obj/machinery/meter(loc)
			qdel(src)
		return TRUE
	return ..()