/turf/closed/wall/reinforced
	name = "reinforced plasteel wall"
	desc = "A huge chunk of reinforced plasteel used to separate rooms."
	icon = 'icons/turf/walls/reinforced.dmi'
	icon_state = "plasteel0"

	explosion_resistance = 25

	material = /decl/material/plasteel

	damage_cap = 1000

	max_temperature = 6000

	var/d_state = 0

/turf/closed/wall/reinforced/dismantle_wall(devastated = FALSE, explode = FALSE)
	if(!devastated)
		playsound(src, 'sound/items/Welder.ogg', 100, 1)
		new /obj/structure/girder/reinforced(src)
		new /obj/item/stack/sheet/plasteel(src)
	else
		new /obj/item/stack/sheet/steel(src)
		new /obj/item/stack/sheet/steel(src)
		new /obj/item/stack/sheet/plasteel(src)

	for(var/obj/O in contents) //Eject contents!
		if(istype(O, /obj/structure/sign/poster))
			var/obj/structure/sign/poster/P = O
			P.roll_and_drop(src)
		else
			O.forceMove(src)

	change_turf(/turf/open/floor/plating/metal)

/turf/closed/wall/reinforced/attack_hand(mob/user)
	if(user.has_mutation(MUTATION_HULK))
		if(prob(10) || rotting)
			to_chat(user, SPAN_INFO("You smash through the wall."))
			user.say(pick(";RAAAAAAAARGH!", ";HNNNNNNNNNGGGGGGH!", ";GWAAAAAAAARRRHHH!", "NNNNNNNNGGGGGGGGHH!", ";AAAAAAARRRGH!"))
			dismantle_wall(1)
			return
		else
			to_chat(user, SPAN_INFO("You punch the wall."))
			return

	if(rotting)
		to_chat(user, SPAN_INFO("This wall feels rather unstable."))
		return

	to_chat(user, SPAN_INFO("You push the wall but nothing happens!"))
	playsound(src, 'sound/weapons/melee/genhit.ogg', 25, 1)
	add_fingerprint(user)

/turf/closed/wall/reinforced/attack_tool(obj/item/tool, mob/user)
	if(!can_work_on(user, TRUE) || rotting && (!is_sharp(tool) && tool.force >= 10 || tool.force >= 20))
		return ..()

	//DECONSTRUCTION
	switch(d_state)
		if(0)
			if(iswirecutter(tool))
				var/decl/tool/wirecutters/wirecutters = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(wirecutters.do_job(tool, user, src, volume = 100) && istype(src, /turf/closed/wall/reinforced) && d_state == 0)
					d_state = 1
					icon_state = "r_wall-1"
					new /obj/item/stack/rods(src)
					to_chat(user, SPAN_NOTICE("You cut the outer grille."))
				return TRUE

		if(1)
			if(isscrewdriver(tool))
				var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(screwdriver.do_job(tool, user, src, 4 SECONDS, SPAN_NOTICE("You begin removing the support lines."), volume = 100) && istype(src, /turf/closed/wall/reinforced) && d_state == 1)
					d_state = 2
					icon_state = "r_wall-2"
					to_chat(user, SPAN_NOTICE("You remove the support lines."))
				return TRUE

		if(3)
			if(iscrowbar(tool))
				var/decl/tool/crowbar/crowbar = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(crowbar.do_job(tool, user, src, 10 SECONDS, SPAN_NOTICE("You struggle to pry off the cover."), volume = 100) && istype(src, /turf/closed/wall/reinforced) && d_state == 3)
					d_state = 4
					icon_state = "r_wall-4"
					to_chat(user, SPAN_NOTICE("You pry off the cover."))
				return TRUE

		if(4)
			if(iswrench(tool))
				var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(wrench.do_job(tool, user, src, 4 SECONDS, SPAN_NOTICE("You start loosening the anchoring bolts which secure the support rods to their frame."), volume = 100) && istype(src, /turf/closed/wall/reinforced) && d_state == 4)
					d_state = 5
					icon_state = "r_wall-5"
					to_chat(user, SPAN_NOTICE("You remove the bolts anchoring the support rods."))
				return TRUE

		if(6)
			if(iscrowbar(tool))
				var/decl/tool/crowbar/crowbar = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(crowbar.do_job(tool, user, src, 10 SECONDS, SPAN_NOTICE("You struggle to pry off the outer sheath."), volume = 100) && istype(src, /turf/closed/wall/reinforced) && d_state == 6)
					to_chat(user, SPAN_NOTICE("You pry off the outer sheath."))
					dismantle_wall()
				return TRUE

	return ..()

/turf/closed/wall/reinforced/crumble()
	dismantle_wall()

/turf/closed/wall/reinforced/weld(obj/item/tool, mob/user)
	var/decl/tool/welder/welder = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	if(damage)
		if(welder.do_job(tool, user, src, max(5, damage / 5), SPAN_NOTICE("You start repairing the damage to [src]."), volume = 100))
			to_chat(user, SPAN_NOTICE("You finish repairing the damage to [src]."))
			take_damage(-damage)
		return TRUE

	switch(d_state)
		if(2)
			if(welder.do_job(tool, user, src, 6 SECONDS, SPAN_NOTICE("You begin slicing through the metal cover."), volume = 100) && istype(src, /turf/closed/wall/reinforced) && d_state == 2)
				remove_cover(user)
			return TRUE
		if(5)
			if(welder.do_job(tool, user, src, 10 SECONDS, SPAN_NOTICE("You begin slicing through the support rods."), volume = 100) && istype(src, /turf/closed/wall/reinforced) && d_state == 5)
				remove_support_rods(user)
			return TRUE
	return FALSE

/turf/closed/wall/reinforced/cut_through(obj/item/I, mob/user)
	if(istype(I, /obj/item/melee/energy/blade))
		to_chat(user, SPAN_NOTICE("This wall is too thick to slice through. You will need to find a different path."))
		return TRUE

	if(istype(I, /obj/item/pickaxe/plasmacutter) && (d_state == 2 || d_state == 5))
		var/state = d_state
		to_chat(user, SPAN_NOTICE(state == 2 ? "You begin slicing through the metal cover." : "You begin slicing through the support rods."))
		playsound(src, 'sound/items/Welder.ogg', 100, 1)
		if(do_after(user, state == 2 ? 4 SECONDS : 7 SECONDS, src, bar_over_user = TRUE) && istype(src, /turf/closed/wall/reinforced) && d_state == state)
			if(state == 2)
				remove_cover(user)
			else
				remove_support_rods(user)
		return TRUE

	//DRILLING
	if(istype(I, /obj/item/pickaxe/drill/diamond))
		to_chat(user, SPAN_NOTICE("You begin to drill though the wall."))
		if(do_after(user, 20 SECONDS, src, bar_over_user = TRUE) && istype(src, /turf/closed/wall/reinforced))
			to_chat(user, SPAN_NOTICE("Your drill tears though the last of the reinforced plating."))
			dismantle_wall()
		return TRUE

	return FALSE

/turf/closed/wall/reinforced/use_other_item(obj/item/I, mob/user)
	//REPAIRING (replacing the outer grille for cosmetic damage)
	if(d_state == 1 && istype(I, /obj/item/stack/rods))
		var/obj/item/stack/rods/rods = I
		if(rods.use(1))
			d_state = 0
			icon_state = "r_wall"
			relativewall_neighbours()	//call smoothwall stuff
			to_chat(user, SPAN_NOTICE("You replace the outer grille."))
		return TRUE

	//REPAIRING
	if(istype(I, /obj/item/stack/sheet/steel) && d_state)
		var/obj/item/stack/sheet/steel/MS = I
		to_chat(user, SPAN_NOTICE("You begin patching-up the wall with \a [MS]."))
		//time taken to repair is proportional to the damage!
		if(do_after(user, max(20 * d_state, 100), src, bar_over_user = TRUE) && istype(src, /turf/closed/wall/reinforced) && d_state && MS.use(1))
			d_state = 0
			icon_state = "r_wall"
			relativewall_neighbours()	//call smoothwall stuff
			to_chat(user, SPAN_NOTICE("You repair the last of the damage."))
		return TRUE

	//Finally, CHECKING FOR FALSE WALLS if it isn't damaged
	if(!d_state)
		return ..()
	return FALSE

/turf/closed/wall/reinforced/proc/remove_cover(mob/user)
	d_state = 3
	icon_state = "r_wall-3"
	to_chat(user, SPAN_NOTICE("You press firmly on the cover, dislodging it."))

/turf/closed/wall/reinforced/proc/remove_support_rods(mob/user)
	d_state = 6
	icon_state = "r_wall-6"
	new /obj/item/stack/rods(src)
	to_chat(user, SPAN_NOTICE("The support rods drop out as you cut them loose from the frame."))

// These replace the old /turf/unsimulated/wall, they're immune to basically everything.
/turf/closed/wall/reinforced/riveted
	name = "riveted reinforced wall"
	icon_state = "riveted"

	damage_cap = INFINITY
	max_temperature = INFINITY
	explosion_resistance = INFINITY

/turf/closed/wall/reinforced/riveted/attack_hand(mob/user)
	return

// Nothing can be done to these.
/turf/closed/wall/reinforced/riveted/can_work_on(mob/user, silent = FALSE)
	return FALSE