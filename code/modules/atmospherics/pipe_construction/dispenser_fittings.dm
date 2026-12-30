/*
 * Dispenser Fittings
 *
 * The shared parent of everything that pipe dispensers can make, see pipe_fittings.dm and disposal_fittings.dm.
 */
/decl/dispenser_fitting
	// Where the fitting goes in a dispenser's menu. Any without an order aren't in the menu.
	var/dispenser_order = null
	var/dispenser_name = null
	var/dispenser_category = null
	var/dispenser_dir = NORTH
	var/dispenser_delay = 1 SECOND // How long a dispenser machine has to wait after making one of these.

	// The pipe layers that this can be on.
	var/min_pipe_layer = PIPE_LAYER_DEFAULT
	var/max_pipe_layer = PIPE_LAYER_DEFAULT

// Creates and returns the unfastened version of this fitting, as if it came from a dispenser.
/decl/dispenser_fitting/proc/dispense(atom/location, dir = dispenser_dir, colour = null, pipe_layer = PIPE_LAYER_DEFAULT)
	RETURN_TYPE(/obj)

	CRASH("[type] doesn't override dispense()!")

// Returns TRUE if there's room for this on the provided turf, otherwise tells the user why not.
/decl/dispenser_fitting/proc/can_place_at(turf/location, mob/user)
	if(istype(location, /turf/space/transit) || !(isopenturf(location) || isspace(location)))
		to_chat(user, SPAN_WARNING("There's something in the way."))
		return FALSE
	return TRUE

// Returns the closest direction that this fitting is allowed to face.
/decl/dispenser_fitting/proc/get_allowed_dir(dir)
	return dir

// Returns a list of every direction that this fitting can face.
/decl/dispenser_fitting/proc/get_allowed_dirs()
	RETURN_TYPE(/list)

	. = list()
	for(var/direction in GLOBL.cardinal)
		. |= get_allowed_dir(direction)

// Returns the closest pipe layer that this fitting can be on.
/decl/dispenser_fitting/proc/get_allowed_pipe_layer(pipe_layer)
	return clamp(pipe_layer, min_pipe_layer, max_pipe_layer)

// Returns the fitting whose menu entry covers this one, which is only different for flipped fittings.
/decl/dispenser_fitting/proc/get_menu_fitting()
	RETURN_TYPE(/decl/dispenser_fitting)

	return src

// Returns every version of this fitting that shares its menu entry, with the one from the menu first.
/decl/dispenser_fitting/proc/get_versions()
	RETURN_TYPE(/list/decl/dispenser_fitting)

	return list(src)

// Returns the CSS for showing the unfastened version of this fitting in a window.
/decl/dispenser_fitting/proc/get_ui_icon(dir = dispenser_dir)
	return null

// Returns the provided type of fitting, or null if it isn't one of base_type or isn't in the menu.
/proc/get_dispenser_fitting(fitting_type, base_type = /decl/dispenser_fitting)
	RETURN_TYPE(/decl/dispenser_fitting)

	if(!ispath(fitting_type, base_type))
		return null
	var/decl/dispenser_fitting/fitting = GET_DECL_INSTANCE(fitting_type)
	return isnull(fitting?.dispenser_order) ? null : fitting