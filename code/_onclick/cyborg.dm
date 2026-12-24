/*
	Cyborg ClickOn()

	Cyborgs have no range restriction on attack_robot(), because it is basically an AI click.
	However, they do have a range restriction on item use, so they cannot do without the
	adjacency code.
*/
/mob/living/silicon/robot/ClickOn(atom/A, params)
	if(world.time <= next_click)
		return
	next_click = world.time + 1

	if(client.buildmode) // comes after object.Click to allow buildmode gui objects to be clicked
		build_click(src, client.buildmode, params, A)
		return

	var/list/modifiers = params2list(params)
	if(modifiers["middle"])
		MiddleClickOn(A)
		return
	if(modifiers["shift"])
		ShiftClickOn(A)
		return
	if(modifiers["alt"]) // alt and alt-gr (rightalt)
		AltClickOn(A)
		return
	if(modifiers["ctrl"])
		CtrlClickOn(A)
		return

	if(stat || lockcharge || is_weakened() || is_stunned() || is_paralysed())
		return

	// Clicking on something in our model's inventory equips it.
	if(isnotnull(s_active) && s_active == model.storage && (A in model.get_stored_modules()))
		equip_module(A)
		return

	if(next_move >= world.time)
		return

	face_atom(A) // change direction to face what you clicked on

	/*
	cyborg restrained() currently does nothing
	if(restrained())
		RestrainedClickOn(A)
		return
	*/

	var/obj/item/W = get_active_hand()

	// Cyborgs have no range-checking unless there is item use
	if(isnull(W))
		var/slot = module_slots.Find(A)
		if(slot)
			select_module(slot)
			return
		interface_with(A)
		return

	// buckled cannot prevent machine interlinking but stops arm movement
	if(buckled)
		return

	if(W == A)
		next_move = world.time + 8
		if(HAS_ITEM_FLAGS(W, ITEM_FLAG_HAS_USE_DELAY))
			next_move += 5

		W.attack_self(src)
		return

	// cyborgs are prohibited from using storage items so we can I think safely remove (A.loc in contents)
	if(A == loc || (A in loc) || (A in contents))
		// No adjacency checks
		next_move = world.time + 8
		if(HAS_ITEM_FLAGS(W, ITEM_FLAG_HAS_USE_DELAY))
			next_move += 5

		var/resolved = W.handle_attack(A, src)
		if(!resolved && isnotnull(A) && isnotnull(W))
			W.afterattack(A, src, 1, params)
		return

	if(!isturf(loc))
		return

	// cyborgs are prohibited from using storage items so we can I think safely remove (A.loc && isturf(A.loc.loc))
	if(isturf(A) || isturf(A.loc))
		if(A.Adjacent(src)) // see adjacent.dm
			next_move = world.time + 10
			if(HAS_ITEM_FLAGS(W, ITEM_FLAG_HAS_USE_DELAY))
				next_move += 5

			var/resolved = W.handle_attack(A, src)
			if(!resolved && A && W)
				W.afterattack(A, src, 1, params)
			return
		else
			next_move = world.time + 10
			W.afterattack(A, src, 0, params)
			return
	return

// Called when we click on something without a module selected. There's no range check, as it's basically an AI click.
/mob/living/silicon/robot/proc/interface_with(atom/A)
	A.add_hiddenprint(src)
	A.attack_robot(src)

//Middle click cycles through selected modules.
/mob/living/silicon/robot/MiddleClickOn(atom/A)
	cycle_modules()
	return

/*
	As with AI, these are not used in click code,
	because the code for robots is specific, not generic.

	If you would like to add advanced features to robot
	clicks, you can do so here, but you will have to
	change attack_robot() above to the proper function
*/
/mob/living/silicon/robot/UnarmedAttack(atom/A)
	A.attack_robot(src)

/mob/living/silicon/robot/RangedAttack(atom/A)
	A.attack_robot(src)

/atom/proc/attack_robot(mob/user)
	attack_ai(user)
	return