/mob/living/CanPass(atom/movable/mover, turf/target, height = 0, air_group = 0)
	if(air_group || height == 0)
		return TRUE

	if(ismob(mover))
		var/mob/moving_mob = mover
		if(other_mobs && moving_mob.other_mobs)
			return TRUE
		return (!mover.density || !density || lying)
	else
		return (!mover.density || !density || lying)

/mob/living/proc/set_move_intent(decl/move_intent/intent)
	if(!ispath(intent, /decl/move_intent))
		return

	move_intent = GET_DECL_INSTANCE(intent)
	hud_used?.move_intent?.icon_state = move_intent.hud_icon_state

/mob/living/proc/thunk()
	. = TRUE
	if(isspace(loc)) // Can't fall onto nothing.
		return FALSE
	to_chat(src, "Gravity!")

/mob/living/canface()
	if(monkeyizing || !canmove)
		return FALSE
	if(world.time < client.move_delay)
		return FALSE
	if(stat == DEAD)
		return FALSE
	if(anchored)
		return FALSE
	if(restrained())
		return FALSE
	return TRUE

//Updates canmove, lying and icons. Could perhaps do with a rename but I can't think of anything to describe it.
/mob/living/update_canmove()
	if(buckled)
		anchored = TRUE
		canmove = FALSE
		if(istype(buckled, /obj/structure/stool/bed/chair))
			lying = FALSE
		else
			lying = TRUE
	else if(stat || is_weakened() || is_paralysed() || resting || is_sleeping() || has_trait(/decl/trait/fake_death))
		lying = TRUE
		canmove = FALSE
	else if(is_stunned())
//		lying = 0
		canmove = FALSE
	else if(captured)
		anchored = TRUE
		canmove = FALSE
		lying = FALSE
	else
		lying = !can_stand
		canmove = has_limbs

	if(lying)
		density = FALSE
		drop_l_hand()
		drop_r_hand()
	else
		density = initial(density)

	for(var/obj/item/grab/G in grabbed_by)
		if(G.state >= GRAB_AGGRESSIVE)
			canmove = FALSE
			break

	//Temporarily moved here from the various life() procs
	//I'm fixing stuff incrementally so this will likely find a better home.
	//It just makes sense for now. ~Carn
	if(update_icon)	//forces a full overlay update
		update_icon = 0
		regenerate_icons()
	else if(lying != lying_prev)
		update_icons()

	return canmove