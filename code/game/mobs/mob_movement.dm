/mob/CanPass(atom/movable/mover, turf/target, height = 0, air_group = 0)
	if(air_group || height == 0)
		return TRUE

	if(ismob(mover))
		var/mob/moving_mob = mover
		if(other_mobs && moving_mob.other_mobs)
			return TRUE
		return (!mover.density || !density || lying)
	else
		return (!mover.density || !density || lying)

/client/Northeast()
	swap_hand()

/client/Southeast()
	attack_self()

/client/Southwest()
	if(iscarbon(usr))
		var/mob/living/carbon/C = usr
		C.toggle_throw_mode()
	else
		to_chat(usr, SPAN_WARNING("This mob type cannot throw items."))

/client/Northwest()
	if(iscarbon(usr))
		var/mob/living/carbon/C = usr
		if(!C.get_active_hand())
			to_chat(usr, SPAN_WARNING("You have nothing to drop in your hand."))
			return
		drop_item()
	else if(isrobot(usr))
		drop_item()
	else
		to_chat(usr, SPAN_WARNING("This mob type cannot drop items."))

//This gets called when you press the delete button.
/client/verb/delete_key_pressed()
	set hidden = TRUE

	if(isnull(usr.pulling))
		to_chat(usr, SPAN_INFO("You are not pulling anything."))
		return
	usr.stop_pulling()

/client/verb/swap_hand()
	set hidden = TRUE

	if(iscarbon(mob))
		var/mob/living/carbon/C = mob
		C.swap_hand()
	if(isrobot(mob))
		var/mob/living/silicon/robot/R = mob
		R.cycle_modules()

/client/verb/attack_self()
	set hidden = TRUE

	if(isnotnull(mob))
		mob.mode()

/client/verb/toggle_throw_mode()
	set hidden = TRUE

	if(!iscarbon(mob))
		return
	var/mob/living/carbon/C = mob

	if(!mob.stat && isturf(mob.loc) && !mob.restrained())
		C.toggle_throw_mode()

/client/verb/drop_item()
	set hidden = TRUE

	mob.drop_item_v()

/client/Move(new_loc, direction)
	if(world.time < move_delay)
		return FALSE
	move_delay = world.time + world.tick_lag // This is here because Move() can now be called mutiple times per tick.
	if(!direction || !new_loc)
		return FALSE
	if(isnull(mob?.loc))
		return FALSE
	if(mob.monkeyizing)
		return FALSE // This is sorta the goto stop mobs from moving var.

	if(!isliving(mob))
		return mob.Move(new_loc, direction)

	if(mob.stat == DEAD)
		return FALSE

	var/mob/living/living_mover = mob
	if(living_mover.incorporeal_move) // Move though walls.
		process_incorporeal_movement(direction)
		return FALSE

	if(isnotnull(mob.control_object))
		move_control_object(direction)
		return FALSE

	if(locate(/obj/effect/stop, mob.loc))
		for(var/obj/effect/stop/S in mob.loc)
			if(S.victim == mob)
				return FALSE

	if(isAI(mob))
		var/mob/living/silicon/ai/moving_ai = mob
		return moving_ai.AIMove(new_loc, direction)

	if(isnotnull(mob.client) && mob.client.view != world.view)
		if(locate(/obj/item/gun/energy/sniperrifle, mob.contents)) // If mob moves while zoomed in with sniper rifle, unzoom them.
			var/obj/item/gun/energy/sniperrifle/s = locate() in mob
			if(s.zoom)
				s.zoom()

	if(process_grab())
		return FALSE

	if(isnotnull(mob.buckled)) // If we're buckled to something, tell it we moved.
		return mob.buckled.relaymove(mob, direction)

	if(!mob.canmove)
		return FALSE

	if(isnull(mob.lastarea))
		mob.lastarea = GET_AREA(mob)

	if(isspace(mob.loc) || !mob.lastarea.has_gravity)
		if(!mob.Process_Spacemove(0))
			return FALSE

	if(ismovable(mob.loc)) // Inside an object, tell it we moved.
		var/atom/movable/loc_atom = mob.loc
		return loc_atom.relaymove(mob, direction)

	if(!isturf(mob.loc))
		return FALSE

	if(mob.restrained()) // Why being pulled while cuffed prevents you from moving.
		for(var/mob/M in range(mob, 1))
			if(M.pulling != mob)
				continue
			if(!M.restrained() && M.stat == CONSCIOUS && M.canmove && mob.Adjacent(M))
				to_chat(src, SPAN_INFO("You're restrained! You can't move!"))
				return FALSE
			M.stop_pulling()

	if(length(mob.pinned))
		to_chat(src, SPAN_INFO("You're pinned to a wall by [mob.pinned[1]]!"))
		return FALSE

	// We are now going to move.
	var/new_delay = mob.move_intent.move_delay // Sets the initial move delay.
	mob.last_move_intent = world.time + 10
	new_delay += mob.movement_delay()
	mob.glide_size = DELAY_TO_GLIDE_SIZE(new_delay)

	// Anybody that we're grabbing has to follow us.
	var/turf/old_loc = mob.loc
	var/list/grabbed_mobs = null
	if(locate(/obj/item/grab, mob))
		move_delay = max(move_delay, world.time + 7)
		grabbed_mobs = mob.prepare_grabbed_mobs()

	if(mob.is_confused())
		step(mob, pick(GLOBL.cardinal))
	else
		. = ..()
		if(.)
			mob.on_self_move()

	if(length(grabbed_mobs))
		mob?.move_grabbed_mobs(old_loc, grabbed_mobs)

	move_delay += new_delay

/*
 * move_control_object
 * Called by /client/Move()
 */
/client/proc/move_control_object(direct)
	if(isnull(mob?.control_object))
		return

	if(mob.control_object.density)
		step(mob.control_object, direct)
		if(isnull(mob.control_object))
			return
		mob.control_object.set_dir(direct)
	else
		mob.control_object.forceMove(get_step(mob.control_object, direct))

/*
 * Process_Grab()
 * Called by client/Move()
 * Checks to see if you are grabbing anything and if moving will affect your grab.
 */
/client/proc/process_grab()
	for(var/obj/item/grab/G in list(mob.l_hand, mob.r_hand))
		if(G.state == GRAB_KILL) //no wandering across the station/asteroid while choking someone
			mob.visible_message(SPAN_WARNING("[mob] lost \his tight grip on [G.affecting]'s neck!"))
			G.hud.icon_state = "disarm/kill"
			G.state = GRAB_NECK

/*
 * process_incorporeal_movement
 * Called by client/Move()
 * Allows mobs to run though walls.
 */
/client/proc/process_incorporeal_movement(direction)
	var/turf/mobloc = GET_TURF(mob)
	if(!isliving(mob))
		return
	var/mob/living/L = mob
	switch(L.incorporeal_move)
		if(1)
			L.forceMove(get_step(L, direction))
			L.set_dir(direction)
		if(2)
			if(prob(50))
				var/locx
				var/locy
				switch(direction)
					if(NORTH)
						locx = mobloc.x
						locy = (mobloc.y + 2)
						if(locy > world.maxy)
							return
					if(SOUTH)
						locx = mobloc.x
						locy = (mobloc.y - 2)
						if(locy < 1)
							return
					if(EAST)
						locy = mobloc.y
						locx = (mobloc.x + 2)
						if(locx > world.maxx)
							return
					if(WEST)
						locy = mobloc.y
						locx = (mobloc.x - 2)
						if(locx < 1)
							return
					else
						return
				L.forceMove(locate(locx, locy, mobloc.z))
				spawn(0)
					var/limit = 2//For only two trailing shadows.
					for(var/turf/T in getline(mobloc, L.loc))
						spawn(0)
							anim(T, L, 'icons/mob/mob.dmi', , "shadow", , L.dir)
						limit--
						if(limit <= 0)
							break
			else
				spawn(0)
					anim(mobloc, mob, 'icons/mob/mob.dmi', , "shadow", , L.dir)
				L.forceMove(get_step(L, direction))
			L.set_dir(direction)
	return TRUE

/*
 * prepare_grabbed_mobs
 * Called by /client/Move(), before we've moved.
 * Returns everybody that's being grabbed by us or by somebody that we're grabbing, who are all able to move through each other for a moment.
 */
/mob/proc/prepare_grabbed_mobs()
	var/list/grabbed_mobs = ret_grab()
	if(!islist(grabbed_mobs))
		return null

	grabbed_mobs -= src
	if(length(grabbed_mobs) <= 1)
		return grabbed_mobs

	for(var/mob/grabbed in grabbed_mobs + src)
		grabbed.other_mobs = 1
		spawn(1)
			grabbed?.other_mobs = null
	return grabbed_mobs

/*
 * move_grabbed_mobs
 * Called by /client/Move(), after we've moved.
 */
/mob/proc/move_grabbed_mobs(turf/old_loc, list/grabbed_mobs)
	if(loc == old_loc)
		return

	if(length(grabbed_mobs) > 1) // Everybody moves in the same direction, so that they stay next to whoever's grabbing them.
		var/direction = get_dir(old_loc, loc)
		for(var/mob/grabbed in grabbed_mobs)
			step(grabbed, direction)
		return

	var/mob/grabbed = grabbed_mobs[1]
	if(isnull(grabbed) || !isturf(grabbed.loc) || get_dist(old_loc, grabbed) > 1)
		return
	var/pull_direction = get_dir(src, grabbed)
	if(get_dist(src, grabbed) > 1 || (pull_direction & (pull_direction - 1))) // Diagonals count as being too far away.
		step(grabbed, get_dir(grabbed.loc, old_loc))

/*
 * Process_Spacemove
 * Called by /client/Move()
 * For moving in space.
 * Return TRUE for movement, FALSE for none.
 */
/mob/proc/Process_Spacemove(check_drift = 0)
	//First check to see if we can do things
	if(restrained())
		return FALSE

	/*
	if(iscarbon(src))
		if(src.l_hand && src.r_hand)
			return FALSE
	*/

	var/dense_object = 0
	for(var/turf/turf in oview(1, src))
		if(isspace(turf))
			continue

		if(isfloorturf(turf) && !lastarea.has_gravity && !has_magnetic_grip())
			continue
		/*
		if(isfloorturf(turf) && (src.flags & NOGRAV))
			continue
		*/

		dense_object++
		break

	if(!dense_object && (locate(/obj/structure/lattice) in oview(1, src)))
		dense_object++

	// Lastly attempt to locate any dense objects we could push off of.
	// TODO: If we implement objects drifing in space this needs to really push them
	// Due to a few issues only anchored and dense objects will now work.
	if(!dense_object)
		for(var/obj/O in oview(1, src))
			if(O && O.density && O.anchored)
				dense_object++
				break

	// Nothing to push off of so end here.
	if(!dense_object)
		return FALSE

	// Check to see if we slipped.
	if(prob(Process_Spaceslipping(5)))
		to_chat(src, SPAN_INFO_B("You slipped!"))
		src.inertia_dir = src.last_move
		step(src, src.inertia_dir)
		return FALSE
	// If not then we can reset inertia and move.
	inertia_dir = 0
	return TRUE

// Returns TRUE if we can hold onto the floor without any gravity, such as by wearing magboots.
/mob/proc/has_magnetic_grip()
	return FALSE

/mob/proc/Process_Spaceslipping(prob_slip = 5)
	// Setup slippage.
	// If knocked out we might just hit it and stop. This makes it possible to get dead bodies and such.
	if(stat)
		prob_slip = 0 // Changing this to zero to make it line up with the comment.

	prob_slip = round(prob_slip)
	return(prob_slip)

// Lets anything that we're carrying know that we've moved.
/mob/on_moved(atom/old_loc)
	. = ..()
	for(var/obj/O in contents)
		O.on_loc_moved()

// Called when we move ourselves, rather than being moved by something else.
/mob/proc/on_self_move()
	return

// Received from a mob's on_moved(), useful for items that need to know that their loc just moved.
// Anything which holds items passes this on to what's inside of it.
/obj/proc/on_loc_moved()
	if(isnotnull(storage))
		for(var/obj/O in contents)
			O.on_loc_moved()

// /tg/ movement verbs
// The BYOND versions of these verbs wait for the next tick before acting.
// Instant verbs however can run mid tick or even during the time between ticks.
/client/verb/moveup()
	set name = ".moveup"
	set instant = TRUE
	Move(get_step(mob, NORTH), NORTH)

/client/verb/movedown()
	set name = ".movedown"
	set instant = TRUE
	Move(get_step(mob, SOUTH), SOUTH)

/client/verb/moveright()
	set name = ".moveright"
	set instant = TRUE
	Move(get_step(mob, EAST), EAST)

/client/verb/moveleft()
	set name = ".moveleft"
	set instant = TRUE
	Move(get_step(mob, WEST), WEST)