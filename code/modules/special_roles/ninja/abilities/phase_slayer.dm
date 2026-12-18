/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<KAMIKAZE: PHASE SLAYER>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
*/

//Allows to gib up to five squares in a straight line. Seriously.
/obj/item/clothing/suit/space/ninja/proc/ninjaslayer()
	set name = "Phase Slayer"
	set desc = "Utilizes the internal VOID-shift device to mutilate creatures in a straight line."
	set category = "Ninja Ability"
	set popup_menu = 0

	if(!ninjacost())
		var/mob/living/carbon/human/U = affecting
		var/turf/destination = get_teleport_loc(U.loc, U, 5)
		var/turf/mobloc = GET_TURF(U)	//To make sure that certain things work properly below.
		if(destination && isturf(mobloc))
			U.say("Ai Satsugai!")
			spawn(0)
				playsound(U.loc, "sparks", 50, 1)
				anim(mobloc, U, 'icons/mob/mob.dmi', , "phaseout", , U.dir)

			spawn(0)
				for(var/turf/T in getline(mobloc, destination))
					spawn(0)
						T.kill_creatures(U)
					if(T == mobloc||T == destination)
						continue
					spawn(0)
						anim(T, U, 'icons/mob/mob.dmi', , "phasein", , U.dir)

			handle_teleport_grab(destination, U)
			U.forceMove(destination)

			spawn(0)
				spark_system.start()
				playsound(U.loc, 'sound/effects/phasein.ogg', 25, 1)
				playsound(U.loc, "sparks", 50, 1)
				anim(U.loc, U, 'icons/mob/mob.dmi', , "phasein", , U.dir)
			COOLDOWN_START(src, suit_cooldown, 1 SECOND)
		else
			to_chat(U, SPAN_WARNING("The VOID-shift device is malfunctioning, <B>teleportation failed</B>."))
	return