/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<SPACE NINJA NET>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
*/

/*
It will teleport people to a holding facility after a minute. (Check transport() to change where teleport goes)
It is possible to destroy the net by the occupant or someone else.
*/

/obj/effect/energy_net
	name = "energy net"
	desc = "It's a net made of green energy."
	icon = 'icons/effects/effects.dmi'
	icon_state = "energynet"

	density = TRUE // Can't pass through.
	opacity = FALSE // Can see through.
	mouse_opacity = TRUE // So you can hit it with stuff.
	anchored = TRUE // Can't drag/grab the trapped mob.

	/// How much health it has.
	var/health = 25
	/// Who it is currently affecting, if anyone.
	var/mob/living/affecting = null
	/// Who threw the net. Will let this person know if the net was successful or failed.
	var/mob/living/master = null
	/// How long it takes until whoever is in the net gets teleported away.
	COOLDOWN_DECLARE(transport_delay)

/obj/effect/energy_net/Destroy()
	STOP_PROCESSING(PCobj, src)
	release_captive()
	master = null
	return ..()

//=======//CAPTURING//=======//

// Traps someone in the net and starts the countdown.
/obj/effect/energy_net/proc/capture(mob/living/captive, mob/living/ninja)
	layer = captive.layer + 1 // To have it appear one layer above the mob.
	master = ninja
	affecting = captive
	affecting.captured = TRUE
	affecting.update_canmove()
	COOLDOWN_START(src, transport_delay, 1 MINUTE)
	START_PROCESSING(PCobj, src)

// Lets whoever is in the net move again.
/obj/effect/energy_net/proc/release_captive()
	if(isnull(affecting))
		return
	affecting.captured = FALSE
	affecting.anchored = initial(affecting.anchored)
	affecting.update_canmove()
	affecting = null

// The person can still try and attack the net when inside.
/obj/effect/energy_net/process()
	if(GC_DESTROYED(affecting) || affecting.loc != loc) // If mob is gone or not at the location.
		if(isnotnull(master)) // As long as they still exist.
			to_chat(master, SPAN_WARNING("<b>ERROR</b>: unable to locate \the [affecting || "target"]. Procedure terminated."))
		qdel(src)
		return PROCESS_KILL

	if(COOLDOWN_FINISHED(src, transport_delay))
		transport()
		return PROCESS_KILL

// Teleports whoever is in the net to the holding facility.
/obj/effect/energy_net/proc/transport()
	set waitfor = FALSE

	density = FALSE // Make the net pass-through.
	invisibility = INVISIBILITY_MAXIMUM // Make the net invisible so all the animations can play out.
	health = INFINITY // Make the net invincible so that an explosion/something else won't kill it during the animations.

	var/mob/living/captive = affecting
	for(var/obj/item/I in captive)
		if(ishuman(captive))
			var/mob/living/carbon/human/H = captive
			if(I == H.wear_uniform || I == H.shoes) // So all they're left with are shoes and uniform.
				continue
		captive.drop_from_inventory(I)

	var/captive_dir = captive.dir
	playsound(loc, 'sound/effects/sparks/sparks4.ogg', 50, 1)
	spawn(0) // anim() sleeps.
		anim(loc, captive, 'icons/mob/mob.dmi', , "phaseout", , captive_dir)
	visible_message(
		"[captive] vanishes!",
		"You hear sparks flying!"
	)

	release_captive()
	captive.forceMove(pick(GLOBL.holdingfacility))
	to_chat(captive, SPAN_WARNING("You appear in a strange place!"))
	if(isnotnull(master)) // As long as they still exist.
		to_chat(master, SPAN_INFO("<b>SUCCESS</b>: transport procedure of \the [captive] complete."))

	make_sparks(5, FALSE, captive.loc)
	playsound(captive.loc, 'sound/effects/phasein.ogg', 25, 1)
	playsound(captive.loc, 'sound/effects/sparks/sparks2.ogg', 50, 1)
	anim(captive.loc, captive, 'icons/mob/mob.dmi', , "phasein", , captive_dir)
	qdel(src) // Wait for everything to finish before deleting the net.

//=======//DAMAGE PROCS//=======//

/obj/effect/energy_net/proc/take_damage(amount)
	health -= amount
	if(health > 0 || GC_DESTROYED(src))
		return

	if(isnotnull(affecting))
		visible_message(
			"[affecting.name] was recovered from the energy net!",
			"You hear a grunt."
		)
		if(isnotnull(master)) // As long as they still exist.
			to_chat(master, SPAN_WARNING("<b>ERROR</b>: unable to initiate transport protocol. Procedure terminated."))
	qdel(src)

/obj/effect/energy_net/bullet_act(obj/projectile/bullet)
	if(bullet.damage_type == BRUTE || bullet.damage_type == BURN)
		take_damage(bullet.damage)
	return 0

/obj/effect/energy_net/ex_act(severity)
	if(severity == EX_ACT_LIGHT && prob(50))
		take_damage(25)
		return
	take_damage(50)

/obj/effect/energy_net/blob_act()
	take_damage(50)

/obj/effect/energy_net/meteorhit()
	take_damage(50)

/obj/effect/energy_net/hitby(atom/movable/AM)
	. = ..()
	visible_message(SPAN_DANGER("[src] was hit by [AM]."))
	playsound(src, 'sound/weapons/melee/slash.ogg', 80, 1)
	if(ismob(AM))
		take_damage(10)
	else if(isobj(AM))
		var/obj/thrown_object = AM
		take_damage(thrown_object.throwforce)

/obj/effect/energy_net/attack_hand(mob/user)
	if(user.has_mutation(MUTATION_HULK))
		user.visible_message(
			SPAN_WARNING("[user] rips the energy net apart!"),
			SPAN_INFO("You easily destroy the energy net.")
		)
		take_damage(50)
		return

	if(!ishuman(user))
		return
	var/mob/living/carbon/human/H = user
	if(!H.species.can_shred(H))
		return

	var/damage = rand(10, 20)
	playsound(src, 'sound/weapons/melee/slash.ogg', 80, 1)
	if(health > damage)
		H.visible_message(
			SPAN_WARNING("[H] claws at the energy net!"),
			SPAN_ALIUM("You claw at the energy net.")
		)
	else
		H.visible_message(
			SPAN_WARNING("[H] slices the energy net apart!"),
			SPAN_ALIUM("You slice the energy net to pieces.")
		)
	take_damage(damage)

/obj/effect/energy_net/attack_paw(mob/user)
	return attack_hand(user)

/obj/effect/energy_net/attack_weapon(obj/item/W, mob/user)
	. = ..()
	if(!.)
		return

	take_damage(W.force)