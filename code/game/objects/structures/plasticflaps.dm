// Moved from /code/game/machinery/computer/supply.dm
/obj/structure/plasticflaps //HOW DO YOU CALL THOSE THINGS ANYWAY
	name = "plastic flaps"
	desc = "I definitely cant get past those. No way."
	icon = 'icons/obj/stationobjs.dmi' //Change this.
	icon_state = "plasticflaps"
	density = FALSE
	anchored = TRUE
	layer = 4
	explosion_resistance = 5

	light_color = "#b88b2e"

/obj/structure/plasticflaps/CanPass(atom/movable/mover, turf/T)
	if(istype(mover) && HAS_PASS_FLAGS(mover, PASS_FLAG_GLASS))
		return prob(60)

	var/obj/structure/stool/bed/B = mover
	if(istype(mover, /obj/structure/stool/bed) && B.buckled_mob)//if it's a bed/chair and someone is buckled, it will not pass
		return FALSE

	else if(isliving(mover)) // You Shall Not Pass!
		var/mob/living/M = mover
		if(!M.lying && !M.is_lesser_form() && !isslime(M) && !ismouse(M) && !isdrone(M))  //If your not laying down, or a small creature, no pass.
			return FALSE
	return ..()

/obj/structure/plasticflaps/ex_act(severity)
	switch(severity)
		if(EX_ACT_DEVASTATING)
			qdel(src)
		if(EX_ACT_HEAVY)
			if(prob(50))
				qdel(src)
		if(EX_ACT_LIGHT)
			if(prob(5))
				qdel(src)

/obj/structure/plasticflaps/mining //A specific type for mining that doesn't allow airflow because of them damn crates
	name = "airtight plastic flaps"
	desc = "Heavy duty, airtight, plastic flaps."

/obj/structure/plasticflaps/mining/New() //set the turf below the flaps to block air
	. = ..()
	var/turf/T = GET_TURF(src)
	if(isnotnull(T))
		SET_TURF_FLAGS(T, TURF_FLAG_BLOCKS_AIR)

/obj/structure/plasticflaps/mining/Destroy() //lazy hack to set the turf to allow air to pass if it's a simulated floor
	var/turf/T = GET_TURF(src)
	if(isnotnull(T))
		if(isfloorturf(T))
			UNSET_TURF_FLAGS(T, TURF_FLAG_BLOCKS_AIR)
	return ..()

// Cold room flaps are drawn in front of anything that's going through them, and are hidden behind any airlock on the same tile while it's closed.
/obj/structure/plasticflaps/mining/cold_room
	name = "cold room plastic flaps"
	desc = "Heavy duty, airtight, plastic flaps that keep the cold in and the warmth out."
	layer = MOB_LAYER + 0.1

/obj/structure/plasticflaps/mining/cold_room/initialise()
	. = ..()
	for(var/obj/machinery/door/airlock/door in loc)
		door.closed_layer = layer + 0.1
		if(door.density)
			door.layer = door.closed_layer

// These are light enough to walk through while still keeping the air in.
/obj/structure/plasticflaps/mining/cold_room/walkthrough
	desc = "Light, airtight, plastic flaps that keep the cold in and the warmth out."

/obj/structure/plasticflaps/mining/cold_room/walkthrough/CanPass(atom/movable/mover, turf/T)
	return TRUE