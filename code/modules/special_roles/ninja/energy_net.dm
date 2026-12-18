/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<SPACE NINJA NET>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
*/

/*
It will teleport people to a holding facility after a minute. (Check the process() proc to change where teleport goes)
It is possible to destroy the net by the occupant or someone else.
*/

/obj/effect/energy_net
	name = "energy net"
	desc = "It's a net made of green energy."
	icon = 'icons/effects/effects.dmi'
	icon_state = "energynet"

	density = TRUE//Can't pass through.
	opacity = FALSE//Can see through.
	mouse_opacity = TRUE//So you can hit it with stuff.
	anchored = TRUE//Can't drag/grab the trapped mob.

	var/health = 25//How much health it has.
	var/mob/living/affecting = null//Who it is currently affecting, if anyone.
	var/mob/living/master = null//Who shot web. Will let this person know if the net was successful or failed.

/obj/effect/energy_net/Destroy()
	release_captive()
	master = null
	return ..()

// Lets whoever is in the net move again.
/obj/effect/energy_net/proc/release_captive()
	if(isnull(affecting))
		return
	affecting.captured = 0
	affecting.anchored = initial(affecting.anchored)
	affecting.update_canmove()
	affecting = null

/obj/effect/energy_net/proc/healthcheck()
	if(health <= 0)
		density = FALSE
		if(affecting)
			visible_message(
				"[affecting.name] was recovered from the energy net!",
				"You hear a grunt."
			)
			if(isnotnull(master))//As long as they still exist.
				to_chat(master, "\red <b>ERROR</b>: \black unable to initiate transport protocol. Procedure terminated.")
		qdel(src)
	return

/obj/effect/energy_net/process(mob/living/carbon/M)
	var/check = 60 // Seconds before teleportation.
	var/mob_name = affecting.name//Since they will report as null if terminated before teleport.
	//The person can still try and attack the net when inside.
	while(isnotnull(M) && !GC_DESTROYED(src) && check > 0) // While M and net exist, and 60 seconds have not passed.
		check--
		sleep(1 SECOND)
	if(GC_DESTROYED(src)) // The net was broken.
		return

	if(isnull(M)||M.loc!=loc)//If mob is gone or not at the location.
		if(isnotnull(master))//As long as they still exist.
			to_chat(master, "\red <b>ERROR</b>: \black unable to locate \the [mob_name]. Procedure terminated.")
		qdel(src)//Get rid of the net.
		return

	if(isnotnull(src))//As long as both net and person exist.
		//No need to check for countdown here since while() broke, it's implicit that it finished.

		density = FALSE//Make the net pass-through.
		invisibility = INVISIBILITY_MAXIMUM//Make the net invisible so all the animations can play out.
		health = INFINITY//Make the net invincible so that an explosion/something else won't kill it while, spawn() is running.
		for(var/obj/item/W in M)
			if(ishuman(M))
				if(W==M:wear_uniform)	continue//So all they're left with are shoes and uniform.
				if(W==M:shoes)	continue
			M.drop_from_inventory(W)

		spawn(0)
			playsound(M.loc, 'sound/effects/sparks/sparks4.ogg', 50, 1)
			anim(M.loc,M,'icons/mob/mob.dmi',,"phaseout",,M.dir)

		M.forceMove(pick(GLOBL.holdingfacility)) // Throw mob in to the holding facility.
		to_chat(M, SPAN_WARNING("You appear in a strange place!"))

		spawn(0)
			make_sparks(5, FALSE, M.loc)
			playsound(M.loc, 'sound/effects/phasein.ogg', 25, 1)
			playsound(M.loc, 'sound/effects/sparks/sparks2.ogg', 50, 1)
			anim(M.loc,M,'icons/mob/mob.dmi',,"phasein",,M.dir)
			qdel(src)//Wait for everything to finish, delete the net. Else it will stop everything once net is deleted, including the spawn(0).

		visible_message(
			"[M] vanishes!",
			"You hear sparks flying!"
		)

		if(isnotnull(master))//As long as they still exist.
			to_chat(master, "\blue <b>SUCCESS</b>: \black transport procedure of \the [affecting] complete.")

		release_captive()

	else//And they are free.
		to_chat(M, SPAN_INFO("You are free of the net!"))
	return

//=======//DAMAGE PROCS//=======//

/obj/effect/energy_net/bullet_act(obj/projectile/bullet)
	if(bullet.damage_type == BRUTE || bullet.damage_type == BURN)
		health -= bullet.damage
		healthcheck()
	return 0

/obj/effect/energy_net/ex_act(severity)
	switch(severity)
		if(1.0)
			health-=50
		if(2.0)
			health-=50
		if(3.0)
			health-=prob(50)?50:25
	healthcheck()
	return

/obj/effect/energy_net/blob_act()
	health-=50
	healthcheck()
	return

/obj/effect/energy_net/meteorhit()
	health-=50
	healthcheck()
	return

/obj/effect/energy_net/hitby(atom/movable/AM)
	..()
	visible_message(SPAN_DANGER("[src] was hit by [AM]."))
	var/tforce = 0
	if(ismob(AM))
		tforce = 10
	else
		tforce = AM:throwforce
	playsound(src, 'sound/weapons/melee/slash.ogg', 80, 1)
	health = max(0, health - tforce)
	healthcheck()
	..()
	return

/obj/effect/energy_net/attack_hand(mob/user)
	if(MUTATION_HULK in user.mutations)
		user.visible_message(
			SPAN_WARNING("[user] rips the energy net apart!"),
			SPAN_INFO("You easily destroy the energy net.")
		)
		health -= 50
	else if(ishuman(user))
		var/mob/living/carbon/human/H = user
		if(H.species.can_shred(H))
			H.visible_message(
				SPAN_WARNING("[H] claws at the energy net!"),
				SPAN_ALIUM("You claw at the energy net.")
			)
			playsound(src, 'sound/weapons/melee/slash.ogg', 80, 1)
			health -= rand(10, 20)
			if(health <= 0)
				H.visible_message(
					SPAN_WARNING("[H] slices the energy net apart!"),
					SPAN_ALIUM("You slice the energy net to pieces.")
				)
	healthcheck()
	return

/obj/effect/energy_net/attack_paw(mob/user)
	return attack_hand(user)

/obj/effect/energy_net/attackby(obj/item/W, mob/user)
	var/aforce = W.force
	health = max(0, health - aforce)
	healthcheck()
	return TRUE