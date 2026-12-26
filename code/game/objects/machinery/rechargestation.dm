/obj/machinery/recharge_station
	name = "cyborg recharging station"
	icon = 'icons/obj/machines/rechargers.dmi'
	icon_state = "borgcharger0"
	density = TRUE
	anchored = TRUE

	machinery_flags = MACHINERY_FLAG_HAS_PANEL | MACHINERY_FLAG_CAN_DISMANTLE
	board_path = /obj/item/circuitboard/recharge_station

	power_usage = alist(
		USE_POWER_IDLE = 5, // Internal circuitry.
		USE_POWER_ACTIVE = 75000 // 75 kW charging station.
	)

	var/mob/occupant = null

/obj/machinery/recharge_station/New()
	. = ..()
	build_icon()

/obj/machinery/recharge_station/Destroy()
	go_out()
	return ..()

/obj/machinery/recharge_station/can_dismantle(mob/user)
	if(isnotnull(occupant))
		to_chat(user, SPAN_WARNING("\The [src] needs to be emptied first."))
		return FALSE
	return ..()

/obj/machinery/recharge_station/process()
	if(stat & (BROKEN | NOPOWER))
		return

	process_occupant()
	return 1

/obj/machinery/recharge_station/allow_drop()
	return FALSE

/obj/machinery/recharge_station/relaymove(mob/user)
	if(user.stat)
		return
	go_out()

/obj/machinery/recharge_station/emp_act(severity)
	if(stat & (BROKEN | NOPOWER))
		..(severity)
		return
	if(isnotnull(occupant))
		occupant.emp_act(severity)
		go_out()
	..(severity)

/obj/machinery/recharge_station/Bumped(mob/AM)
	move_inside(AM)

/obj/machinery/recharge_station/proc/build_icon()
	icon_state = isnull(occupant) ? "borgcharger0" : "borgcharger1"

/obj/machinery/recharge_station/proc/process_occupant()
	if(isnull(occupant))
		return
	if(occupant.loc != src || occupant.stat == DEAD)
		go_out()
		return
	if(ishuman(occupant))
		var/mob/living/carbon/human/machine = occupant
		var/obj/item/organ/internal/battery/battery = machine.get_working_organ(/decl/organ_function/power)
		battery?.give_charge(power_usage[USE_POWER_ACTIVE] * CELLRATE)
		return
	if(isrobot(occupant))
		var/mob/living/silicon/robot/robby = occupant
		robby.model?.respawn_consumable(robby)
		robby.cell?.give(power_usage[USE_POWER_ACTIVE] * CELLRATE)

/obj/machinery/recharge_station/proc/go_out()
	if(isnull(occupant))
		return
	//for(var/obj/O in src)
	//	O.forceMove(loc)
	if(occupant.loc == src) // They could have already left some other way.
		occupant.client?.set_eye(occupant, MOB_PERSPECTIVE)
		occupant.forceMove(loc)
	occupant = null
	build_icon()
	update_power_state(USE_POWER_IDLE) //update area power usage

/obj/machinery/recharge_station/verb/move_eject()
	set category = null
	set name = "Eject Recharger"
	set src in oview(1)

	if(usr.stat != 0)
		return
	go_out()
	add_fingerprint(usr)

/obj/machinery/recharge_station/verb/move_inside(mob/user = usr)
	set category = null
	set name = "Enter Recharger"
	set src in oview(1)

	if(isnull(user))
		return

	if(ishuman(user))
		var/mob/living/carbon/human/machine = user
		if(machine.runs_on_battery())
			if(!machine.incapacitated())
				insert_machine(machine, machine)
			return

	if(!isrobot(user))
		to_chat(user, SPAN_INFO_B("Only non-organics may enter the recharger!"))
		return

	var/mob/living/silicon/robot/R = user
	if(R.stat == DEAD)
		//Whoever had it so that a borg with a dead cell can't enter this thing should be shot. --NEO
		return
	if(isnotnull(occupant))
		to_chat(R, SPAN_INFO_B("The cell is already occupied!"))
		return
	if(isnull(R.cell))
		to_chat(R, SPAN_INFO("Without a powercell, you can't be recharged."))
		//Make sure they actually HAVE a cell, now that they can get in while powerless. --NEO
		return
	set_occupant(R)
	/*for(var/obj/O in src)
		O.forceMove(loc)*/

/obj/machinery/recharge_station/proc/set_occupant(mob/living/new_occupant)
	new_occupant.stop_pulling()
	new_occupant.client?.set_eye(src, EYE_PERSPECTIVE)
	new_occupant.forceMove(src)
	occupant = new_occupant
	add_fingerprint(new_occupant)
	build_icon()
	update_power_state(USE_POWER_ACTIVE) //update area power usage

/*
 * Machines
 *
 * Anything with a battery inside of it can use us too, and can be put inside by somebody else if it's already run out.
 */
/obj/machinery/recharge_station/MouseDrop_T(atom/dropping, mob/user)
	if(!ishuman(dropping) || !isliving(user) || issimple(user) || user.incapacitated())
		return ..()
	var/mob/living/carbon/human/machine = dropping
	if(machine != user && !can_insert(machine, user))
		return
	if(machine != user)
		user.visible_message(
			SPAN_NOTICE("[user] starts putting [machine] into \the [src]."),
			SPAN_NOTICE("You start putting [machine] into \the [src].")
		)
		if(!do_after(user, 2 SECONDS, machine) || !machine.Adjacent(src))
			return
	insert_machine(machine, user)

// Returns TRUE if somebody can be put inside, or tells the user why not.
/obj/machinery/recharge_station/proc/can_insert(mob/living/carbon/human/machine, mob/user)
	if(!machine.runs_on_battery())
		to_chat(user, SPAN_INFO_B("Only non-organics may enter the recharger!"))
		return FALSE
	if(isnotnull(occupant))
		to_chat(user, SPAN_INFO_B("The cell is already occupied!"))
		return FALSE
	if(machine.stat == DEAD || !isturf(machine.loc) || isnotnull(machine.buckled))
		return FALSE
	var/obj/item/organ/internal/battery/battery = machine.get_working_organ(/decl/organ_function/power)
	if(isnull(battery?.cell))
		to_chat(user, SPAN_INFO("Without a working battery, [machine == user ? "you" : "[machine]"] can't be recharged."))
		return FALSE
	return TRUE

/obj/machinery/recharge_station/proc/insert_machine(mob/living/carbon/human/machine, mob/user)
	if(!can_insert(machine, user))
		return
	set_occupant(machine)
	add_fingerprint(user)
	if(machine == user)
		user.visible_message(
			SPAN_NOTICE("[user] climbs into \the [src]."),
			SPAN_NOTICE("You climb into \the [src].")
		)
	else
		user.visible_message(
			SPAN_NOTICE("[user] puts [machine] into \the [src]."),
			SPAN_NOTICE("You put [machine] into \the [src].")
		)