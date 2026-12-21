/*
 * Large Crate
 */
/obj/structure/largecrate
	name = "large crate"
	desc = "A hefty wooden crate."
	icon = 'icons/obj/storage/crate.dmi'
	icon_state = "densecrate"
	density = TRUE

/obj/structure/largecrate/attack_hand(mob/user)
	to_chat(user, SPAN_NOTICE("You need a crowbar to pry this open!"))
	return

/obj/structure/largecrate/attack_tool(obj/item/tool, mob/user)
	if(iscrowbar(tool))
		var/decl/tool/crowbar/crowbar = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(crowbar.do_job(
			tool, user, src,
			message = SPAN_NOTICE("You pry open \the [src]."),
			others_message = SPAN_NOTICE("[user] pries \the [src] open."),
			heard_message = SPAN_NOTICE("You hear splitting wood.")
		))
			var/turf/T = GET_TURF(src)
			unpack(T)
			new /obj/item/stack/sheet/wood(T)
			qdel(src)
		return TRUE

	return ..()

/obj/structure/largecrate/attack_by(obj/item/I, mob/user)
	if(..())
		return TRUE

	attack_hand(user)
	return I.would_hit(user)

// Puts whatever is inside this onto the turf when it's opened.
/obj/structure/largecrate/proc/unpack(turf/T)
	for_no_type_check(var/atom/movable/mover, src)
		mover.forceMove(T)

/*
 * Mule Crate
 */
/obj/structure/largecrate/mule
	icon_state = "mulecrate"

/*
 * Lisa Crate
 */
/obj/structure/largecrate/lisa
	icon_state = "lisacrate"

/obj/structure/largecrate/lisa/unpack(turf/T)
	. = ..()
	new /mob/living/simple/corgi/Lisa(T)

/*
 * Cow Crate
 */
/obj/structure/largecrate/cow
	name = "cow crate"
	icon_state = "lisacrate"

/obj/structure/largecrate/cow/unpack(turf/T)
	. = ..()
	new /mob/living/simple/cow(T)

/*
 * Goat Crate
 */
/obj/structure/largecrate/goat
	name = "goat crate"
	icon_state = "lisacrate"

/obj/structure/largecrate/goat/unpack(turf/T)
	. = ..()
	new /mob/living/simple/hostile/retaliate/goat(T)

/*
 * Chicken Crate
 */
/obj/structure/largecrate/chick
	name = "chicken crate"
	icon_state = "lisacrate"

/obj/structure/largecrate/chick/unpack(turf/T)
	. = ..()
	for(var/i in 1 to rand(4, 6))
		new /mob/living/simple/chick(T)

/*
 * Hoverpod Crate
 */
// Ported hoverpod from NSS Eternal. -Frenjo
/obj/structure/largecrate/hoverpod
	name = "\improper HoverPod assembly crate"
	desc = "It comes in a box for the fabricator's sake. Where does the wood come from? ... And why is it lighter?"
	icon_state = "mulecrate"

/obj/structure/largecrate/hoverpod/unpack(turf/T)
	. = ..()
	var/obj/item/mecha_equipment/ME
	var/obj/mecha/working/hoverpod/H = new /obj/mecha/working/hoverpod(T)

	ME = new /obj/item/mecha_equipment/tool/hydraulic_clamp
	ME.attach(H)
	ME = new /obj/item/mecha_equipment/passenger
	ME.attach(H)