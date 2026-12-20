/*
 * Hive Recharger
 *
 * Quickly recharges and restocks whoever's inside, which can be a hivebot or any other cyborg.
 */
/decl/hive_blueprint/recharger
	structure_type = /obj/machinery/hive/recharger
	description = "Recharges whoever is inside, and slowly repairs them too once we've recovered Self-Repair."

	kit_cost = alist(/decl/material/steel = 15 MATERIAL_SHEETS, /decl/material/glass = 5 MATERIAL_SHEETS)

/obj/machinery/hive/recharger
	name = "hive recharger"
	desc = "An old recharging station. It looks like it was made for something smaller than a cyborg."
	icon_state = "hive_recharger"

	part_types = list(/obj/item/stock_part/capacitor, /obj/item/stock_part/manipulator)

	var/mob/living/silicon/robot/occupant = null
	var/recharge_rate = 150 // The same as a cyborg recharging station.

/obj/machinery/hive/recharger/Destroy()
	go_out()
	return ..()

/obj/machinery/hive/recharger/refresh_parts()
	. = ..()
	recharge_rate = initial(recharge_rate) * get_part_rating(/obj/item/stock_part/capacitor)

/obj/machinery/hive/recharger/needs_power()
	return isnotnull(occupant)

/obj/machinery/hive/recharger/update_icon()
	icon_state = isnotnull(occupant) && is_working() ? "hive_recharger-occupied" : "hive_recharger"

/obj/machinery/hive/recharger/process()
	if(isnotnull(occupant) && occupant.loc != src)
		occupant = null
		update_icon()
	if(isnotnull(occupant) && is_working())
		occupant.cell?.give(recharge_rate)
		occupant.model?.respawn_consumable(occupant)
		if(hive?.has_system(/decl/hive_system/self_repair))
			hive.repair_silicon(occupant, HIVE_PROCESS_TIME, get_part_rating(/obj/item/stock_part/manipulator))
	..()

/obj/machinery/hive/recharger/get_examine_text(mob/user)
	. = ..()
	if(isnotnull(occupant))
		. += SPAN_INFO("[occupant] is inside, with its power cell at [round(occupant.cell?.percent())]%.")

/obj/machinery/hive/recharger/get_ui_status()
	if(!is_working())
		return ..()
	return isnotnull(occupant) ? "In Use" : "Empty"

/obj/machinery/hive/recharger/get_ui_bars()
	. = ..()
	if(isnotnull(occupant?.cell))
		. += list(get_hive_bar("[occupant]'s power cell", occupant.cell.percent()))

/obj/machinery/hive/recharger/get_part_effect(part_type, rating)
	switch(part_type)
		if(/obj/item/stock_part/capacitor)
			return get_speed_text("Recharges", rating)
		if(/obj/item/stock_part/manipulator)
			return hive?.has_system(/decl/hive_system/self_repair) ? get_speed_text("Repairs", rating) : "Needs Self-Repair"

/obj/machinery/hive/recharger/allow_drop()
	return FALSE

/obj/machinery/hive/recharger/Bumped(atom/movable/mover)
	if(isrobot(mover))
		go_in(mover)

/obj/machinery/hive/recharger/relaymove(mob/user)
	if(!user.stat)
		go_out()

/obj/machinery/hive/recharger/proc/go_in(mob/living/silicon/robot/robby)
	if(robby.stat == DEAD || !Adjacent(robby))
		return
	if(isnotnull(occupant))
		to_chat(robby, SPAN_WARNING("\The [src] is already occupied."))
		return
	if(isnull(robby.cell))
		to_chat(robby, SPAN_WARNING("You don't have a power cell to recharge."))
		return
	robby.stop_pulling()
	robby.forceMove(src)
	robby.reset_view(src)
	occupant = robby
	add_fingerprint(robby)
	update_icon()

/obj/machinery/hive/recharger/proc/go_out()
	if(isnull(occupant))
		return
	occupant.forceMove(loc)
	occupant.reset_view(null)
	occupant = null
	update_icon()

/obj/machinery/hive/recharger/verb/enter()
	set category = null
	set name = "Enter Recharger"
	set src in oview(1)

	if(isrobot(usr) && !usr.incapacitated())
		go_in(usr)

/obj/machinery/hive/recharger/verb/eject()
	set category = null
	set name = "Eject Recharger"
	set src in oview(1)

	if(!usr.incapacitated())
		add_fingerprint(usr)
		go_out()