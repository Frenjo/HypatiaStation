/obj/machinery/pipedispenser
	name = "pipe dispenser"
	icon = 'icons/obj/stationobjs.dmi'
	icon_state = "pipe_d"
	density = TRUE
	anchored = TRUE
	var/unwrenched = 0
	var/wait = 0
	var/pipe_layer = PIPE_LAYER_DEFAULT // The layer that new pipes are set to.

/obj/machinery/pipedispenser/attack_hand(mob/user)
	if(..())
		return

	var/dat = "<b>Pipe layer:</b>"
	for(var/i in PIPE_LAYER_MIN to PIPE_LAYER_MAX)
		dat += i == pipe_layer ? " <b>[i]</b>" : " <A href='byond://?src=\ref[src];layer=[i]'>[i]</A>"
	dat += "<BR><BR>"
	var/category = null
	for_no_type_check(var/decl/pipe_fitting/fitting, get_ordered_decls(/decl/pipe_fitting, "dispenser_order"))
		if(category != fitting.dispenser_category)
			category = fitting.dispenser_category
			dat += "<b>[category]:</b><BR>"
		dat += "<A href='byond://?src=\ref[src];make=[fitting.type]'>[fitting.dispenser_name]</A><BR>"

	SHOW_BROWSER(user, "<HEAD><TITLE>[src]</TITLE></HEAD><TT>[dat]</TT>", "window=pipedispenser")
	onclose(user, "pipedispenser")
	return

/obj/machinery/pipedispenser/can_handle_topic(mob/user)
	. = ..()
	if(!.)
		return
	if(unwrenched || !user.is_free_to_act())
		return FALSE
	if(wait) // Should probably add some feedback text here.
		return FALSE

/obj/machinery/pipedispenser/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(topic.has("make"))
		var/decl/dispenser_fitting/fitting = get_dispenser_fitting(topic.get_path("make"), /decl/pipe_fitting)
		if(wait || isnull(fitting))
			return
		fitting.dispense(loc, pipe_layer = pipe_layer)
		wait = TRUE
		spawn(fitting.dispenser_delay)
			wait = FALSE

	else if(topic.has("layer"))
		var/new_layer = round(topic.get_num("layer"))
		if(new_layer in PIPE_LAYER_MIN to PIPE_LAYER_MAX)
			pipe_layer = new_layer
			updateUsrDialog()

/obj/machinery/pipedispenser/attack_tool(obj/item/tool, mob/user)
	if(iswrench(tool))
		add_fingerprint(user)
		var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(!unwrenched)
			if(wrench.do_job(tool, user, src, 4 SECONDS, SPAN_INFO("You begin to unfasten \the [src] from the floor...")) && !unwrenched)
				user.visible_message(
					"[user] unfastens \the [src].",
					SPAN_INFO("You have unfastened \the [src]. Now it can be pulled somewhere else."),
					"You hear a ratchet."
				)
				anchored = FALSE
				stat |= MAINT
				unwrenched = 1
				if(user.machine == src)
					CLOSE_BROWSER(user, "window=pipedispenser")
		else
			if(wrench.do_job(tool, user, src, 2 SECONDS, SPAN_INFO("You begin to fasten \the [src] to the floor...")) && unwrenched)
				user.visible_message(
					"[user] fastens \the [src].",
					SPAN_INFO("You have fastened \the [src]. Now it can dispense pipes."),
					"You hear a ratchet."
				)
				anchored = TRUE
				stat &= ~MAINT
				unwrenched = 0
				power_change()
		return TRUE

	return ..()

/obj/machinery/pipedispenser/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/pipe) || istype(I, /obj/item/pipe_meter))
		add_fingerprint(user)
		to_chat(user, SPAN_INFO("You put \the [I] back into \the [src]."))
		user.drop_item()
		qdel(I)
		return TRUE

	return ..()

/obj/machinery/pipedispenser/disposal
	name = "disposal pipe dispenser"
	icon = 'icons/obj/stationobjs.dmi'
	icon_state = "pipe_d"
	density = TRUE
	anchored = TRUE

/*
//Allow you to push disposal pipes into it (for those with density 1)
obj/machinery/pipedispenser/disposal/Crossed(var/obj/structure/disposalconstruct/pipe)
	if(istype(pipe) && !pipe.anchored)
		del(pipe)

Nah
*/

//Allow you to drag-drop disposal pipes into it
/obj/machinery/pipedispenser/disposal/MouseDrop_T(obj/structure/disposalconstruct/pipe, mob/user)
	if(!user.is_free_to_act())
		return

	if (!istype(pipe) || get_dist(user, src) > 1 || get_dist(src,pipe) > 1 )
		return

	if (pipe.anchored)
		return

	qdel(pipe)

/obj/machinery/pipedispenser/disposal/attack_hand(mob/user)
	if(..())
		return

	var/dat = "<b>Disposal Pipes</b><br><br>"
	for_no_type_check(var/decl/disposal_fitting/fitting, get_ordered_decls(/decl/disposal_fitting, "dispenser_order"))
		dat += "<A href='byond://?src=\ref[src];dmake=[fitting.type]'>[fitting.dispenser_name]</A><BR>"

	SHOW_BROWSER(user, "<HEAD><TITLE>[src]</TITLE></HEAD><TT>[dat]</TT>", "window=pipedispenser")
	return

/obj/machinery/pipedispenser/disposal/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(topic.has("dmake"))
		var/decl/dispenser_fitting/fitting = get_dispenser_fitting(topic.get_path("dmake"), /decl/disposal_fitting)
		if(isnull(fitting))
			return
		fitting.dispense(loc)
		wait = TRUE
		spawn(fitting.dispenser_delay)
			wait = FALSE

// adding a pipe dispensers that spawn unhooked from the ground
/obj/machinery/pipedispenser/orderable
	anchored = FALSE
	unwrenched = 1

/obj/machinery/pipedispenser/disposal/orderable
	anchored = FALSE
	unwrenched = 1
