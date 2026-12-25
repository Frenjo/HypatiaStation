/*
 * Everything here is for the buttons on a ghost's screen, see code/_onclick/hud/screen_objects/ghost.dm.
 */
/mob/dead/ghost/get_respawn_problem()
	return has_forfeited_round() ? "Upon using the antagHUD you forfeited the ability to join the round." : ..()

// Returns TRUE if we've used the antagonist HUD while that stops people from joining the round.
/mob/dead/ghost/proc/has_forfeited_round()
	return has_enabled_antagHUD == 1 && CONFIG_GET(/decl/configuration_entry/antag_hud_restricted)

/mob/dead/ghost/proc/reenter_corpse()
	if(isnull(mind?.current) || !can_reenter_corpse)
		to_chat(src, SPAN_WARNING("You have no body."))
		return
	if(isnotnull(mind.current.key) && copytext(mind.current.key, 1, 2) != "@")	//makes sure we don't accidentally kick any clients
		to_chat(src, SPAN_WARNING("Another consciousness is in your body... It is resisting you."))
		return
	if(ishuman(mind.current))
		var/mob/living/carbon/human/H = mind.current
		if(H.ajourn && H.stat != DEAD)	//check if the corpse is astral-journeying (it's client ghosted using a cultist rune).
			var/obj/effect/rune/blood/R = locate() in H.loc	//whilst corpse is alive, we can only reenter the body if it's on the rune
			if(!istype(R?.rune, /decl/blood_rune/astral_journey))
				to_chat(src, SPAN_WARNING("The astral cord that ties your body and your spirit has been severed. You are likely to wander the realm beyond until your body is finally dead and thus reunited with you."))
				return
		H.ajourn = FALSE

	mind.current.key = key

/mob/dead/ghost/proc/toggle_medHUD()
	medHUD = !medHUD
	to_chat(src, SPAN_INFO_B("Medical HUD [medHUD ? "Enabled" : "Disabled"]"))

/mob/dead/ghost/proc/toggle_antagHUD()
	if(!CONFIG_GET(/decl/configuration_entry/antag_hud_allowed) && isnull(client.holder))
		to_chat(src, SPAN_WARNING("Admins have disabled this for this round."))
		return
	if(jobban_isbanned(src, "AntagHUD"))
		to_chat(src, SPAN_DANGER("You have been banned from using this feature."))
		return
	if(CONFIG_GET(/decl/configuration_entry/antag_hud_restricted) && !has_enabled_antagHUD && isnull(client.holder))
		var/response = alert(src, "If you turn this on, you will not be able to take any part in the round.", "Are you sure you want to turn this feature on?", "Yes", "No")
		if(response == "No")
			return
		can_reenter_corpse = FALSE

	if(!has_enabled_antagHUD && isnull(client.holder))
		has_enabled_antagHUD = TRUE

	antagHUD = !antagHUD
	to_chat(src, SPAN_INFO_B("AntagHUD [antagHUD ? "Enabled" : "Disabled"]"))

/mob/dead/ghost/proc/follow()
	var/list/mobs = getmobs()
	var/input = input(src, "Please, select a mob!", "Haunt", null) as null|anything in mobs
	var/mob/target = mobs[input]
	ManualFollow(target)

/mob/dead/ghost/proc/jumptomob() // Moves the ghost instead of just changing the ghosts's eye -Nodrak
	var/list/mobs = getmobs()
	var/target = input(src, "Please, select a player!", "Jump to Mob", null) as null | anything in mobs
	if(isnull(target))
		return

	var/turf/target_turf = GET_TURF(mobs[target])
	if(isnull(target_turf))
		to_chat(src, "This mob is not located in the game world.")
		return
	forceMove(target_turf)

/*
/mob/dead/ghost/verb/boo()
	set category = PANEL_GHOST
	set name = "Boo!"
	set desc= "Scare your crew members because of boredom!"

	if(bootime > world.time) return
	var/obj/machinery/light/L = locate(/obj/machinery/light) in view(1, src)
	if(L)
		L.flicker()
		bootime = world.time + 600
		return
	//Maybe in the future we can add more <i>spooky</i> code here!
	return
*/

/mob/dead/ghost/proc/analyse_air()
	atmos_scan(null, src, GET_TURF(src)) // First parameter is null because user isn't a living mob.

/mob/dead/ghost/proc/toggle_darkness()
	if(see_invisible == SEE_INVISIBLE_OBSERVER_NOLIGHTING)
		see_invisible = SEE_INVISIBLE_OBSERVER
	else
		see_invisible = SEE_INVISIBLE_OBSERVER_NOLIGHTING

// Used for drawing on walls with blood puddles as a spooky ghost.
/mob/dead/ghost/proc/bloody_doodle()
	if(!CONFIG_GET(/decl/configuration_entry/cult_ghostwriter))
		to_chat(src, SPAN_WARNING("That is not currently permitted."))
		return

	if(length(get_antagonists(/decl/special_role/cultist)) <= CONFIG_GET(/decl/configuration_entry/cult_ghostwriter_req_cultists))
		to_chat(src, SPAN_WARNING("The veil is not thin enough for you to do that."))
		return

	var/list/choices = list()
	for(var/obj/effect/decal/cleanable/blood/B in view(1, src))
		if(B.amount > 0)
			choices.Add(B)

	if(!length(choices))
		to_chat(src, SPAN_WARNING("There is no blood to use nearby."))
		return

	var/obj/effect/decal/cleanable/blood/choice = input(src,"What blood would you like to use?") in null|choices

	var/direction = input(src, "Which way?", "Tile selection") as anything in list("Here", "North", "South", "East", "West")
	var/turf/open/T = src.loc
	if(direction != "Here")
		T = get_step(T, text2dir(direction))

	if(!istype(T))
		to_chat(src, SPAN_WARNING("You cannot doodle there."))
		return

	if(isnull(choice) || choice.amount == 0 || !src.Adjacent(choice))
		return

	var/doodle_color = (choice.basecolor) ? choice.basecolor : "#A10808"

	var/num_doodles = 0
	for(var/obj/effect/decal/cleanable/blood/writing/W in T)
		num_doodles++
	if(num_doodles > 4)
		to_chat(src, SPAN_WARNING("There is no space to write on!"))
		return

	var/max_length = 50

	var/message = stripped_input(src, "Write a message. It cannot be longer than [max_length] characters.", "Blood writing", "")

	if(message)
		if(length(message) > max_length)
			message += "-"
			to_chat(src, SPAN_WARNING("You ran out of blood to write with!"))

		var/obj/effect/decal/cleanable/blood/writing/W = new /obj/effect/decal/cleanable/blood/writing(T)
		W.basecolor = doodle_color
		W.update_icon()
		W.message = message
		W.add_hiddenprint(src)
		W.visible_message(SPAN_WARNING("Invisible fingers crudely paint something in blood on [T]..."))