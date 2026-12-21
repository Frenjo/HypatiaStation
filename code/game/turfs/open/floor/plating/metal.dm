/*
 * Metal Plating
 */
/turf/open/floor/plating/metal
	name = "metal plating"

	icon_state = "plating"

/turf/open/floor/plating/metal/attack_tool(obj/item/tool, mob/user)
	if(iswelder(tool))
		if(!broken && !burnt)
			return TRUE
		var/decl/tool/welder/welder = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(welder.do_job(tool, user, src, message = SPAN_WARNING("You fix some dents on the broken plating."), volume = 80))
			icon_state = "plating"
			burnt = 0
			broken = 0
		return TRUE

	return ..()

/turf/open/floor/plating/metal/break_tile()
	. = ..()
	if(.)
		icon_state = "platingdmg[pick(1, 2, 3)]"

/turf/open/floor/plating/metal/burn_tile()
	. = ..()
	if(.)
		icon_state = "panelscorched"

// Airless
/turf/open/floor/plating/metal/airless
	name = "airless metal plating"
	initial_gases = null
	temperature = TCMB

/turf/open/floor/plating/metal/airless/initialise()
	. = ..()
	name = "metal plating"

/*
 * Asteroid Plating
 *
 * Basically the default metal plating sprite but with asteroid-esque and stuff on it.
 */
/turf/open/floor/plating/metal/asteroid
	name = "dust-covered metal plating"
	icon_state = "asteroidplating"
	icon_plating = "asteroidplating"

// Airless
/turf/open/floor/plating/metal/asteroid/airless
	name = "airless dust-covered metal plating"
	initial_gases = null
	temperature = TCMB

/turf/open/floor/plating/metal/asteroid/airless/initialise()
	. = ..()
	name = "dust-covered metal plating"

/*
 * Shuttle Plating
 */
/turf/open/floor/plating/metal/shuttle
	name = "shuttle plating"

	explosion_resistance = 1

// Airless
/turf/open/floor/plating/metal/shuttle/airless
	name = "airless shuttle plating"
	initial_gases = null
	temperature = TCMB

	explosion_resistance = 1

/turf/open/floor/plating/metal/shuttle/airless/initialise()
	. = ..()
	name = "shuttle plating"