/*
 * Reinforced ("Engine")
 */
/turf/open/floor/reinforced
	name = "reinforced floor"
	icon_state = "engine"
	thermal_conductivity = 0.025
	heat_capacity = 325000

/turf/open/floor/reinforced/attack_tool(obj/item/tool, mob/user)
	if(iswrench(tool))
		var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		// Somebody else might have finished this in the meantime, and turfs stay the same reference when they change type.
		if(wrench.do_job(
			tool, user, src, 3 SECONDS,
			message = SPAN_NOTICE("You start to unwrench the rods from \the [src]..."),
			others_message = SPAN_NOTICE("[user] starts to unwrench the rods from \the [src]..."),
			heard_message = SPAN_INFO("You hear a ratchet."),
			volume = 80
		) && istype(src, /turf/open/floor/reinforced))
			user.visible_message(
				SPAN_NOTICE("[user] unwrenches the rods from \the [src]."),
				SPAN_NOTICE("You unwrench the rods from \the [src]."),
				SPAN_INFO("You hear a ratchet.")
			)
			new /obj/item/stack/rods(src, 2)
			make_floor(/turf/open/floor/plating/metal)
		return TRUE

	if(iscrowbar(tool))
		return TRUE
	return ..()

/turf/open/floor/reinforced/break_tile()
	SHOULD_CALL_PARENT(FALSE)

	return FALSE

/turf/open/floor/reinforced/burn_tile()
	SHOULD_CALL_PARENT(FALSE)

	return FALSE

/turf/open/floor/reinforced/make_plating()
	return

/turf/open/floor/reinforced/attack_hand(mob/user)
	if(!user.canmove || user.restrained() || !user.pulling)
		return
	if(user.pulling.anchored)
		return
	if(user.pulling.loc != user.loc && get_dist(user, user.pulling) > 1)
		return

	if(ismob(user.pulling))
		var/mob/M = user.pulling
		var/atom/movable/t = M.pulling
		M.stop_pulling()
		step(user.pulling, get_dir(user.pulling.loc, src))
		M.start_pulling(t)
	else
		step(user.pulling, get_dir(user.pulling.loc, src))

/turf/open/floor/reinforced/ex_act(severity)
	switch(severity)
		if(EX_ACT_DEVASTATING)
			ChangeTurf(/turf/space)
			qdel(src)
		if(EX_ACT_HEAVY)
			if(prob(50))
				ChangeTurf(/turf/space)
				qdel(src)

/turf/open/floor/reinforced/blob_act()
	if(prob(25))
		ChangeTurf(/turf/space)
		qdel(src)

/turf/open/floor/reinforced/cult
	name = "engraved floor"
	icon_state = "cult"

// ATMOSPHERICS TANK FLOORS
// Added these for the atmos tanks. -Frenjo
// Vacuum
/turf/open/floor/reinforced/vacuum
	name = "vacuum floor"
	icon_state = "engine"
	initial_gases = null
	temperature = TCMB

// Oxygen
/turf/open/floor/reinforced/oxygen
	name = "o2 floor"
	initial_gases = list(/decl/xgm_gas/oxygen = 100000)

// Nitrogen
/turf/open/floor/reinforced/nitrogen
	name = "n2 floor"
	initial_gases = list(/decl/xgm_gas/nitrogen = 100000)

// Air
/turf/open/floor/reinforced/air
	name = "air floor"
	initial_gases = list(/decl/xgm_gas/oxygen = 2644, /decl/xgm_gas/nitrogen = 10580)

// Hydrogen
/turf/open/floor/reinforced/hydrogen
	name = "h2 floor"
	initial_gases = list(/decl/xgm_gas/hydrogen = 70000)

// Carbon Dioxide
/turf/open/floor/reinforced/co2
	name = "co2 floor"
	initial_gases = list(/decl/xgm_gas/carbon_dioxide = 50000)

// Plasma
/turf/open/floor/reinforced/plasma
	name = "plasma floor"
	initial_gases = list(/decl/xgm_gas/plasma = 70000)

// Oxygen Agent-B
/turf/open/floor/reinforced/oxygen_agent_b
	name = "o2a-b floor"
	initial_gases = list(/decl/xgm_gas/oxygen_agent_b = 2000)

// Nitrous Oxide
/turf/open/floor/reinforced/n2o
	name = "n2o floor"
	initial_gases = list(/decl/xgm_gas/nitrous_oxide = 2000)
// END ATMOSPHERICS TANK FLOORS