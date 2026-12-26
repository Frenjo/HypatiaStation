/////////////////////////////////////////
// SLEEPER CONSOLE
/////////////////////////////////////////

/obj/machinery/sleep_console
	name = "sleeper console"
	icon = 'icons/obj/Cryogenic2.dmi'
	icon_state = "sleeperconsole"
	anchored = TRUE //About time someone fixed this.
	density = FALSE

	machinery_flags = MACHINERY_FLAG_CAN_DISMANTLE
	board_path = /obj/item/circuitboard/sleep_console
	dismantling_type = /datum/component/construction/machinery/dismantling/computer

	var/orientation = WEST
	var/obj/machinery/sleeper/connected = null

/obj/machinery/sleep_console/initialise()
	. = ..()
	find_sleeper()

/obj/machinery/sleep_console/Destroy()
	connected = null
	return ..()

// Connects this to a sleeper on either side of it, and makes both of them face each other.
/obj/machinery/sleep_console/proc/find_sleeper()
	for(var/direction in list(orientation, turn(orientation, 180)))
		connected = locate(/obj/machinery/sleeper, get_step(src, direction))
		if(isnull(connected))
			continue
		orientation = direction
		icon_state = direction == EAST ? "sleeperconsole-r" : "sleeperconsole"
		connected.set_facing_right(direction == EAST)
		return

/obj/machinery/sleep_console/process()
	if(stat & (NOPOWER|BROKEN))
		return
	src.updateUsrDialog()
	return

/obj/machinery/sleep_console/ex_act(severity)
	switch(severity)
		if(EX_ACT_DEVASTATING)
			qdel(src)
			return
		if(EX_ACT_HEAVY)
			if(prob(50))
				qdel(src)
				return
		else
	return

/obj/machinery/sleep_console/attack_ai(mob/user)
	return src.attack_hand(user)

/obj/machinery/sleep_console/attack_hand(mob/user)
	if(..())
		return
	if(src.connected)
		var/mob/living/occupant = src.connected.occupant
		var/dat = "<font color='blue'><B>Occupant Statistics:</B></FONT><BR>"
		if(occupant)
			var/t1
			switch(occupant.stat)
				if(0)
					t1 = "Conscious"
				if(1)
					t1 = "<font color='blue'>Unconscious</font>"
				if(2)
					t1 = "<font color='red'>*dead*</font>"
				else
			dat += "[(occupant.health > 50 ? "<font color='blue'>" : "<font color='red'>")]\tHealth %: [occupant.health] ([t1])</FONT><BR>"
			if(iscarbon(occupant))
				var/mob/living/carbon/C = occupant
				dat += "[(C.pulse == PULSE_NONE || C.pulse == PULSE_THREADY ? "<font color='red'>" : "<font color='blue'>")]\t-Pulse, bpm: [C.get_pulse(GETPULSE_TOOL)]</FONT><BR>"
			dat += "[(occupant.getBruteLoss() < 60 ? "<font color='blue'>" : "<font color='red'>")]\t-Brute Damage %: [occupant.getBruteLoss()]</FONT><BR>"
			dat += "[(occupant.getOxyLoss() < 60 ? "<font color='blue'>" : "<font color='red'>")]\t-Respiratory Damage %: [occupant.getOxyLoss()]</FONT><BR>"
			dat += "[(occupant.getToxLoss() < 60 ? "<font color='blue'>" : "<font color='red'>")]\t-Toxin Content %: [occupant.getToxLoss()]</FONT><BR>"
			dat += "[(occupant.getFireLoss() < 60 ? "<font color='blue'>" : "<font color='red'>")]\t-Burn Severity %: [occupant.getFireLoss()]</FONT><BR>"
			var/paralysis_time = occupant.get_status_effect_time(/datum/status_effect/incapacitating/paralysed)
			dat += "<HR>Paralysis Summary %: [round(paralysis_time / STATUS_STEP)] ([round(paralysis_time / (1 SECOND))] seconds left!)<BR>"
			if(occupant.reagents)
				for(var/chemical in connected.available_chemicals)
					dat += "[connected.available_chemicals[chemical]]: [occupant.reagents.get_reagent_amount(chemical)] units<br>"
			dat += "<A href='byond://?src=\ref[src];refresh=1'>Refresh Meter Readings</A><BR>"
			if(src.connected.beaker)
				dat += "<HR><A href='byond://?src=\ref[src];removebeaker=1'>Remove Beaker</A><BR>"
				var/beaker_space = src.connected.beaker.reagents.maximum_volume - src.connected.beaker.reagents.total_volume
				if(src.connected.filtering)
					dat += "<A href='byond://?src=\ref[src];togglefilter=1'>Stop Dialysis</A><BR>"
					dat += "Output Beaker has [beaker_space] units of free space remaining<BR><HR>"
				else
					dat += "<HR><A href='byond://?src=\ref[src];togglefilter=1'>Start Dialysis</A><BR>"
					dat += "Output Beaker has [beaker_space] units of free space remaining<BR><HR>"
			else
				dat += "<HR>No Dialysis Output Beaker is present.<BR><HR>"

			for(var/chemical in connected.available_chemicals)
				dat += "Inject [connected.available_chemicals[chemical]]: "
				for(var/amount in connected.amounts)
					dat += "<a href='byond://?src=\ref[src];chemical=[chemical];amount=[amount]'>[amount] units</a><br> "


			dat += "<HR><A href='byond://?src=\ref[src];ejectify=1'>Eject Patient</A>"
		else
			dat += "The sleeper is empty."
		SHOW_BROWSER(user, dat, "window=sleeper;size=400x500")
		onclose(user, "sleeper")
	return

/obj/machinery/sleep_console/Topic(href, href_list)
	if(..())
		return
	if((usr.contents.Find(src) || (in_range(src, usr) && isturf(loc))) || issilicon(usr))
		usr.set_machine(src)
		if(isnull(connected))
			updateUsrDialog()
			return
		if(href_list["chemical"])
			if(src.connected)
				if(src.connected.occupant)
					if(src.connected.occupant.stat == DEAD)
						to_chat(usr, SPAN_DANGER("This person has no life for to preserve anymore. Take them to a department capable of reanimating them."))
					else if(src.connected.occupant.health > 0 || text2path(href_list["chemical"]) == /datum/reagent/inaprovaline)
						src.connected.inject_chemical(usr, text2path(href_list["chemical"]), text2num(href_list["amount"]))
					else
						to_chat(usr, SPAN_DANGER("This person is not in good enough condition for sleepers to be effective! Use another means of treatment, such as cryogenics!"))
					src.updateUsrDialog()
		if(href_list["refresh"])
			src.updateUsrDialog()
		if(href_list["removebeaker"])
			src.connected.remove_beaker()
			src.updateUsrDialog()
		if(href_list["togglefilter"])
			src.connected.toggle_filter()
			src.updateUsrDialog()
		if(href_list["ejectify"])
			src.connected.eject()
			src.updateUsrDialog()
		src.add_fingerprint(usr)
	return


/obj/machinery/sleep_console/power_change()
	return
	// no change - sleeper works without power (you just can't inject more)

/obj/machinery/sleep_console/right
	icon_state = "sleeperconsole-r"
	orientation = EAST

/////////////////////////////////////////
// THE SLEEPER ITSELF
/////////////////////////////////////////

/obj/machinery/sleeper
	name = "sleeper"
	icon = 'icons/obj/Cryogenic2.dmi'
	icon_state = "sleeper_0"
	density = TRUE
	anchored = TRUE

	machinery_flags = MACHINERY_FLAG_HAS_PANEL | MACHINERY_FLAG_CAN_DISMANTLE
	board_path = /obj/item/circuitboard/sleeper

	var/idle_icon_state = "sleeper_0"
	var/active_icon_state = "sleeper_1"

	var/mob/living/carbon/human/occupant = null
	var/available_chemicals = list(
		/datum/reagent/inaprovaline = "Inaprovaline",
		/datum/reagent/toxin/soporific = "Soporific",
		/datum/reagent/paracetamol = "Paracetamol",
		/datum/reagent/dylovene = "Dylovene",
		/datum/reagent/dexalin = "Dexalin"
	)
	var/amounts = list(5, 10)
	var/obj/item/reagent_holder/glass/beaker = null
	var/filtering = 0

/obj/machinery/sleeper/New()
	..()
	beaker = new /obj/item/reagent_holder/glass/beaker/large(src)

/obj/machinery/sleeper/initialise()
	. = ..()
	for(var/direction in list(EAST, WEST))
		var/obj/machinery/sleep_console/console = locate(/obj/machinery/sleep_console, get_step(src, direction))
		if(isnotnull(console) && isnull(console.connected))
			console.find_sleeper()

/obj/machinery/sleeper/Destroy()
	for(var/obj/machinery/sleep_console/console in orange(1, src))
		if(console.connected == src)
			console.connected = null
	go_out()
	beaker = null
	return ..()

/obj/machinery/sleeper/take_frame_parts(atom/frame, keep_inside = TRUE)
	QDEL_NULL(beaker) // Only the ones on the map start with a beaker.
	return ..()

/obj/machinery/sleeper/can_dismantle(mob/user)
	if(isnotnull(occupant))
		to_chat(user, SPAN_WARNING("\The [src] needs to be emptied first."))
		return FALSE
	return ..()

// Changes which side of the sleeper its console is on.
/obj/machinery/sleeper/proc/set_facing_right(facing_right)
	idle_icon_state = facing_right ? "sleeper_0-r" : "sleeper_0"
	active_icon_state = facing_right ? "sleeper_1-r" : "sleeper_1"
	icon_state = isnull(occupant) ? idle_icon_state : active_icon_state

/obj/machinery/sleeper/allow_drop()
		return FALSE

/obj/machinery/sleeper/process()
	if(filtering > 0)
		if(beaker)
			if(beaker.reagents.total_volume < beaker.reagents.maximum_volume)
				src.occupant.vessel.trans_to(beaker, 1)
				for_no_type_check(var/datum/reagent/x, occupant.reagents.reagent_list)
					src.occupant.reagents.trans_to(beaker, 3)
					src.occupant.vessel.trans_to(beaker, 1)
	src.updateUsrDialog()
	return

/obj/machinery/sleeper/blob_act()
	if(prob(75))
		var/list/contained = list(occupant, beaker)
		go_out()
		beaker?.forceMove(loc)
		for(var/atom/movable/mover in contained)
			mover.blob_act()
		qdel(src)
	return

/obj/machinery/sleeper/attack_grab(obj/item/grab/grab, mob/user, mob/grabbed)
	if(isnotnull(occupant))
		to_chat(user, SPAN_INFO_B("\The [src] is already occupied!"))
		return TRUE
	for(var/mob/living/simple/slime/S in range(1, grabbed))
		if(S.Victim == grabbed)
			to_chat(user, "[grabbed] will not fit into \the [src] because they have a slime latched onto their head.")
			return TRUE

	visible_message("[user] starts putting [grabbed] into the sleeper.")
	if(!do_after(user, 2 SECONDS))
		return TRUE
	if(isnotnull(occupant))
		to_chat(user, SPAN_INFO_B("\The [src] is already occupied!"))
		return TRUE
	if(isnull(grab) || isnull(grabbed))
		return TRUE

	grabbed.client?.set_eye(src, EYE_PERSPECTIVE)
	grabbed.forceMove(src)
	occupant = grabbed
	icon_state = active_icon_state
	to_chat(grabbed, SPAN_INFO_B("You feel cool air surround you. You go numb as your senses turn inward."))
	add_fingerprint(user)
	qdel(grab)
	return TRUE

/obj/machinery/sleeper/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/reagent_holder/glass))
		var/obj/item/reagent_holder/glass/G = I
		if(isnotnull(beaker))
			to_chat(user, SPAN_WARNING("\The [src] has a beaker already."))
			return TRUE
		beaker = G
		user.drop_item()
		G.forceMove(src)
		user.visible_message(
			"[user] adds \a [G] to \the [src]!",
			"You add \a [G] to \the [src]!"
		)
		updateUsrDialog()
		return TRUE
	return ..()

/obj/machinery/sleeper/ex_act(severity)
	if(filtering)
		toggle_filter()
	switch(severity)
		if(EX_ACT_HEAVY)
			if(prob(50))
				return
		if(EX_ACT_LIGHT)
			if(prob(75))
				return
	beaker?.forceMove(loc)
	qdel(src) // This lets the occupant out.

/obj/machinery/sleeper/emp_act(severity)
	if(filtering)
		toggle_filter()
	if(stat & (BROKEN|NOPOWER))
		..(severity)
		return
	if(occupant)
		go_out()
	..(severity)

/obj/machinery/sleeper/alter_health(mob/living/M)
	if(M.health > 0)
		if(M.getOxyLoss() >= 10)
			var/amount = max(0.15, 1)
			M.adjustOxyLoss(-amount)
		else
			M.adjustOxyLoss(-12)
		M.updatehealth()
	M.AdjustParalysis(-4)
	M.AdjustWeakened(-4)
	M.AdjustStunned(-4)
	M.Paralyse(1)
	M.Weaken(1)
	M.Stun(1)
	if(M.reagents.get_reagent_amount(/datum/reagent/inaprovaline) < 5)
		M.reagents.add_reagent(/datum/reagent/inaprovaline, 5)
	return

/obj/machinery/sleeper/proc/toggle_filter()
	if(filtering)
		filtering = 0
	else
		filtering = 1

/obj/machinery/sleeper/proc/go_out()
	if(filtering)
		toggle_filter()
	if(!src.occupant)
		return
	occupant.client?.set_eye(occupant, MOB_PERSPECTIVE)
	occupant.forceMove(loc)
	src.occupant = null
	icon_state = idle_icon_state

/obj/machinery/sleeper/proc/inject_chemical(mob/living/user, chemical, amount)
	if(!(chemical in available_chemicals))
		return
	if(src.occupant && src.occupant.reagents)
		if(src.occupant.reagents.get_reagent_amount(chemical) + amount <= 20)
			src.occupant.reagents.add_reagent(chemical, amount)
			to_chat(user, "Occupant now has [src.occupant.reagents.get_reagent_amount(chemical)] units of [available_chemicals[chemical]] in his/her bloodstream.")
			return
	to_chat(user, "There's no occupant in the sleeper or the subject has too many chemicals!")
	return

/obj/machinery/sleeper/proc/check(mob/living/user)
	if(src.occupant)
		to_chat(user, SPAN_INFO_B("Occupant ([src.occupant]) Statistics:"))
		var/t1
		switch(src.occupant.stat)
			if(0.0)
				t1 = "Conscious"
			if(1.0)
				t1 = "Unconscious"
			if(2.0)
				t1 = "*dead*"
			else // Redundant else statement with no content? Won't touch it in case I break something. -Frenjo

		to_chat(user, "[(src.occupant.health > 50 ? "<font color='blue'>" : "<font color='red'>")]\t Health %: [src.occupant.health] ([t1])")
		to_chat(user, "[(src.occupant.bodytemperature > 50 ? "<font color='blue'>" : "<font color='red'>")]\t -Core Temperature: [src.occupant.bodytemperature-T0C]&deg;C ([src.occupant.bodytemperature*1.8-459.67]&deg;F)</FONT><BR>")
		to_chat(user, "[(src.occupant.getBruteLoss() < 60 ? "<font color='blue'>" : "<font color='red'>")]\t -Brute Damage %: [src.occupant.getBruteLoss()]")
		to_chat(user, "[(src.occupant.getOxyLoss() < 60 ? "<font color='blue'>" : "<font color='red'>")]\t -Respiratory Damage %: [src.occupant.getOxyLoss()]")
		to_chat(user, "[(src.occupant.getToxLoss() < 60 ? "<font color='blue'>" : "<font color='red'>")]\t -Toxin Content %: [src.occupant.getToxLoss()]")
		to_chat(user, "[(src.occupant.getFireLoss() < 60 ? "<font color='blue'>" : "<font color='red'>")]\t -Burn Severity %: [src.occupant.getFireLoss()]")
		to_chat(user, SPAN_INFO("Expected time till occupant can safely awake: (note: If health is below 20% these times are inaccurate.)"))
		to_chat(user, SPAN_INFO("\t [round(occupant.get_status_effect_time(/datum/status_effect/incapacitating/paralysed) / (1 SECOND))] second\s (if around 1 or 2 the sleeper is keeping them asleep.)"))
		if(src.beaker)
			to_chat(user, SPAN_INFO("\t Dialysis Output Beaker has [src.beaker.reagents.maximum_volume - src.beaker.reagents.total_volume] of free space remaining."))
		else
			to_chat(user, SPAN_INFO("No Dialysis Output Beaker loaded."))
	else
		to_chat(user, SPAN_INFO("There is no one inside!"))
	return

/obj/machinery/sleeper/verb/eject()
	set category = null
	set name = "Eject Sleeper"
	set src in oview(1)

	if(usr.stat != CONSCIOUS)
		return
	src.go_out()
	add_fingerprint(usr)
	return

/obj/machinery/sleeper/verb/remove_beaker()
	set category = null
	set name = "Remove Beaker"
	set src in oview(1)

	if(usr.stat != CONSCIOUS)
		return
	if(beaker)
		filtering = 0
		beaker.forceMove(usr.loc)
		beaker = null
	add_fingerprint(usr)
	return

/obj/machinery/sleeper/verb/move_inside()
	set category = null
	set name = "Enter Sleeper"
	set src in oview(1)

	if(usr.stat != CONSCIOUS || !(ishuman(usr) || isprimitive(usr)))
		return

	if(src.occupant)
		to_chat(usr, SPAN_INFO_B("The sleeper is already occupied!"))
		return

	for(var/mob/living/simple/slime/M in range(1, usr))
		if(M.Victim == usr)
			to_chat(usr, "You're too busy getting your life sucked out of you.")
			return

	visible_message("[usr] starts climbing into the sleeper.", 3)
	if(do_after(usr, 20))
		if(src.occupant)
			to_chat(usr, SPAN_INFO_B("The sleeper is already occupied!"))
			return
		usr.stop_pulling()
		usr.client.set_eye(src, EYE_PERSPECTIVE)
		usr.forceMove(src)
		src.occupant = usr
		icon_state = active_icon_state

		to_chat(usr, SPAN_INFO_B("You feel cool air surround you. You go numb as your senses turn inward."))

		src.add_fingerprint(usr)
		return
	return

/obj/machinery/sleeper/right
	icon_state = "sleeper_0-r"

	idle_icon_state = "sleeper_0-r"
	active_icon_state = "sleeper_1-r"