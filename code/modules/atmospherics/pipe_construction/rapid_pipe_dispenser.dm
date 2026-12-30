#define RPD_MODE_BUILD BITFLAG(0) // Places new fittings.
#define RPD_MODE_WRENCH BITFLAG(1) // Fastens new fittings as they're placed. Without RPD_MODE_BUILD, it works like a wrench instead.
#define RPD_MODE_DESTROY BITFLAG(2) // Gets rid of any loose fittings.
#define RPD_MODE_PAINT BITFLAG(3) // Paints pipes which have already been fastened.

/*
 * Rapid Pipe Dispenser
 *
 * What it can build comes from the same fittings as the pipe dispensers, see dispenser_fittings.dm.
 * The window uses nano/templates/rapid_pipe_dispenser.tmpl and nano/css/rapid_pipe_dispenser.css.
 */
/obj/item/rpd
	name = "rapid pipe dispenser (RPD)"
	desc = "A device used to rapidly build pipes."
	icon = 'icons/obj/items.dmi'
	icon_state = "rpd"
	item_state = "rcd"
	obj_flags = OBJ_FLAG_CONDUCT
	force = 10
	throwforce = 10
	throw_speed = 1
	throw_range = 5
	matter_amounts = /datum/design/rpd::materials
	origin_tech = alist(/decl/tech/materials = 2, /decl/tech/engineering = 2)

	var/modes = RPD_MODE_BUILD | RPD_MODE_WRENCH | RPD_MODE_DESTROY
	var/build_delay = 0.4 SECONDS
	var/colour = "grey" // The name of the colour for new and painted pipes, see pipe_colours.
	var/pipe_layer = PIPE_LAYER_DEFAULT // The layer for new pipes. Some fittings use the closest one that they can be on instead.

	var/decl/dispenser_fitting/fitting
	var/fitting_dir = NORTH

	var/obj/item/wrench/internal_wrench // Used on fittings, so that they're fastened in the same way as with any other wrench.

	var/static/list/mode_names = list(
		"Build" = RPD_MODE_BUILD,
		"Wrench" = RPD_MODE_WRENCH,
		"Destroy" = RPD_MODE_DESTROY,
		"Paint" = RPD_MODE_PAINT
	)

/obj/item/rpd/New()
	. = ..()
	internal_wrench = new /obj/item/wrench(src)
	fitting = GET_DECL_INSTANCE(/decl/pipe_fitting/simple)

/obj/item/rpd/Destroy()
	QDEL_NULL(internal_wrench)
	return ..()

/obj/item/rpd/get_examine_text()
	. = ..()
	. += SPAN_INFO("It is set to build: <em>[fitting.get_menu_fitting().dispenser_name]</em> ([fitting.dispenser_category]).")

/obj/item/rpd/attack_self(mob/user)
	ui_interact(user)

/obj/item/rpd/afterattack(atom/target, mob/user, proximity)
	if(!proximity || !can_use_on(target))
		return

	add_fingerprint(user)
	if(is_loose_fitting(target))
		if(modes & RPD_MODE_DESTROY)
			playsound(src, 'sound/items/Deconstruct.ogg', 50, 1)
			qdel(target)
			return
		if((modes & RPD_MODE_WRENCH) && !(modes & RPD_MODE_BUILD))
			target.attack_tool(internal_wrench, user)
			return

	if((modes & RPD_MODE_PAINT) && istype(target, /obj/machinery/atmospherics/pipe))
		var/obj/machinery/atmospherics/pipe/pipe = target
		if(pipe.paint(colour, user))
			return

	if(modes & RPD_MODE_BUILD)
		build_fitting(GET_TURF(target), user)
	else if((modes & RPD_MODE_WRENCH) && istype(target, /obj/machinery/atmospherics))
		target.attack_tool(internal_wrench, user)

// Returns TRUE if the provided thing is something that we could do a job on, or build a fitting underneath.
/obj/item/rpd/proc/can_use_on(atom/target)
	if(isturf(target))
		return TRUE
	if(!isturf(target.loc))
		return FALSE

	var/static/list/usable_types = list(
		/obj/machinery/atmospherics, /obj/structure/disposalpipe,
		/obj/structure/lattice, /obj/structure/girder, /obj/structure/window, /obj/structure/grille
	)
	return is_loose_fitting(target) || is_type_in_list(target, usable_types)

/obj/item/rpd/proc/is_loose_fitting(atom/target)
	var/static/list/loose_types = list(/obj/item/pipe, /obj/item/pipe_meter, /obj/structure/disposalconstruct)
	return is_type_in_list(target, loose_types)

/*
 * build_fitting()
 * Places the selected fitting on the provided turf after a short delay, then fastens it if we're set to.
 */
/obj/item/rpd/proc/build_fitting(turf/location, mob/user)
	// These are kept in case the settings are changed before we've finished.
	var/decl/dispenser_fitting/new_fitting = fitting
	var/new_dir = fitting_dir
	var/new_colour = colour
	var/new_layer = pipe_layer
	if(!new_fitting.can_place_at(location, user))
		return

	playsound(src, 'sound/machines/click.ogg', 50, 1)
	if(!do_after(user, user.start_work(build_delay), location) || GC_DESTROYED(src))
		return
	if(!new_fitting.can_place_at(location, user))
		return

	playsound(src, 'sound/items/Deconstruct.ogg', 50, 1)
	var/obj/built = new_fitting.dispense(location, new_dir, GLOBL.pipe_colours[new_colour], new_layer)
	built.add_fingerprint(user)

	if(modes & RPD_MODE_WRENCH)
		built.attack_tool(internal_wrench, user)

/*
 * Window
 */
/obj/item/rpd/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null)
	var/is_disposal = istype(fitting, /decl/disposal_fitting)
	var/list/mode_data = list()
	for(var/mode_name, mode_flag in mode_names)
		mode_data += list(alist("name" = mode_name, "selected" = !!(modes & mode_flag)))

	var/alist/data = alist(
		"modes" = mode_data,
		"is_disposal" = is_disposal,
		"categories" = get_category_data(is_disposal ? /decl/disposal_fitting : /decl/pipe_fitting),
		"directions" = get_direction_data(),
		"colours" = is_disposal ? null : get_colour_data(),
		"layers" = is_disposal ? null : get_layer_data()
	)

	ui = global.PCnanoui.try_update_ui(user, src, ui_key, ui, data)
	if(isnull(ui))
		ui = new /datum/nanoui(user, src, ui_key, "rapid_pipe_dispenser.tmpl", "Rapid Pipe Dispenser", 560, 700)
		ui.add_stylesheet("fabrication.css")
		ui.add_stylesheet("rapid_pipe_dispenser.css")
		ui.set_initial_data(data)
		ui.open()

// Returns the data for every category of the provided type of fittings, with the fittings that are in each.
/obj/item/rpd/proc/get_category_data(base_type)
	RETURN_TYPE(/list)

	var/decl/dispenser_fitting/selected_fitting = fitting.get_menu_fitting()
	var/list/fittings_by_category = list()
	for_no_type_check(var/decl/dispenser_fitting/entry, get_ordered_decls(base_type, "dispenser_order"))
		LAZYADD(fittings_by_category[entry.dispenser_category], list(alist(
			"name" = entry.dispenser_name,
			"type" = "[entry.type]",
			"icon" = entry.get_ui_icon(),
			"selected" = entry == selected_fitting
		)))

	. = list()
	for(var/category in fittings_by_category)
		. += list(alist("name" = category, "fittings" = fittings_by_category[category]))

// Returns the data for each way that the selected fitting can face, including flipped versions of it.
/obj/item/rpd/proc/get_direction_data()
	RETURN_TYPE(/list)

	. = list()
	for_no_type_check(var/decl/dispenser_fitting/version, fitting.get_versions())
		for(var/direction in version.get_allowed_dirs())
			. += list(alist(
				"type" = "[version.type]",
				"dir" = direction,
				"icon" = version.get_ui_icon(direction),
				"selected" = version == fitting && direction == fitting_dir
			))

/obj/item/rpd/proc/get_colour_data()
	RETURN_TYPE(/list)

	. = list()
	for(var/colour_name in GLOBL.pipe_colours)
		. += list(alist("name" = colour_name, "hex" = GLOBL.pipe_colours[colour_name] || "#808080", "selected" = colour == colour_name))

/obj/item/rpd/proc/get_layer_data()
	RETURN_TYPE(/list)

	. = list()
	var/selected_layer = fitting.get_allowed_pipe_layer(pipe_layer)
	for(var/i in PIPE_LAYER_MIN to PIPE_LAYER_MAX)
		. += list(alist("number" = i, "allowed" = fitting.get_allowed_pipe_layer(i) == i, "selected" = i == selected_layer))

/obj/item/rpd/can_handle_topic(mob/user)
	. = ..()
	if(!.)
		return
	if(!user.is_free_to_act() || loc != user)
		return FALSE

/obj/item/rpd/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	add_fingerprint(user)
	if(topic.has("toggle_mode"))
		var/mode_flag = mode_names[topic.get_str("toggle_mode")]
		if(isnotnull(mode_flag))
			modes ^= mode_flag

	else if(topic.has("colour"))
		var/colour_name = topic.get_str("colour")
		if(colour_name in GLOBL.pipe_colours)
			colour = colour_name

	else if(topic.has("layer"))
		var/new_layer = round(topic.get_num("layer"))
		if(new_layer in PIPE_LAYER_MIN to PIPE_LAYER_MAX)
			pipe_layer = new_layer

	else if(topic.has("disposal"))
		var/is_disposal = topic.get_num("disposal")
		if(is_disposal != istype(fitting, /decl/disposal_fitting))
			set_fitting(is_disposal ? /decl/disposal_fitting/pipe/straight : /decl/pipe_fitting/simple)

	else if(topic.has("dir"))
		var/new_type = topic.get_path("type")
		var/new_dir = topic.get_num("dir")
		for_no_type_check(var/decl/dispenser_fitting/version, fitting.get_versions()) // The window could be out of date.
			if(version.type == new_type && (new_dir in version.get_allowed_dirs()))
				fitting = version
				fitting_dir = new_dir
				break

	else if(topic.has("type"))
		set_fitting(topic.get_path("type"))

	playsound(src, 'sound/effects/pop.ogg', 50, 0)

// Selects a fitting from the menu, which keeps facing the same way if it can.
/obj/item/rpd/proc/set_fitting(fitting_type)
	var/decl/dispenser_fitting/new_fitting = get_dispenser_fitting(fitting_type)
	if(isnull(new_fitting))
		return

	fitting = new_fitting
	fitting_dir = fitting.get_allowed_dir(fitting_dir)
	var/list/allowed_dirs = fitting.get_allowed_dirs()
	if(!(fitting_dir in allowed_dirs)) // Bent pipes face diagonally, but nothing else can.
		fitting_dir = allowed_dirs[1]

#undef RPD_MODE_BUILD
#undef RPD_MODE_WRENCH
#undef RPD_MODE_DESTROY
#undef RPD_MODE_PAINT