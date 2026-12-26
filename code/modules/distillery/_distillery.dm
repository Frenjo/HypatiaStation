/*
 * Distillery Machines
 *
 * These take food items, work on them one at a time and then keep the results until someone takes them out.
 */
/obj/machinery/distillery
	icon = 'icons/obj/machines/fabricators/autolathe.dmi'
	icon_state = "autolathe"
	density = TRUE
	anchored = TRUE

	power_usage = alist(
		USE_POWER_IDLE = 10,
		USE_POWER_ACTIVE = 10000
	)

	var/list/obj/item/reagent_holder/food/input = list()
	var/list/obj/item/reagent_holder/food/output = list()
	var/obj/item/reagent_holder/food/current_item
	var/alist/recipes = null // Associative list of item typepaths to what they turn into, these have to match exactly.
	var/busy = 0
	var/progress = 0
	var/max_progress = 10
	var/error = 0

/obj/machinery/distillery/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/reagent_holder/food))
		user.drop_from_inventory(I, src)
		input += I
		return TRUE

	return ..()

/obj/machinery/distillery/attack_hand(mob/user)
	for(var/obj/item/reagent_holder/food/F in output)
		F.forceMove(loc)
		output -= F

/obj/machinery/distillery/process()
	if(error)
		return

	if(!busy)
		update_power_state(USE_POWER_IDLE)
		if(length(input))
			current_item = input[1]
			input -= current_item
			progress = 0
			busy = 1
			update_power_state(USE_POWER_ACTIVE)
		return

	if(!can_progress())
		return
	progress++
	if(progress < max_progress)
		return	//Not done yet.

	finish_item()
	current_item = null
	busy = 0

// Returns TRUE if we can carry on with the current item.
/obj/machinery/distillery/proc/can_progress()
	return TRUE

// Turns the current item into something else, we break if we don't know what to do with it.
/obj/machinery/distillery/proc/finish_item()
	var/result_type = recipes[current_item.type]
	if(isnotnull(result_type))
		output += new result_type(src)
	else
		error = 1
	qdel(current_item)