// Passenger Compartment
// Ported the passenger compartment from NSS Eternal along with the hoverpod. -Frenjo
/obj/item/mecha_equipment/passenger
	name = "exosuit passenger compartment"
	desc = "A mounted passenger compartment for exosuits. Rather cramped."
	icon_state = "passenger_compartment"

	matter_amounts = /datum/design/mechfab/equipment/general/passenger_compartment::materials
	origin_tech = /datum/design/mechfab/equipment/general/passenger_compartment::req_tech

	equip_cooldown = 2 SECONDS
	energy_drain = 10
	selectable = FALSE

	salvageable = FALSE

	var/mob/living/carbon/passenger = null
	var/door_locked = 1

/obj/item/mecha_equipment/passenger/Destroy()
	var/turf/T = GET_TURF(src)
	for_no_type_check(var/atom/movable/mover, src)
		mover.forceMove(T)
	return ..()

/obj/item/mecha_equipment/passenger/allow_drop()
	return FALSE

/obj/item/mecha_equipment/passenger/Exit(atom/movable/O)
	return FALSE

/obj/item/mecha_equipment/passenger/proc/move_inside(mob/user)
	if(isnotnull(chassis))
		chassis.visible_message(SPAN_INFO("\The [user] starts to climb into \the [chassis]."))

	if(do_after(user, 4 SECONDS, needhand = FALSE))
		if(isnull(passenger))
			user.forceMove(src)
			passenger = user
			update_equip_info()
			log_message("[user] boarded.")
			occupant_message(SPAN_INFO("\The [user] boarded."))
		else if(passenger != user)
			to_chat(user, SPAN_WARNING("[passenger] was faster. Try better next time, loser."))
	else
		to_chat(user, SPAN_INFO("You stop entering the exosuit."))

/obj/item/mecha_equipment/passenger/verb/eject()
	set category = "Exosuit Interface"
	set name = "Eject"
	set popup_menu = FALSE
	set src = usr.loc

	if(usr != passenger)
		return

	to_chat(passenger, SPAN_INFO("You climb out from \the [src]."))
	go_out()
	occupant_message(SPAN_INFO("\The [passenger] disembarked."))
	log_message("[passenger] disembarked.")
	add_fingerprint(usr)

/obj/item/mecha_equipment/passenger/proc/go_out()
	if(isnull(passenger))
		return
	passenger.forceMove(GET_TURF(src))
	passenger.reset_view()
	/*
	if(occupant.client)
		occupant.client.eye = occupant.client.mob
		occupant.client.perspective = MOB_PERSPECTIVE
	*/
	passenger = null
	update_equip_info()

/obj/item/mecha_equipment/passenger/attach()
	. = ..()
	if(isnotnull(chassis))
		chassis.verbs |= /obj/mecha/proc/move_inside_passenger

/obj/item/mecha_equipment/passenger/detach()
	if(isnotnull(passenger))
		occupant_message(SPAN_WARNING("Unable to detach \the [src] - equipment occupied."))
		return

	var/obj/mecha/M = chassis
	. = ..()
	if(isnotnull(M) && !(locate(/obj/item/mecha_equipment/passenger) in M))
		M.verbs.Remove(/obj/mecha/proc/move_inside_passenger)

/obj/item/mecha_equipment/passenger/get_ui_status()
	return isnull(passenger) ? "Empty" : "Occupied"

/obj/item/mecha_equipment/passenger/get_ui_rows()
	. = ..()
	. += get_ui_row("Passenger", passenger?.name || "None")
	. += get_ui_row("Exterior hatch", null, list(
		get_ui_button("Unlocked", alist("toggle_lock" = 1), !door_locked, "unlocked"),
		get_ui_button("Locked", alist("toggle_lock" = 1), door_locked, "locked")
	))

/obj/item/mecha_equipment/passenger/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(topic.has("toggle_lock"))
		door_locked = !door_locked
		occupant_message(SPAN_INFO("Passenger compartment hatch [door_locked ? "locked" : "unlocked"]."))
		if(isnotnull(chassis))
			chassis.visible_message(
				SPAN_INFO("The hatch on \the [chassis] [door_locked? "locks" : "unlocks"]."),
				SPAN_INFO("You hear something latching.")
			)

#define LOCKED 1
#define OCCUPIED 2
/obj/mecha/proc/move_inside_passenger()
	set category = null
	set name = "Enter Passenger Compartment"
	set src in oview(1)

	//check that usr can climb in
	if(usr.stat || !usr.is_person())
		return

	if(!usr.Adjacent(src))
		return

	if(!isturf(usr.loc))
		to_chat(usr, SPAN_WARNING("You can't reach the passenger compartment from here."))
		return

	if(iscarbon(usr))
		var/mob/living/carbon/C = usr
		if(C.handcuffed)
			to_chat(C, SPAN_WARNING("Kinda hard to climb in while handcuffed don't you think?"))
			return

	for(var/mob/living/simple/slime/M in range(1, usr))
		if(M.Victim == usr)
			to_chat(usr, SPAN_WARNING("You're too busy getting your life sucked out of you."))
			return

	//search for a valid passenger compartment
	var/feedback = 0 //for nicer user feedback
	for(var/obj/item/mecha_equipment/passenger/P in src)
		if(P.passenger)
			feedback |= OCCUPIED
			continue
		if(P.door_locked)
			feedback |= LOCKED
			continue

		//found a boardable compartment
		P.move_inside(usr)
		return

	//didn't find anything
	switch(feedback)
		if(OCCUPIED)
			to_chat(usr, SPAN_WARNING("The passenger compartment is already occupied!"))
		if(LOCKED)
			to_chat(usr, SPAN_WARNING("The passenger compartment hatch is locked!"))
		if(OCCUPIED|LOCKED)
			to_chat(usr, SPAN_WARNING("All of the passenger compartments are already occupied or locked!"))
		if(0)
			to_chat(usr, SPAN_WARNING("\The [src] doesn't have a passenger compartment."))
#undef LOCKED
#undef OCCUPIED
// END PORT -Frenjo