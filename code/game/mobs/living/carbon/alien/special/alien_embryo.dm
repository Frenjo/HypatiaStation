// This is to replace the previous datum/disease/alien_embryo for slightly improved handling and maintainability
// It functions almost identically (see code/datums/diseases/alien_embryo.dm)

/obj/item/alien_embryo
	name = "alien embryo"
	desc = "All slimy and yuck."
	icon = 'icons/mob/simple/alien.dmi'
	icon_state = "larva0_dead"
	var/mob/living/affected_mob
	var/stage = 0

/obj/item/alien_embryo/initialise()
	. = ..()
	if(!isliving(loc))
		return INITIALISE_QDEL

	affected_mob = loc
	affected_mob.add_trait(/decl/trait/alien_host, "\ref[src]")
	spawn(0)
		AddInfectionImages(affected_mob)
	START_PROCESSING(PCobj, src)

/obj/item/alien_embryo/Destroy()
	if(isnotnull(affected_mob))
		leave_host()
	return ..()

// Unmarks our host, unless there's another embryo still inside of them.
/obj/item/alien_embryo/proc/leave_host()
	var/mob/living/old_host = affected_mob
	affected_mob = null
	old_host.remove_trait(/decl/trait/alien_host, "\ref[src]")
	if(!old_host.has_trait(/decl/trait/alien_host))
		RemoveInfectionImages(old_host)

/obj/item/alien_embryo/process()
	if(!affected_mob)
		return PROCESS_KILL
	if(loc != affected_mob)
		leave_host()
		return PROCESS_KILL

	if(stage < 5 && prob(3))
		stage++
		spawn(0)
			RefreshInfectionImage(affected_mob)

	switch(stage)
		if(2, 3)
			if(prob(1))
				affected_mob.emote("sneeze")
			if(prob(1))
				affected_mob.emote("cough")
			if(prob(1))
				to_chat(affected_mob, SPAN_WARNING("Your throat feels sore."))
			if(prob(1))
				to_chat(affected_mob, SPAN_WARNING("Mucus runs down the back of your throat."))
		if(4)
			if(prob(1))
				affected_mob.emote("sneeze")
			if(prob(1))
				affected_mob.emote("cough")
			if(prob(2))
				to_chat(affected_mob, SPAN_WARNING("Your muscles ache."))
				if(prob(20))
					affected_mob.take_organ_damage(1)
			if(prob(2))
				to_chat(affected_mob, SPAN_WARNING("Your stomach hurts."))
				if(prob(20))
					affected_mob.adjustToxLoss(1)
					affected_mob.updatehealth()
		if(5)
			to_chat(affected_mob, SPAN_WARNING("You feel something tearing its way out of your stomach..."))
			affected_mob.adjustToxLoss(10)
			affected_mob.updatehealth()
			if(prob(50))
				AttemptGrow()

/obj/item/alien_embryo/proc/AttemptGrow(var/gib_on_success = 1)
	var/list/candidates = get_alien_candidates()
	var/picked = null

	// To stop clientless larva, we will check that our host has a client
	// if we find no ghosts to become the alien. If the host has a client
	// he will become the alien but if he doesn't then we will set the stage
	// to 2, so we don't do a process heavy check everytime.

	if(length(candidates))
		picked = pick(candidates)
	else if(affected_mob.client)
		picked = affected_mob.key
	else
		stage = 4 // Let's try again later.
		return

	if(affected_mob.lying)
		affected_mob.add_overlay(mutable_appearance('icons/mob/simple/alien.dmi', "burst_lie"))
	else
		affected_mob.add_overlay(mutable_appearance('icons/mob/simple/alien.dmi', "burst_stand"))
	spawn(6)
		var/mob/living/carbon/alien/larva/new_xeno = new(affected_mob.loc)
		new_xeno.key = picked
		SOUND_TO(new_xeno, sound('sound/voice/hiss5.ogg', 0, 0, 0, 100)) // To get the player's attention.
		if(gib_on_success)
			affected_mob.gib()
		qdel(src)

/*----------------------------------------
Proc: RefreshInfectionImage()
Des: Removes all infection images from aliens and places an infection image on all infected mobs for aliens.
----------------------------------------*/
/obj/item/alien_embryo/proc/RefreshInfectionImage()
	for(var/mob/living/carbon/alien/alien in GLOBL.player_list)
		if(alien.client)
			for(var/image/I in alien.client.images)
				if(dd_hasprefix_case(I.icon_state, "infected"))
					qdel(I)
			for(var/mob/living/L in GLOBL.mob_list)
				if(iscorgi(L) || iscarbon(L))
					if(L.has_trait(/decl/trait/alien_host))
						var/I = image('icons/mob/simple/alien.dmi', loc = L, icon_state = "infected[stage]")
						alien.client.images += I

/*----------------------------------------
Proc: AddInfectionImages(C)
Des: Checks if the passed mob (C) is infected with the alien egg, then gives each alien client an infected image at C.
----------------------------------------*/
/obj/item/alien_embryo/proc/AddInfectionImages(var/mob/living/C)
	if(C)
		for(var/mob/living/carbon/alien/alien in GLOBL.player_list)
			if(alien.client)
				if(C.has_trait(/decl/trait/alien_host))
					var/I = image('icons/mob/simple/alien.dmi', loc = C, icon_state = "infected[stage]")
					alien.client.images += I

/*----------------------------------------
Proc: RemoveInfectionImage(C)
Des: Removes the alien infection image from all aliens in the world located in passed mob (C).
----------------------------------------*/

/obj/item/alien_embryo/proc/RemoveInfectionImages(var/mob/living/C)
	if(C)
		for(var/mob/living/carbon/alien/alien in GLOBL.player_list)
			if(alien.client)
				for(var/image/I in alien.client.images)
					if(I.loc == C)
						if(dd_hasprefix_case(I.icon_state, "infected"))
							qdel(I)