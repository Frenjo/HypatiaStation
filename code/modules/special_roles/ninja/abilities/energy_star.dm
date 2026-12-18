/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<ENERGY STAR>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
*/

/*Shoots ninja stars at random people.
This could be a lot better but I'm too tired atm.*/
/obj/item/clothing/suit/space/ninja/proc/ninjastar()
	set name = "Energy Star (800E)"
	set desc = "Launches an energy star at a random living target."
	set category = "Ninja Ability"
	set popup_menu = 0

	var/C = 80
	if(!ninjacost(C, NINJA_COST_CANCEL_STEALTH))
		var/mob/living/carbon/human/U = affecting
		var/list/targets = list()	//So yo can shoot while yo throw dawg
		for(var/mob/living/M in oview(loc))
			if(M.stat)
				continue //Doesn't target corpses or paralyzed persons.
			targets.Add(M)
		if(length(targets))
			var/mob/living/target = pick(targets)	//The point here is to pick a random, living mob in oview to shoot stuff at.
			var/turf/curloc = U.loc
			var/atom/targloc = GET_TURF(target)
			if(!isturf(targloc) || isnull(curloc))
				return
			if(targloc == curloc)
				return
			var/obj/projectile/energy/dart/A = new /obj/projectile/energy/dart(U.loc)
			A.current = curloc
			A.yo = targloc.y - curloc.y
			A.xo = targloc.x - curloc.x
			cell.use(C * 10)
			A.process()
		else
			to_chat(U, SPAN_WARNING("There are no targets in view."))
	return