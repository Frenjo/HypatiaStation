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

	enter_host(loc)
	START_PROCESSING(PCobj, src)

/obj/item/alien_embryo/Destroy()
	if(isnotnull(affected_mob))
		leave_host()
	return ..()

// Marks somebody as our host.
/obj/item/alien_embryo/proc/enter_host(mob/living/new_host)
	affected_mob = new_host
	affected_mob.add_trait(/decl/trait/alien_host, "\ref[src]")
	affected_mob.update_host_icon()

// Unmarks our host, unless there's another embryo still inside of them.
/obj/item/alien_embryo/proc/leave_host()
	var/mob/living/old_host = affected_mob
	affected_mob = null
	old_host.remove_trait(/decl/trait/alien_host, "\ref[src]")
	old_host.update_host_icon()

/obj/item/alien_embryo/process()
	if(!affected_mob)
		return PROCESS_KILL
	if(loc != affected_mob)
		leave_host()
		return PROCESS_KILL

	if(stage < 5 && prob(3))
		stage++
		affected_mob.update_host_icon()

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

/*
 * Host Icons
 *
 * Aliens can see which mobs have an embryo inside of them, and how far it's grown.
 */
// Returns TRUE if we can see which mobs have an embryo inside of them.
/mob/proc/can_see_alien_hosts()
	return FALSE

/mob/living/carbon/alien/can_see_alien_hosts()
	return TRUE

/mob/living/carbon/human/can_see_alien_hosts()
	return istype(species, /decl/species/xenos)

// Returns the stage of the most grown embryo inside of us.
/mob/living/proc/get_embryo_stage()
	. = 0
	for(var/obj/item/alien_embryo/embryo in src)
		if(embryo.affected_mob == src) // Embryos leave us just before they're deleted.
			. = max(., embryo.stage)

// Updates our host icon for every alien. This needs to be called whenever an embryo enters us, leaves us or grows.
/mob/living/proc/update_host_icon()
	for_no_type_check(var/mob/viewer, GLOBL.player_list)
		if(viewer.can_see_alien_hosts())
			viewer.client?.update_host_icon(src)

/client/proc/update_host_icon(mob/living/host)
	for(var/image/I in images)
		if(I.loc == host && dd_hasprefix_case(I.icon_state, "infected"))
			images.Remove(I)
	if(host.has_trait(/decl/trait/alien_host))
		// There's no icon for embryos that haven't started growing yet, so they use the first one.
		images.Add(image('icons/mob/simple/alien.dmi', loc = host, icon_state = "infected[max(host.get_embryo_stage(), 1)]"))

// Shows this client every host that already exists.
/client/proc/show_all_host_icons()
	for(var/mob/living/host in GLOBL.mob_list)
		if(host.has_trait(/decl/trait/alien_host))
			update_host_icon(host)