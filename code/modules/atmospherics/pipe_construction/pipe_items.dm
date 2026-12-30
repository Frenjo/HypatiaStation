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
	var/pipe_layer = PIPE_LAYER_DEFAULT // The layer that this will be on when it's fastened.
	var/pipename // The name of the machine that this was made from, if any.

/obj/item/pipe/New(loc, fitting_type = /decl/pipe_fitting/simple, new_dir = NORTH, new_layer = PIPE_LAYER_DEFAULT, obj/machinery/atmospherics/make_from = null)
	. = ..()
	if(isnotnull(make_from))
		fitting_type = get_pipe_fitting_type(make_from)
		new_dir = make_from.dir
		new_layer = make_from.pipe_layer
		pipename = make_from.name
		color = make_from.color

	fitting = GET_DECL_INSTANCE(fitting_type)
	name = "[fitting.name] fitting"
	icon_state = fitting.icon_state
	pipe_layer = fitting.get_allowed_pipe_layer(new_layer)
	set_dir(new_dir)
	pixel_x = rand(-5, 5)
	pixel_y = rand(-5, 5)

/obj/item/pipe/get_examine_text()
	. = ..()
	if(fitting.min_pipe_layer != fitting.max_pipe_layer)
		. += SPAN_INFO("It is set to pipe layer <em>[pipe_layer]</em>.")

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
	if(!fitting.has_room_at(loc, dir, pipe_layer, user))
		return

	var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	if(!wrench.do_job(tool, user, src))
		return
	if(!fitting.build(loc, dir, color, pipename, pipe_layer))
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

	var/pipe_layer = PIPE_LAYER_DEFAULT // The layer of the pipe that this will read.

/obj/item/pipe_meter/New(loc, new_layer = PIPE_LAYER_DEFAULT)
	. = ..()
	pipe_layer = new_layer

/obj/item/pipe_meter/get_examine_text()
	. = ..()
	. += SPAN_INFO("It is set to pipe layer <em>[pipe_layer]</em>.")

/obj/item/pipe_meter/attack_tool(obj/item/tool, mob/user)
	if(iswrench(tool))
		// This uses whichever pipe is there if none of them are on the right layer.
		var/obj/machinery/atmospherics/pipe/pipe = find_pipe_on_layer(loc, pipe_layer) || locate(/obj/machinery/atmospherics/pipe) in loc
		if(isnull(pipe))
			to_chat(user, SPAN_WARNING("You need to fasten it to a pipe."))
			return TRUE
		var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(wrench.do_job(tool, user, src, message = SPAN_NOTICE("You fasten the meter to the pipe.")))
			var/obj/machinery/meter/meter = new /obj/machinery/meter(loc)
			meter.pipe_layer = pipe.pipe_layer
			qdel(src)
		return TRUE
	return ..()