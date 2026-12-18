/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<KAMIKAZE: SPIDER MIRAGE>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
*/

/*Appear behind a randomly chosen mob while a few decoy teleports appear.
This is so anime it hurts. But that's the point.*/
/obj/item/clothing/suit/space/ninja/proc/ninjamirage()
	set name = "Spider Mirage"
	set desc = "Utilizes the internal VOID-shift device to create decoys and teleport behind a random target."
	set category = "Ninja Ability"
	set popup_menu = 0

	if(!ninjacost())	//Simply checks for stat.
		var/mob/living/carbon/human/U = affecting
		var/list/targets = list()
		for(var/mob/living/M in oview(6))
			if(M.stat)
				continue	//Doesn't target corpses or paralyzed people.
			targets.Add(M)
		if(length(targets))
			var/mob/living/target = pick(targets)
			var/locx
			var/locy
			var/turf/mobloc = GET_TURF(target)
			var/safety = 0
			switch(target.dir)
				if(NORTH)
					locx = mobloc.x
					locy = (mobloc.y - 1)
					if(locy < 1)
						safety = 1
				if(SOUTH)
					locx = mobloc.x
					locy = (mobloc.y + 1)
					if(locy > world.maxy)
						safety = 1
				if(EAST)
					locy = mobloc.y
					locx = (mobloc.x - 1)
					if(locx < 1)
						safety = 1
				if(WEST)
					locy = mobloc.y
					locx = (mobloc.x + 1)
					if(locx > world.maxx)
						safety = 1
				else
					safety = 1
			if(!safety && isturf(mobloc))
				U.say("Kumo no Shinkiro!")
				var/turf/picked = locate(locx, locy, mobloc.z)
				spawn(0)
					playsound(U.loc, "sparks", 50, 1)
					anim(mobloc, U, 'icons/mob/mob.dmi', , "phaseout", , U.dir)

				spawn(0)
					var/limit = 4
					for(var/turf/T in oview(5))
						if(prob(20))
							spawn(0)
								anim(T, U, 'icons/mob/mob.dmi', , "phasein", , U.dir)
							limit--
						if(limit <= 0)
							break

				handle_teleport_grab(picked, U)
				U.forceMove(picked)
				U.set_dir(target.dir)

				spawn(0)
					spark_system.start()
					playsound(U.loc, 'sound/effects/phasein.ogg', 25, 1)
					playsound(U.loc, "sparks", 50, 1)
					anim(U.loc,U,'icons/mob/mob.dmi',,"phasein",,U.dir)
				COOLDOWN_START(src, suit_cooldown, 1 SECOND)
			else
				to_chat(U, SPAN_WARNING("The VOID-shift device is malfunctioning, <B>teleportation failed</B>."))
		else
			to_chat(U, SPAN_WARNING("There are no targets in view."))
	return