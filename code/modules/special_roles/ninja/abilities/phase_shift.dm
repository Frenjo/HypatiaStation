/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<PHASE SHIFT>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
*/

//Right click to teleport somewhere, almost exactly like admin jump to turf.
/obj/item/clothing/suit/space/ninja/proc/ninjashift(turf/T in oview())
	set name = "Phase Shift (400E)"
	set desc = "Utilizes the internal VOID-shift device to rapidly transit to a destination in view."
	set category = null	//So it does not show up on the panel but can still be right-clicked.
	set src = usr.contents	//Fixes verbs not attaching properly for objects. Praise the DM reference guide!

	var/C = 40
	if(!ninjacost(C, NINJA_COST_CANCEL_STEALTH))
		var/mob/living/carbon/human/U = affecting
		var/turf/mobloc = GET_TURF(U)	//To make sure that certain things work properly below.
		if(!T.density && isturf(mobloc))
			spawn(0)
				playsound(U.loc, 'sound/effects/sparks/sparks4.ogg', 50, 1)
				anim(mobloc, src, 'icons/mob/mob.dmi', , "phaseout", , U.dir)

			cell.use(C * 10)
			handle_teleport_grab(T, U)
			U.forceMove(T)

			spawn(0)
				spark_system.start()
				playsound(U.loc, 'sound/effects/phasein.ogg', 25, 1)
				playsound(U.loc, 'sound/effects/sparks/sparks2.ogg', 50, 1)
				anim(U.loc, U, 'icons/mob/mob.dmi', , "phasein", , U.dir)
		else
			to_chat(U, SPAN_WARNING("You cannot teleport into solid walls or from solid matter."))
	return