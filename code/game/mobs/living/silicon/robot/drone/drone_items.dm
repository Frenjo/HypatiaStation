//Simple borg hand.
//Limited use.
/obj/item/gripper
	name = "magnetic gripper"
	desc = "A simple grasping tool for synthetic assets."
	icon = 'icons/obj/items/devices/device.dmi'
	icon_state = "gripper"

	//Has a list of items that it can hold.
	var/list/can_hold = list(
		/obj/item/cell,
		/obj/item/firealarm_electronics,
		/obj/item/airalarm_electronics,
		/obj/item/airlock_electronics,
		/obj/item/module/power_control,
		/obj/item/stock_part,
		/obj/item/frame/light_fixture,
		/obj/item/apc_frame,
		/obj/item/frame/alarm,
		/obj/item/frame/firealarm,
		/obj/item/table_parts,
		/obj/item/rack_parts,
		/obj/item/camera_assembly,
	)

	//Item currently being held.
	var/obj/item/wrapped = null

/obj/item/gripper/attack_self(mob/user)
	if(wrapped)
		wrapped.attack_self(user)

/obj/item/gripper/verb/drop_item()
	set name = "Drop Item"
	set desc = "Release an item from your magnetic gripper."
	set category = "Drone"

	var/turf/T = GET_TURF(src)
	if(!wrapped)
		//There's some weirdness with items being lost inside the arm. Trying to fix all cases. ~Z
		for(var/obj/item/thing in src)
			thing.forceMove(T)
		return

	if(wrapped.loc != src)
		wrapped = null
		return

	to_chat(loc, SPAN_WARNING("You drop \the [wrapped]."))
	wrapped.forceMove(T)
	wrapped = null
	//update_icon()

/obj/item/gripper/afterattack(atom/target, mob/user, proximity)
	if(!proximity)
		return
	if(!target) // Target is invalid.
		return

	// There's some weirdness with items being lost inside the arm. Trying to fix all cases. ~Z
	if(isnull(wrapped))
		for(var/obj/item/thing in src)
			wrapped = thing
			break

	if(isnotnull(wrapped)) // Already have an item.
		wrapped.forceMove(user)
		//Pass the attack on to the target.
		wrapped.handle_attack(target, user)

		if(wrapped?.loc == user)
			wrapped.forceMove(src)

		//Sanity/item use checks.

		if(isnull(wrapped) || isnull(user))
			return

		if(wrapped.loc != src.loc)
			wrapped = null
			return

	if(isitem(target)) // Check that we're not pocketing a mob.
		//...and that the item is not in a container.
		if(!isturf(target.loc))
			return

		var/obj/item/I = target

		// Check if the item is blacklisted.
		var/can_grab = FALSE
		for(var/typepath in can_hold)
			if(istype(I, typepath))
				can_grab = TRUE
				break

		// We can grab the item, finally.
		if(can_grab)
			to_chat(user, SPAN_INFO("You collect \the [I]."))
			I.forceMove(src)
			wrapped = I
			return

		to_chat(user, SPAN_WARNING("Your gripper cannot hold \the [target]."))

//TODO: Matter decompiler.
/obj/item/matter_decompiler
	name = "matter decompiler"
	desc = "Eating trash, bits of glass, or other debris will replenish your stores."
	icon = 'icons/obj/items/devices/device.dmi'
	icon_state = "decompiler"

	var/list/stored_comms = list(
		/decl/material/steel = 0,
		/decl/material/glass = 0,
		/decl/material/plastic = 0,
		/decl/material/wood = 0
	)

/obj/item/matter_decompiler/afterattack(atom/target, mob/user, proximity)
	if(!proximity)
		return

	//We only want to deal with using this on turfs. Specific items aren't important.
	var/turf/T = GET_TURF(target)
	if(!istype(T))
		return

	//Used to give the right message.
	var/grabbed_something = 0

	for(var/mob/M in T)
		if(istype(M, /mob/living/simple/lizard) || istype(M, /mob/living/simple/mouse))
			loc.visible_message(
				"\red [loc] sucks [M] into its decompiler. There's a horrible crunching noise.",
				"\red It's a bit of a struggle, but you manage to suck [M] into your decompiler. It makes a series of visceral crunching noises."
			)
			new/obj/effect/decal/cleanable/blood/splatter(GET_TURF(src))
			qdel(M)
			stored_comms[/decl/material/wood] += 2
			stored_comms[/decl/material/plastic] += 2
			return
		else
			continue

	for(var/obj/W in T)
		//Different classes of items give different commodities.
		if(istype(W, /obj/effect/spider/spiderling))
			stored_comms[/decl/material/wood] +=2
			stored_comms[/decl/material/plastic] += 2
		else if(istype(W, /obj/item/light))
			var/obj/item/light/L = W
			if(L.status >= 2) //In before someone changes the inexplicably local defines. ~ Z
				stored_comms[/decl/material/steel]++
				stored_comms[/decl/material/glass]++
			else
				continue
		else if(istype(W, /obj/effect/decal/remains/robot))
			stored_comms[/decl/material/steel] += 2
			stored_comms[/decl/material/plastic] += 2
			stored_comms[/decl/material/glass]++
		else if(istype(W, /obj/item/trash))
			stored_comms[/decl/material/steel]++
			stored_comms[/decl/material/plastic] += 3
		else if(istype(W, /obj/effect/decal/cleanable/blood/gibs/robot))
			stored_comms[/decl/material/steel] += 2
			stored_comms[/decl/material/glass] += 2
		else if(istype(W, /obj/item/ammo_casing))
			stored_comms[/decl/material/steel]++
		else if(istype(W, /obj/item/shard/shrapnel))
			stored_comms[/decl/material/steel] += 3
		else if(istype(W, /obj/item/shard))
			stored_comms[/decl/material/glass] += 3
		else if(istype(W, /obj/item/reagent_holder/food/snacks/grown))
			stored_comms[/decl/material/wood] += 4
		else
			continue

		qdel(W)
		grabbed_something = 1

	if(grabbed_something)
		to_chat(user, SPAN_INFO("You deploy your decompiler and clear out the contents of \the [T]."))
	else
		to_chat(user, SPAN_WARNING("Nothing on \the [T] is useful to you."))
	return

//Putting the decompiler here to avoid doing list checks every tick.
/mob/living/silicon/robot/drone/use_power()
	..()
	if(!src.cell.charge > 0 || !decompiler)
		return

	// The decompiler replenishes drone stores from hoovered-up junk each tick.
	var/static/alist/sheet_types = alist(
		/decl/material/steel = /obj/item/stack/sheet/steel/cyborg,
		/decl/material/glass = /obj/item/stack/sheet/glass/cyborg,
		/decl/material/plastic = /obj/item/stack/sheet/plastic/cyborg,
		/decl/material/wood = /obj/item/stack/sheet/wood/cyborg
	)
	for(var/material_type, sheet_type in sheet_types)
		if(decompiler.stored_comms[material_type] <= 0)
			continue
		decompiler.stored_comms[material_type]--

		model.rebuild() // Clears out any stacks which have been used up.
		var/obj/item/stack/sheet/stack = locate(sheet_type) in model.modules
		if(isnull(stack))
			model.modules.Add(new sheet_type(model, 1))
		else
			stack.amount++