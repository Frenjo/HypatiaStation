/obj/machinery/optable
	name = "operating table"
	desc = "Used for advanced medical procedures."
	icon = 'icons/obj/surgery.dmi'
	icon_state = "table2-idle"
	density = TRUE
	anchored = TRUE

	power_usage = alist(
		USE_POWER_IDLE = 1,
		USE_POWER_ACTIVE = 5
	)

	var/mob/living/carbon/human/victim = null
	var/strapped = 0.0

	var/obj/machinery/computer/operating/computer = null

/obj/machinery/optable/New()
	..()
	for(dir in list(NORTH, EAST, SOUTH, WEST))
		computer = locate(/obj/machinery/computer/operating, get_step(src, dir))
		if(computer)
			computer.table = src
			break
//	spawn(100) //Wont the MC just call this process() before and at the 10 second mark anyway?
//		process()

/obj/machinery/optable/Destroy()
	if(computer?.table == src)
		computer.table = null
	computer = null
	victim = null
	return ..()

/obj/machinery/optable/ex_act(severity)
	switch(severity)
		if(EX_ACT_DEVASTATING)
			qdel(src)
			return
		if(EX_ACT_HEAVY)
			if(prob(50))
				qdel(src)
				return
		if(EX_ACT_LIGHT)
			if(prob(25))
				src.density = FALSE
		else
	return

/obj/machinery/optable/blob_act()
	if(prob(75))
		qdel(src)

/obj/machinery/optable/attack_paw(mob/user)
	if(usr.has_mutation(MUTATION_HULK))
		to_chat(usr, SPAN_INFO("You destroy the operating table."))
		visible_message(SPAN_WARNING("[usr] destroys the operating table!"))
		src.density = FALSE
		qdel(src)
	if(!(locate(/obj/machinery/optable, user.loc)))
		step(user, get_dir(user, src))
		if(user.loc == src.loc)
			user.layer = TURF_LAYER
			visible_message("The monkey hides under the table!")
	return

/obj/machinery/optable/attack_hand(mob/user)
	if(usr.has_mutation(MUTATION_HULK))
		to_chat(usr, SPAN_INFO("You destroy the table."))
		visible_message(SPAN_WARNING("[usr] destroys the operating table!"))
		src.density = FALSE
		qdel(src)
	return

/obj/machinery/optable/CanPass(atom/movable/mover, turf/target, height = 0, air_group = 0)
	if(air_group || height == 0)
		return TRUE

	if(istype(mover) && HAS_PASS_FLAGS(mover, PASS_FLAG_TABLE))
		return TRUE
	else
		return FALSE

/obj/machinery/optable/MouseDrop_T(obj/O, mob/user)
	if(!isitem(O) || user.get_active_hand() != O)
		return
	user.drop_item()
	if(O.loc != src.loc)
		step(O, get_dir(O, src))
	return

/obj/machinery/optable/proc/check_victim()
	if(locate(/mob/living/carbon/human, src.loc))
		var/mob/living/carbon/human/M = locate(/mob/living/carbon/human, src.loc)
		if(M.resting)
			src.victim = M
			icon_state = M.pulse ? "table2-active" : "table2-idle"
			return TRUE
	src.victim = null
	icon_state = "table2-idle"
	return FALSE

/obj/machinery/optable/process()
	check_victim()

/obj/machinery/optable/proc/take_victim(mob/living/carbon/C, mob/living/carbon/user)
	if(C == user)
		user.visible_message("[user] climbs on the operating table.","You climb on the operating table.")
	else
		visible_message(SPAN_WARNING("[C] has been laid on the operating table by [user]."), 3)
	C.client?.set_eye(src, EYE_PERSPECTIVE)
	C.resting = 1
	C.forceMove(loc)
	for(var/obj/O in src)
		O.forceMove(loc)
	src.add_fingerprint(user)
	if(ishuman(C))
		var/mob/living/carbon/human/H = C
		src.victim = H
		icon_state = H.pulse ? "table2-active" : "table2-idle"
	else
		icon_state = "table2-idle"

/obj/machinery/optable/verb/climb_on()
	set category = null
	set name = "Climb On Table"
	set src in oview(1)

	if(usr.stat || !usr.is_person() || usr.buckled() || usr.restrained())
		return

	if(src.victim)
		to_chat(usr, SPAN_INFO_B("The table is already occupied!"))
		return

	take_victim(usr, usr)

/obj/machinery/optable/attack_grab(obj/item/grab/grab, mob/user, mob/grabbed)
	if(!iscarbon(user) || !iscarbon(grabbed))
		return FALSE

	take_victim(grabbed, user)
	qdel(grab)
	return TRUE

// Returns TRUE if there's nobody on the table, otherwise tells the user why it can't be taken apart and returns FALSE.
/obj/machinery/optable/proc/can_disassemble(mob/user)
	if(locate(/mob/living/carbon) in loc)
		to_chat(user, SPAN_WARNING("\The [src] needs to be emptied first."))
		return FALSE
	return TRUE

/obj/machinery/optable/attack_tool(obj/item/tool, mob/user)
	if(iswrench(tool))
		if(!can_disassemble(user))
			return TRUE
		var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(wrench.do_job(tool, user, src, 5 SECONDS, SPAN_INFO("Now disassembling \the [src]...")) && can_disassemble(user))
			new /obj/item/table_parts/operating(loc)
			qdel(src)
		return TRUE

	return ..()

/obj/machinery/optable/attack_by(obj/item/I, mob/user)
	SHOULD_CALL_PARENT(FALSE) // This is hacky as fuck.

	user.drop_item()
	if(isnotnull(I?.loc))
		I.forceMove(loc)
	return TRUE