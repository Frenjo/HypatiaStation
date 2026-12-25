/obj/effect/mine
	name = "Mine"
	desc = "I Better stay away from that thing."
	density = TRUE
	anchored = TRUE
	layer = 3
	icon = 'icons/obj/weapons/weapons.dmi'
	icon_state = "uglymine"

	var/triggerproc = "explode" //name of the proc thats called when the mine is triggered
	var/triggered = FALSE

/obj/effect/mine/initialise()
	. = ..()
	icon_state = "uglyminearmed"

/obj/effect/mine/Crossed(atom/movable/AM)
	Bumped(AM)

/obj/effect/mine/Bumped(atom/movable/AM)
	if(triggered)
		return

	if(ishuman(AM) || isprimitive(AM))
		visible_message(SPAN_WARNING("[AM] triggers [icon2html(src, viewers(src))] \the [src]!"))
		triggered = TRUE
		call(src, triggerproc)(AM)

/obj/effect/mine/proc/triggerrad(mob/living/victim)
	make_sparks(3, TRUE, src)
	victim.radiation += 50
	randmutb(victim)
	domutcheck(victim, null)
	QDEL_IN(src, 0)

/obj/effect/mine/proc/triggerstun(obj)
	if(ismob(obj))
		var/mob/M = obj
		M.Stun(30)
	make_sparks(3, TRUE, src)
	QDEL_IN(src, 0)

/obj/effect/mine/proc/triggern2o(obj)
	//example: n2o triggerproc
	//note: im lazy
	for(var/turf/open/floor/target in RANGE_TURFS(src, 1))
		if(!HAS_TURF_FLAGS(target, TURF_FLAG_BLOCKS_AIR))
			target.assume_gas(/decl/xgm_gas/nitrous_oxide, 30)

	QDEL_IN(src, 0)

/obj/effect/mine/proc/triggerplasma(obj)
	for(var/turf/open/floor/target in RANGE_TURFS(src, 1))
		if(!HAS_TURF_FLAGS(target, TURF_FLAG_BLOCKS_AIR))
			target.assume_gas(/decl/xgm_gas/plasma, 30)
			target.hotspot_expose(1000, CELL_VOLUME)

	QDEL_IN(src, 0)

/obj/effect/mine/proc/triggerkick(mob/victim)
	make_sparks(3, TRUE, src)
	qdel(victim.client)
	QDEL_IN(src, 0)

/obj/effect/mine/proc/explode(obj)
	explosion(loc, 0, 1, 2, 3)
	QDEL_IN(src, 0)


/obj/effect/mine/dnascramble
	name = "Radiation Mine"
	icon_state = "uglymine"
	triggerproc = "triggerrad"


/obj/effect/mine/plasma
	name = "Plasma Mine"
	icon_state = "uglymine"
	triggerproc = "triggerplasma"


/obj/effect/mine/kick
	name = "Kick Mine"
	icon_state = "uglymine"
	triggerproc = "triggerkick"


/obj/effect/mine/n2o
	name = "N2O Mine"
	icon_state = "uglymine"
	triggerproc = "triggern2o"


/obj/effect/mine/stun
	name = "Stun Mine"
	icon_state = "uglymine"
	triggerproc = "triggerstun"