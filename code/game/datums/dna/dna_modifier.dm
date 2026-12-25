#define DNA_BLOCK_SIZE 3

// Buffer datatype flags.
#define DNA2_BUF_UI 1
#define DNA2_BUF_UE 2
#define DNA2_BUF_SE 4

//list("data" = null, "owner" = null, "label" = null, "type" = null, "ue" = 0),
/datum/dna2/record
	var/datum/dna/dna = null
	var/types = 0
	var/name = "Empty"

	// Stuff for cloners
	var/id = null
	var/implant = null
	var/ckey = null
	var/mind = null

/datum/dna2/record/proc/GetData()
	var/list/ser = list("data" = null, "owner" = null, "label" = null, "type" = null, "ue" = 0)
	if(dna)
		ser["ue"] = (types & DNA2_BUF_UE) == DNA2_BUF_UE
		if(types & DNA2_BUF_SE)
			ser["data"] = dna.SE
		else
			ser["data"] = dna.UI
		ser["owner"] = src.dna.real_name
		ser["label"] = name
		if(types & DNA2_BUF_UI)
			ser["type"] = "ui"
		else
			ser["type"] = "se"
	return ser

/////////////////////////// DNA MACHINES
/obj/machinery/dna_scannernew
	name = "\improper DNA modifier"
	desc = "It scans DNA structures."
	icon = 'icons/obj/Cryogenic2.dmi'
	icon_state = "scanner_0"
	density = TRUE
	anchored = TRUE

	machinery_flags = MACHINERY_FLAG_HAS_PANEL | MACHINERY_FLAG_CAN_DISMANTLE
	board_path = /obj/item/circuitboard/clonescanner

	power_usage = alist(
		USE_POWER_IDLE = 50,
		USE_POWER_ACTIVE = 300
	)

	var/locked = 0
	var/mob/living/carbon/occupant = null
	var/obj/item/reagent_holder/glass/beaker = null

/obj/machinery/dna_scannernew/Destroy()
	for(var/obj/machinery/computer/scan_consolenew/console in orange(1, src))
		if(console.connected == src)
			console.connected = null
	for(var/obj/machinery/computer/cloning/console in orange(1, src))
		if(console.scanner == src)
			console.scanner = null
	occupant = null
	beaker = null
	return ..()

/obj/machinery/dna_scannernew/can_dismantle(mob/user)
	if(isnotnull(occupant))
		to_chat(user, SPAN_WARNING("\The [src] needs to be emptied first."))
		return FALSE
	return ..()

/obj/machinery/dna_scannernew/allow_drop()
	return FALSE

/obj/machinery/dna_scannernew/relaymove(mob/user)
	if(user.stat)
		return
	src.go_out()
	return

/obj/machinery/dna_scannernew/verb/eject()
	set category = null
	set name = "Eject DNA Scanner"
	set src in oview(1)

	if(usr.stat != CONSCIOUS)
		return

	eject_occupant()

	add_fingerprint(usr)
	return

/obj/machinery/dna_scannernew/proc/eject_occupant()
	src.go_out()
	var/turf/T = GET_TURF(src)
	for(var/obj/O in src)
		if((!istype(O, /obj/item/reagent_holder)) && (!istype(O, /obj/item/circuitboard/clonescanner)) && (!istype(O, /obj/item/stock_part)) && (!iscable(O)))
			O.forceMove(T) //Ejects items that manage to get in there (exluding the components)
	if(!occupant)
		for(var/mob/M in src)//Failsafe so you can get mobs out
			M.forceMove(T)

/obj/machinery/dna_scannernew/verb/move_inside()
	set category = null
	set name = "Enter DNA Scanner"
	set src in oview(1)

	if(usr.stat != CONSCIOUS)
		return
	if(!ishuman(usr) && !isprimitive(usr)) //Make sure they're a mob that has dna
		to_chat(usr, SPAN_INFO("Try as you might, you can not climb up into the scanner."))
		return
	if(src.occupant)
		to_chat(usr, SPAN_INFO_B("The scanner is already occupied!"))
		return
	if(usr.abiotic())
		to_chat(usr, SPAN_INFO_B("Subject cannot have abiotic items on."))
		return
	usr.stop_pulling()
	usr.client.set_eye(src, EYE_PERSPECTIVE)
	usr.forceMove(src)
	src.occupant = usr
	src.icon_state = "scanner_1"
	src.add_fingerprint(usr)
	return

/obj/machinery/dna_scannernew/attack_grab(obj/item/grab/grab, mob/user, mob/grabbed)
	if(isnotnull(occupant))
		to_chat(usr, SPAN_WARNING("The scanner is already occupied!"))
		return TRUE
	if(grabbed.abiotic())
		to_chat(usr, SPAN_WARNING("Subject cannot have abiotic items on."))
		return TRUE

	put_in(grabbed)
	add_fingerprint(user)
	qdel(grab)
	return TRUE

/obj/machinery/dna_scannernew/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/reagent_holder/glass))
		if(isnotnull(beaker))
			to_chat(user, SPAN_WARNING("A beaker is already loaded into the machine."))
			return TRUE
		beaker = I
		user.drop_item()
		I.forceMove(src)
		user.visible_message(
			SPAN_INFO("[user] adds \a [I] to \the [src]!"),
			SPAN_INFO("You add \a [I] to \the [src]!")
		)
		return TRUE

	return ..()

/obj/machinery/dna_scannernew/proc/put_in(mob/M)
	M.client?.set_eye(src, EYE_PERSPECTIVE)
	M.forceMove(src)
	src.occupant = M
	src.icon_state = "scanner_1"

	// search for ghosts, if the corpse is empty and the scanner is connected to a cloner
	if(locate(/obj/machinery/computer/cloning, get_step(src, NORTH)) \
		|| locate(/obj/machinery/computer/cloning, get_step(src, SOUTH)) \
		|| locate(/obj/machinery/computer/cloning, get_step(src, EAST)) \
		|| locate(/obj/machinery/computer/cloning, get_step(src, WEST)))

		if(!M.client && M.mind)
			for(var/mob/dead/ghost/ghost in GLOBL.player_list)
				if(ghost.mind == M.mind)
					to_chat(ghost, "<b><font color = #330033><font size = 3>Your corpse has been placed into a cloning scanner. Return to your body if you want to be resurrected/cloned!</b> (Verbs -> Ghost -> Re-enter corpse)</font color>")
					break
	return

/obj/machinery/dna_scannernew/proc/go_out()
	if((!(src.occupant) || src.locked))
		return
	occupant.client?.set_eye(occupant, MOB_PERSPECTIVE)
	occupant.forceMove(loc)
	src.occupant = null
	src.icon_state = "scanner_0"
	return

/obj/machinery/dna_scannernew/ex_act(severity)
	switch(severity)
		if(EX_ACT_HEAVY)
			if(prob(50))
				return
		if(EX_ACT_LIGHT)
			if(prob(75))
				return
	eject_occupant()
	occupant?.forceMove(loc) // They could be locked in.
	beaker?.forceMove(loc)
	qdel(src)


/obj/machinery/dna_scannernew/blob_act()
	if(prob(75))
		for_no_type_check(var/atom/movable/mover, src)
			mover.forceMove(loc)
		qdel(src)

/obj/machinery/computer/scan_consolenew
	name = "DNA modifier access console"
	desc = "Scand DNA."
	icon_state = "scanner"
	density = TRUE
	anchored = TRUE
	board_path = /obj/item/circuitboard/scan_consolenew

	power_usage = alist(
		USE_POWER_IDLE = 10,
		USE_POWER_ACTIVE = 400
	)

	var/selected_ui_block = 1.0
	var/selected_ui_subblock = 1.0
	var/selected_se_block = 1.0
	var/selected_se_subblock = 1.0
	var/selected_ui_target = 1
	var/selected_ui_target_hex = 1
	var/radiation_duration = 2.0
	var/radiation_intensity = 1.0
	var/list/datum/dna2/record/buffers[3]
	var/irradiating = 0
	var/injector_ready = 0	//Quick fix for issue 286 (screwdriver the screen twice to restore injector)	-Pete
	var/obj/machinery/dna_scannernew/connected = null
	var/obj/item/disk/cloning_data/disk = null
	var/selected_menu_key = null
	var/waiting_for_user_input = 0 // Fix for #274 (Mash create block injector without answering dialog to make unlimited injectors) - N3X

/obj/machinery/computer/scan_consolenew/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/disk/cloning_data)) //INSERT SOME diskS
		if(isnotnull(disk))
			to_chat(user, SPAN_WARNING("There is already a disk inserted."))
			return TRUE
		user.drop_item()
		I.forceMove(src)
		disk = I
		user.visible_message(
			SPAN_INFO("[user] inserts \the [I] into \the [src]."),
			SPAN_INFO("You insert \the [I] into \the [src].")
		)
		global.PCnanoui.update_uis(src) // update all UIs attached to src
		return TRUE

	return ..()

/obj/machinery/computer/scan_consolenew/ex_act(severity)
	switch(severity)
		if(EX_ACT_DEVASTATING)
			qdel(src)
			return
		if(EX_ACT_HEAVY)
			if (prob(50))
				qdel(src)
				return
		else
	return

/obj/machinery/computer/scan_consolenew/blob_act()
	if(prob(75))
		qdel(src)

/obj/machinery/computer/scan_consolenew/power_change()
	if(stat & BROKEN)
		icon_state = "broken"
	else if(powered())
		icon_state = initial(icon_state)
		stat &= ~NOPOWER
	else
		spawn(rand(0, 15))
			if(powered()) // It could have come back by now.
				return
			src.icon_state = "c_unpowered"
			stat |= NOPOWER

/obj/machinery/computer/scan_consolenew/New()
	..()
	for(var/i = 0; i < 3; i++)
		buffers[i + 1]=new /datum/dna2/record
	spawn(255)
		injector_ready = 1

// Connects to the first DNA modifier that's next to this, if there is one.
/obj/machinery/computer/scan_consolenew/proc/find_scanner()
	for(var/direction in list(NORTH, EAST, SOUTH, WEST))
		connected = locate(/obj/machinery/dna_scannernew, get_step(src, direction))
		if(isnotnull(connected))
			return

/obj/machinery/computer/scan_consolenew/proc/all_dna_blocks(list/buffer)
	. = list()
	for(var/i in 1 to length(buffer))
		. += "[i]:[EncodeDNABlock(buffer[i])]"

/obj/machinery/computer/scan_consolenew/proc/setInjectorBlock(obj/item/dnainjector/I, blk, datum/dna2/record/buffer)
	var/pos = findtext(blk, ":")
	if(!pos)
		return FALSE
	var/id = text2num(copytext(blk, 1, pos))
	if(!id)
		return FALSE
	I.block = id
	I.buf = buffer
	return TRUE

/*
/obj/machinery/computer/scan_consolenew/process() //not really used right now
	if(stat & (NOPOWER|BROKEN))
		return
	if (!( src.status )) //remove this
		return
	return
*/
/obj/machinery/computer/scan_consolenew/attack_paw(mob/user)
	ui_interact(user)

/obj/machinery/computer/scan_consolenew/attack_ai(mob/user)
	src.add_hiddenprint(user)
	ui_interact(user)

/obj/machinery/computer/scan_consolenew/attack_hand(mob/user)
	if(!..())
		ui_interact(user)

 /**
  * The ui_interact proc is used to open and update Nano UIs
  * If ui_interact is not used then the UI will not update correctly
  * ui_interact is currently defined for /atom/movable (which is inherited by /obj and /mob)
  *
  * @param user /mob The mob who is interacting with this ui
  * @param ui_key string A string key to use for this ui. Allows for multiple unique uis on one obj/mob (defaut value "main")
  * @param ui /datum/nanoui This parameter is passed by the nanoui process() proc when updating an open ui
  *
  * @return nothing
  */
/obj/machinery/computer/scan_consolenew/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null)
	if(isnull(connected)) // It could have been built or rebuilt since the last time.
		find_scanner()
	if(isnull(connected))
		to_chat(user, SPAN_WARNING("\The [src] isn't connected to a DNA modifier."))
		ui?.close()
		return
	if(user == connected.occupant || user.stat)
		return

	// this is the data which will be sent to the ui
	var/alist/data = alist(
		"selectedMenuKey" = selected_menu_key,
		"locked" = src.connected.locked,
		"hasOccupant" = isnotnull(connected.occupant),

		"isInjectorReady" = injector_ready,

		"hasDisk" = isnotnull(disk),

		"radiationIntensity" = radiation_intensity,
		"radiationDuration" = radiation_duration,
		"irradiating" = irradiating,

		"dnaBlockSize" = DNA_BLOCK_SIZE,
		"selectedUIBlock" = selected_ui_block,
		"selectedUISubBlock" = selected_ui_subblock,
		"selectedSEBlock" = selected_se_block,
		"selectedSESubBlock" = selected_se_subblock,
		"selectedUITarget" = selected_ui_target,
		"selectedUITargetHex" = selected_ui_target_hex,
	)

	var/alist/diskData = alist()
	if(!disk || !disk.buf)
		diskData["data"] = null
		diskData["owner"] = null
		diskData["label"] = null
		diskData["type"] = null
		diskData["ue"] = null
	else
		diskData = disk.buf.GetData()
	data["disk"] = diskData

	var/list/new_buffers = list()
	for_no_type_check(var/datum/dna2/record/buf, buffers)
		new_buffers += list(buf.GetData())
	data["buffers"] = new_buffers

	var/alist/occupant_data
	if(isnull(connected.occupant) || isnull(connected.occupant.dna))
		occupant_data = alist(
			"name" = null,
			"stat" = null,
			"isViableSubject" = null,
			"health" = null,
			"maxHealth" = null,
			"minHealth" = null,
			"uniqueEnzymes" = null,
			"uniqueIdentity" = null,
			"structuralEnzymes" = null,
			"radiationLevel" = null
		)
	else
		var/is_viable_subject = connected.occupant.has_usable_dna()
		occupant_data = alist(
			"name" = connected.occupant.name,
			"stat" = connected.occupant.stat,
			"isViableSubject" = is_viable_subject,
			"health" = connected.occupant.health,
			"maxHealth" = connected.occupant.maxHealth,
			"minHealth" = CONFIG_GET(/decl/configuration_entry/health_threshold_dead),
			"uniqueEnzymes" = connected.occupant.dna.unique_enzymes,
			"uniqueIdentity" = connected.occupant.dna.uni_identity,
			"structuralEnzymes" = connected.occupant.dna.struc_enzymes,
			"radiationLevel" = connected.occupant.radiation
		)
	data["occupant"] = occupant_data

	var/has_beaker = isnotnull(connected.beaker)
	data["isBeakerLoaded"] = has_beaker
	data["beakerVolume"] = 0
	if(has_beaker)
		data["beakerLabel"] = connected.beaker.label_text ? connected.beaker.label_text : null
		if(connected.beaker.reagents && length(connected.beaker.reagents.reagent_list))
			for_no_type_check(var/datum/reagent/R, connected.beaker.reagents.reagent_list)
				data["beakerVolume"] += R.volume

	// update the ui if it exists, returns null if no ui is passed/found
	ui = global.PCnanoui.try_update_ui(user, src, ui_key, ui, data)
	if(isnull(ui))
		// the ui does not exist, so we'll create a new() one
		// for a list of parameters and their descriptions see the code docs in \code\modules\nano\nanoui.dm
		ui = new /datum/nanoui(user, src, ui_key, "dna_modifier.tmpl", "DNA Modifier Console", 660, 700)
		// when the ui is first opened this is the data it will use
		ui.set_initial_data(data)
		// open the new ui window
		ui.open()
		// auto update every Master Controller tick
		ui.set_auto_update()

/obj/machinery/computer/scan_consolenew/can_handle_topic(mob/user)
	. = ..()
	if(!.)
		return
	if(!isturf(user.loc))
		return FALSE // don't update uis
	if(!src || !src.connected)
		return FALSE // don't update uis
	if(irradiating) // Make sure that it isn't already irradiating someone...
		return FALSE // don't update uis

/obj/machinery/computer/scan_consolenew/Topic(href, href_list)
	. = ..()

	if(href_list["selectMenuKey"])
		selected_menu_key = href_list["selectMenuKey"]
		return TRUE // return TRUE forces an update to all Nano uis attached to src

	if(href_list["toggleLock"])
		if((src.connected && src.connected.occupant))
			src.connected.locked = !( src.connected.locked )
		return TRUE // return TRUE forces an update to all Nano uis attached to src

	if(href_list["pulseRadiation"])
		if(!connected.occupant?.has_usable_dna())
			return FALSE

		irradiating = src.radiation_duration
		var/lock_state = src.connected.locked
		src.connected.locked = 1//lock it
		global.PCnanoui.update_uis(src) // update all UIs attached to src

		sleep(10 * src.radiation_duration) // sleep for radiation_duration seconds

		irradiating = 0

		if(!src.connected.occupant)
			return TRUE // return TRUE forces an update to all Nano uis attached to src

		if(prob(95))
			if(prob(75))
				randmutb(src.connected.occupant)
			else
				randmuti(src.connected.occupant)
		else
			if(prob(95))
				randmutg(src.connected.occupant)
			else
				randmuti(src.connected.occupant)

		src.connected.occupant.radiation += ((src.radiation_intensity * 3) + src.radiation_duration * 3)
		src.connected.locked = lock_state
		return TRUE // return TRUE forces an update to all Nano uis attached to src

	if(href_list["radiationDuration"])
		if(text2num(href_list["radiationDuration"]) > 0)
			if(src.radiation_duration < 20)
				src.radiation_duration += 2
		else
			if(src.radiation_duration > 2)
				src.radiation_duration -= 2
		return TRUE // return TRUE forces an update to all Nano uis attached to src

	if(href_list["radiationIntensity"])
		if(text2num(href_list["radiationIntensity"]) > 0)
			if(src.radiation_intensity < 10)
				src.radiation_intensity++
		else
			if(src.radiation_intensity > 1)
				src.radiation_intensity--
		return TRUE // return TRUE forces an update to all Nano uis attached to src

	////////////////////////////////////////////////////////

	if(href_list["changeUITarget"] && text2num(href_list["changeUITarget"]) > 0)
		if(src.selected_ui_target < 15)
			src.selected_ui_target++
			src.selected_ui_target_hex = src.selected_ui_target
			switch(selected_ui_target)
				if(10)
					src.selected_ui_target_hex = "A"
				if(11)
					src.selected_ui_target_hex = "B"
				if(12)
					src.selected_ui_target_hex = "C"
				if(13)
					src.selected_ui_target_hex = "D"
				if(14)
					src.selected_ui_target_hex = "E"
				if(15)
					src.selected_ui_target_hex = "F"
		else
			src.selected_ui_target = 0
			src.selected_ui_target_hex = 0
		return TRUE // return TRUE forces an update to all Nano uis attached to src

	if(href_list["changeUITarget"] && text2num(href_list["changeUITarget"]) < 1)
		if(src.selected_ui_target > 0)
			src.selected_ui_target--
			src.selected_ui_target_hex = src.selected_ui_target
			switch(selected_ui_target)
				if(10)
					src.selected_ui_target_hex = "A"
				if(11)
					src.selected_ui_target_hex = "B"
				if(12)
					src.selected_ui_target_hex = "C"
				if(13)
					src.selected_ui_target_hex = "D"
				if(14)
					src.selected_ui_target_hex = "E"
		else
			src.selected_ui_target = 15
			src.selected_ui_target_hex = "F"
		return TRUE // return TRUE forces an update to all Nano uis attached to src

	if(href_list["selectUIBlock"] && href_list["selectUISubblock"]) // This chunk of code updates selected block / sub-block based on click
		var/select_block = text2num(href_list["selectUIBlock"])
		var/select_subblock = text2num(href_list["selectUISubblock"])
		if((select_block <= 13) && (select_block >= 1))
			src.selected_ui_block = select_block
		if((select_subblock <= DNA_BLOCK_SIZE) && (select_subblock >= 1))
			src.selected_ui_subblock = select_subblock
		return TRUE // return TRUE forces an update to all Nano uis attached to src

	if(href_list["pulseUIRadiation"])
		if(!connected.occupant?.has_usable_dna())
			return FALSE

		var/block = src.connected.occupant.dna.GetUISubBlock(src.selected_ui_block, src.selected_ui_subblock)

		irradiating = src.radiation_duration
		var/lock_state = src.connected.locked
		src.connected.locked = 1//lock it
		global.PCnanoui.update_uis(src) // update all UIs attached to src

		sleep(10 * src.radiation_duration) // sleep for radiation_duration seconds

		irradiating = 0

		if(!src.connected.occupant)
			return TRUE

		if(prob((80 + (src.radiation_duration / 2))))
			block = miniscrambletarget(num2text(selected_ui_target), src.radiation_intensity, src.radiation_duration)
			src.connected.occupant.dna.SetUISubBlock(src.selected_ui_block, src.selected_ui_subblock, block)
			src.connected.occupant.UpdateAppearance()
			src.connected.occupant.radiation += (src.radiation_intensity + src.radiation_duration)
		else
			if(prob(20 + src.radiation_intensity))
				randmutb(src.connected.occupant)
				domutcheck(src.connected.occupant, src.connected)
			else
				randmuti(src.connected.occupant)
				src.connected.occupant.UpdateAppearance()
			src.connected.occupant.radiation += ((src.radiation_intensity * 2) + src.radiation_duration)
		src.connected.locked = lock_state
		return TRUE // return TRUE forces an update to all Nano uis attached to src

	////////////////////////////////////////////////////////

	if(href_list["injectRejuvenators"])
		if(!connected.occupant)
			return FALSE
		var/inject_amount = round(text2num(href_list["injectRejuvenators"]), 5) // round to nearest 5
		if(inject_amount < 0) // Since the user can actually type the commands himself, some sanity checking
			inject_amount = 0
		if(inject_amount > 50)
			inject_amount = 50
		connected.beaker.reagents.trans_to(connected.occupant, inject_amount)
		connected.beaker.reagents.reaction(connected.occupant, INGEST)
		return TRUE // return TRUE forces an update to all Nano uis attached to src

	////////////////////////////////////////////////////////

	if(href_list["selectSEBlock"] && href_list["selectSESubblock"]) // This chunk of code updates selected block / sub-block based on click (se stands for strutural enzymes)
		var/select_block = text2num(href_list["selectSEBlock"])
		var/select_subblock = text2num(href_list["selectSESubblock"])
		if((select_block <= DNA_SE_LENGTH) && (select_block >= 1))
			src.selected_se_block = select_block
		if((select_subblock <= DNA_BLOCK_SIZE) && (select_subblock >= 1))
			src.selected_se_subblock = select_subblock
		//testing("User selected block [selected_se_block] (sent [select_block]), subblock [selected_se_subblock] (sent [select_block]).")
		return TRUE // return TRUE forces an update to all Nano uis attached to src

	if(href_list["pulseSERadiation"])
		if(!connected.occupant?.has_usable_dna())
			return FALSE

		var/block = src.connected.occupant.dna.GetSESubBlock(src.selected_se_block, src.selected_se_subblock)
		//var/original_block=block
		//testing("Irradiating SE block [src.selected_se_block]:[src.selected_se_subblock] ([block])...")

		irradiating = src.radiation_duration
		var/lock_state = src.connected.locked
		src.connected.locked = 1 //lock it
		global.PCnanoui.update_uis(src) // update all UIs attached to src

		sleep(10 * src.radiation_duration) // sleep for radiation_duration seconds

		irradiating = 0

		if(src.connected.occupant)
			if(prob((80 + (src.radiation_duration / 2))))
				// FIXME: Find out what these corresponded to and change them to the WHATEVERBLOCK they need to be.
				//if ((src.selected_se_block != 2 || src.selected_se_block != 12 || src.selected_se_block != 8 || src.selected_se_block || 10) && prob (20))
				var/real_SE_block = selected_se_block
				block = miniscramble(block, src.radiation_intensity, src.radiation_duration)
				if(prob(20))
					if(src.selected_se_block > 1 && src.selected_se_block < DNA_SE_LENGTH / 2)
						real_SE_block++
					else if(src.selected_se_block > DNA_SE_LENGTH / 2 && src.selected_se_block < DNA_SE_LENGTH)
						real_SE_block--

				//testing("Irradiated SE block [real_SE_block]:[src.selected_se_subblock] ([original_block] now [block]) [(real_SE_block!=selected_se_block) ? "(SHIFTED)":""]!")
				connected.occupant.dna.SetSESubBlock(real_SE_block, selected_se_subblock, block)
				src.connected.occupant.radiation += (src.radiation_intensity + src.radiation_duration)
				domutcheck(src.connected.occupant, src.connected)
			else
				src.connected.occupant.radiation += ((src.radiation_intensity * 2) + src.radiation_duration)
				if(prob(80 - src.radiation_duration))
					//testing("Random bad mut!")
					randmutb(src.connected.occupant)
					domutcheck(src.connected.occupant,src.connected)
				else
					randmuti(src.connected.occupant)
					//testing("Random identity mut!")
					src.connected.occupant.UpdateAppearance()
		src.connected.locked = lock_state
		return TRUE // return TRUE forces an update to all Nano uis attached to src

	if(href_list["ejectBeaker"])
		if(connected.beaker)
			var/obj/item/reagent_holder/glass/B = connected.beaker
			B.forceMove(connected.loc)
			connected.beaker = null
		return TRUE

	if(href_list["ejectOccupant"])
		connected.eject_occupant()
		return TRUE

	// Transfer Buffer Management
	if(href_list["bufferOption"])
		var/bufferOption = href_list["bufferOption"]

		// These bufferOptions do not require a bufferId
		if(bufferOption == "wipeDisk")
			if((isnull(src.disk)) || (src.disk.read_only))
				//src.temphtml = "Invalid disk. Please try again."
				return FALSE

			src.disk.buf = null
			//src.temphtml = "Data saved."
			return TRUE

		if(bufferOption == "ejectDisk")
			if(!src.disk)
				return
			disk.forceMove(GET_TURF(src))
			src.disk = null
			return TRUE

		// All bufferOptions from here on require a bufferId
		if(!href_list["bufferId"])
			return FALSE

		var/bufferId = text2num(href_list["bufferId"])

		if(bufferId < 1 || bufferId > 3)
			return FALSE // Not a valid buffer id

		if(bufferOption == "saveUI")
			if(connected.occupant?.has_usable_dna())
				var/datum/dna2/record/databuf = new
				databuf.types = DNA2_BUF_UE
				databuf.dna = src.connected.occupant.dna.Clone()
				if(ishuman(connected.occupant))
					databuf.dna.real_name = connected.occupant.name
				databuf.name = "Unique Identifier"
				src.buffers[bufferId] = databuf
			return TRUE

		if(bufferOption == "saveUIAndUE")
			if(connected.occupant?.has_usable_dna())
				var/datum/dna2/record/databuf = new
				databuf.types = DNA2_BUF_UI|DNA2_BUF_UE
				databuf.dna = src.connected.occupant.dna.Clone()
				if(ishuman(connected.occupant))
					databuf.dna.real_name = connected.occupant.name
				databuf.name = "Unique Identifier + Unique Enzymes"
				src.buffers[bufferId] = databuf
			return TRUE

		if(bufferOption == "saveSE")
			if(connected.occupant?.has_usable_dna())
				var/datum/dna2/record/databuf = new
				databuf.types = DNA2_BUF_SE
				databuf.dna = src.connected.occupant.dna.Clone()
				if(ishuman(connected.occupant))
					databuf.dna.real_name = connected.occupant.name
				databuf.name = "Structural Enzymes"
				src.buffers[bufferId] = databuf
			return TRUE

		if(bufferOption == "clear")
			src.buffers[bufferId] = new /datum/dna2/record()
			return TRUE

		if(bufferOption == "changeLabel")
			var/datum/dna2/record/buf = src.buffers[bufferId]
			var/text = sanitize(input(usr, "New Label:", "Edit Label", buf.name) as text|null)
			buf.name = text
			src.buffers[bufferId] = buf
			return TRUE

		if(bufferOption == "transfer")
			if(!connected.occupant?.has_usable_dna())
				return

			irradiating = 2
			var/lock_state = src.connected.locked
			src.connected.locked = 1//lock it
			global.PCnanoui.update_uis(src) // update all UIs attached to src

			sleep(10 * 2) // sleep for 2 seconds

			irradiating = 0
			src.connected.locked = lock_state

			var/datum/dna2/record/buf = src.buffers[bufferId]

			if((buf.types & DNA2_BUF_UI))
				if((buf.types & DNA2_BUF_UE))
					src.connected.occupant.real_name = buf.dna.real_name
					src.connected.occupant.name = buf.dna.real_name
				src.connected.occupant.UpdateAppearance(buf.dna.UI.Copy())
			else if(buf.types & DNA2_BUF_SE)
				src.connected.occupant.dna.SE = buf.dna.SE
				src.connected.occupant.dna.UpdateSE()
				domutcheck(src.connected.occupant, src.connected)
			src.connected.occupant.radiation += rand(20, 50)
			return TRUE

		if(bufferOption == "createInjector")
			if(src.injector_ready || waiting_for_user_input)
				var/success = 1
				var/obj/item/dnainjector/I = new /obj/item/dnainjector
				var/datum/dna2/record/buf = src.buffers[bufferId]
				if(href_list["createBlockInjector"])
					waiting_for_user_input=1
					var/list/selectedbuf
					if(buf.types & DNA2_BUF_SE)
						selectedbuf = buf.dna.SE
					else
						selectedbuf = buf.dna.UI
					var/blk = input(usr, "Select Block", "Block") in all_dna_blocks(selectedbuf)
					success = setInjectorBlock(I, blk, buf)
				else
					I.buf = buf
				waiting_for_user_input = 0
				if(success)
					I.forceMove(loc)
					I.name += " ([buf.name])"
					//src.temphtml = "Injector created."
					src.injector_ready = 0
					spawn(300)
						src.injector_ready = 1
				//else
					//src.temphtml = "Error in injector creation."
			//else
				//src.temphtml = "Replicator not ready yet."
			return TRUE

		if(bufferOption == "loadDisk")
			if((isnull(src.disk)) || (!src.disk.buf))
				//src.temphtml = "Invalid disk. Please try again."
				return FALSE

			src.buffers[bufferId] = src.disk.buf
			//src.temphtml = "Data loaded."
			return TRUE

		if(bufferOption == "saveDisk")
			if((isnull(src.disk)) || (src.disk.read_only))
				//src.temphtml = "Invalid disk. Please try again."
				return FALSE

			var/datum/dna2/record/buf = src.buffers[bufferId]

			src.disk.buf = buf
			src.disk.name = "data disk - '[buf.dna.real_name]'"
			//src.temphtml = "Data saved."
			return TRUE


/////////////////////////// DNA MACHINES
