/mob/living/silicon/robot/attack_emag(obj/item/card/emag/emag, mob/user, uses)
	if(src == user) // This prevents syndicate borgs from emagging themselves.
		return FALSE

	// Unlocking.
	if(!opened) // If the cover is closed...
		if(locked) // ... and locked.
			if(prob(90))
				to_chat(user, SPAN_WARNING("You emag the cover lock."))
				locked = FALSE
				return TRUE
			else
				to_chat(user, SPAN_WARNING("You fail to emag the cover lock."))
				to_chat(src, SPAN_WARNING("Hack attempt detected."))
				return FALSE
		else // ... but unlocked.
			to_chat(user, SPAN_WARNING("The cover is already unlocked."))
			return FALSE

	// Hacking.
	// If the cover is open...
	if(emagged) // ... and it's already emagged.
		FEEDBACK_ALREADY_EMAGGED(user)
		return FALSE
	if(wiresexposed) // ... and the wires are exposed.
		to_chat(user, SPAN_WARNING("You must close the panel first."))
		return FALSE
	if(is_shell) // There's no brain in here to hack.
		to_chat(user, SPAN_WARNING("[src] is remotely controlled! Your hack attempt has triggered a system reset instead!"))
		to_chat(src, SPAN_WARNING("Hack attempt detected. Resetting model."))
		log_game("[key_name(user)] attempted to emag a shell [key_name(src)], which has been reset as a result.")
		reset_model()
		return TRUE
	if(!do_after(user, 0.5 SECONDS) || !prob(50)) // 50% chance to fail.
		to_chat(user, SPAN_WARNING("You fail to hack [src]'s interface."))
		to_chat(src, SPAN_WARNING("Hack attempt detected."))
		return FALSE

	to_chat(user, SPAN_WARNING("You emag [src]'s interface."))
	emag(user)
	return TRUE

// Returns whatever we're using as a brain, which can be levered out of us.
/mob/living/silicon/robot/proc/get_brain_item()
	RETURN_TYPE(/obj/item)

	return mmi

/mob/living/silicon/robot/attack_ninja(obj/item/clothing/gloves/ninja/gloves, mob/living/carbon/human/ninja, obj/item/clothing/suit/space/ninja/suit)
	to_chat(src, SPAN_WARNING("Warning: Unauthorized access through sub-route 12, block C, detected."))
	gloves.drain_power(src, ninja, suit)
	return TRUE

/mob/living/silicon/robot/drain_ninja_charge(amount)
	if(isnull(cell))
		return 0
	. = min(amount, cell.charge)
	cell.charge -= .

// Returns the names of everything that can be pried out of us while our cover's open and our power cell's out.
/mob/living/silicon/robot/proc/get_removable_components()
	RETURN_TYPE(/list)

	. = list()
	for(var/component_name in components)
		if(component_name == ROBOT_SLOT_CELL)
			continue
		var/datum/robot_component/component = components[component_name]
		if(component.installed != ROBOT_COMPONENT_UNINSTALLED)
			. += component_name

/mob/living/silicon/robot/proc/pry_out_component(component_name, mob/user)
	var/datum/robot_component/component = components[component_name]
	var/obj/item/part = component.wrapped
	to_chat(user, SPAN_NOTICE("You remove \the [part]."))
	part.forceMove(loc)
	component.remove()

/mob/living/silicon/robot/attack_tool(obj/item/tool, mob/user)
	if(iswelder(tool))
		if(!getBruteLoss())
			to_chat(user, SPAN_WARNING("Nothing to fix here!"))
			return TRUE
		var/decl/tool/welder/welder = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(welder.do_job(tool, user, src, others_message = SPAN_NOTICE("[user] has fixed some of the dents on [src]!")))
			adjustBruteLoss(-30)
			updatehealth()
			add_fingerprint(user)
		return TRUE

	if(iscable(tool) && wiresexposed)
		if(!getFireLoss())
			to_chat(user, SPAN_WARNING("Nothing to fix here!"))
			return TRUE
		var/decl/tool/cable_coil/cable = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(cable.do_job(tool, user, src, others_message = SPAN_NOTICE("[user] has fixed some of the burnt wires in [src]!"), amount = 1) && cable.use_up(tool, 1))
			adjustFireLoss(-30)
			updatehealth()
		return TRUE

	if(iswirecutter(tool) || ismultitool(tool))
		if(wiresexposed)
			wires.Interact(user)
		else
			to_chat(user, SPAN_WARNING("You can't reach [src]'s wiring."))
		return TRUE

	if(iscrowbar(tool)) // Crowbar means open or close the cover.
		var/decl/tool/crowbar/crowbar = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(opened)
			if(isnotnull(cell))
				if(crowbar.do_job(tool, user, src, message = SPAN_NOTICE("You close [src]'s cover.")))
					opened = 0
					updateicon()
				return TRUE

			var/obj/item/brain_item = get_brain_item()
			if(isnotnull(brain_item) && wiresexposed && wires.IsAllCut())
				// Cell is out, wires are exposed, remove brain item, produce damaged chassis, baleet original mob.
				if(crowbar.do_job(tool, user, src, 3 SECONDS, SPAN_NOTICE("You jam the crowbar into the robot and begin levering [brain_item].")) && isnull(cell) && get_brain_item() == brain_item)
					to_chat(user, SPAN_NOTICE("You damage some parts of the chassis, but eventually manage to rip out [brain_item]!"))
					var/obj/item/robot_part/chassis/C = new /obj/item/robot_part/chassis(loc)
					C.l_leg = new /obj/item/robot_part/l_leg(C)
					C.r_leg = new /obj/item/robot_part/r_leg(C)
					C.l_arm = new /obj/item/robot_part/l_arm(C)
					C.r_arm = new /obj/item/robot_part/r_arm(C)
					C.updateicon()
					new /obj/item/robot_part/torso(loc)
					drop_fitted_parts(loc)
					qdel(src)
				return TRUE

			// Okay we're not removing the cell or an MMI, but maybe something else?
			var/remove = input(user, "Which component do you want to pry out?", "Remove Component") as null | anything in get_removable_components()
			if(!remove || !(remove in get_removable_components())) // Somebody else might have got here first.
				return TRUE
			if(crowbar.do_job(tool, user, src))
				pry_out_component(remove, user)
			return TRUE

		if(locked)
			to_chat(user, SPAN_WARNING("[src]'s cover is locked and cannot be opened."))
		else if(crowbar.do_job(tool, user, src, message = SPAN_NOTICE("You open [src]'s cover.")))
			opened = TRUE
			updateicon()
		return TRUE

	if(isscrewdriver(tool) && opened)
		if(isnull(cell)) // Hacking.
			var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
			if(screwdriver.do_job(tool, user, src, message = SPAN_NOTICE("The wires have been [wiresexposed ? "unexposed" : "exposed"].")))
				wiresexposed = !wiresexposed
				updateicon()
			return TRUE
		if(isnotnull(cell)) // Radio.
			if(isnotnull(radio))
				tool.handle_attack(radio, user) // Push it to the radio to let it handle everything.
			else
				to_chat(user, SPAN_WARNING("Unable to locate a radio."))
			updateicon()
			return TRUE

	return ..()

/mob/living/silicon/robot/attack_by(obj/item/I, mob/user)
	if(opened) // Are they trying to insert something?
		for(var/V in components)
			var/datum/robot_component/C = components[V]
			if(C.installed == ROBOT_COMPONENT_UNINSTALLED && istype(I, C.external_type))
				C.insert(I)
				user.drop_item()
				I.forceMove(null)
				to_chat(user, SPAN_NOTICE("You install \the [I]."))
				return TRUE

		if(istype(I, /obj/item/cell)) // Trying to put a cell inside.
			var/datum/robot_component/C = components[ROBOT_SLOT_CELL]
			if(wiresexposed)
				to_chat(user, SPAN_WARNING("Close the panel first."))
			else if(isnotnull(cell))
				to_chat(user, SPAN_WARNING("There is \a [cell] already installed."))
			else
				user.drop_item()
				I.forceMove(src)
				cell = I
				to_chat(user, SPAN_NOTICE("You insert \the [I]."))

				C.insert(I)
			return TRUE

		if(istype(I, /obj/item/encryptionkey))
			if(isnotnull(radio)) // Sanityyyyyy.
				I.handle_attack(radio, user) // GTFO, you have your own procs.
			else
				to_chat(user, SPAN_WARNING("Unable to locate a radio."))
			return TRUE

	if(istype(I, /obj/item/card/id) || istype(I, /obj/item/pda)) // Trying to unlock the interface with an ID card.
		if(emagged) // Still allow them to open the cover.
			to_chat(user, SPAN_WARNING("The interface seems slightly damaged."))
		if(opened)
			to_chat(user, SPAN_WARNING("You must close [src]'s cover to swipe an ID card."))
		else
			if(allowed(usr))
				locked = !locked
				to_chat(user, SPAN_NOTICE("You [locked ? "lock" : "unlock"] [src]'s interface."))
				updateicon()
			else
				FEEDBACK_ACCESS_DENIED(user)
		return TRUE

	if(istype(I, /obj/item/robot_upgrade))
		var/obj/item/robot_upgrade/U = I
		if(!opened)
			to_chat(usr, SPAN_WARNING("You must access [src]'s internals!"))
			return TRUE
		if(!has_picked_model() && U.require_model)
			to_chat(usr, SPAN_WARNING("[src] must choose a model before it can be upgraded!"))
			return TRUE
		if(U.locked)
			to_chat(usr, SPAN_WARNING("The upgrade is locked and cannot be used yet!"))
			return TRUE

		if(U.action(src))
			to_chat(usr, SPAN_NOTICE("You apply the upgrade to [src]!"))
			usr.drop_item()
			U.forceMove(src)
		else
			to_chat(usr, SPAN_WARNING("Upgrade error!"))
		return TRUE

	return ..()

/mob/living/silicon/robot/attack_weapon(obj/item/W, mob/user)
	if(!istype(W, /obj/item/robot_analyser) && !istype(W, /obj/item/health_analyser))
		spark_system.start()
	return ..()

/mob/living/silicon/robot/attack_slime(mob/living/simple/slime/M)
	if(isnull(global.PCticker))
		to_chat(M, "You cannot attack people before the game has started.")
		return

	if(isnotnull(M.Victim))
		return // can't attack while eating!

	if(health > -100)
		visible_message(SPAN_DANGER("The [M.name] glomps [src]!"))

		var/damage = rand(1, 3)

		if(isslimeadult(src))
			damage = rand(20, 40)
		else
			damage = rand(5, 35)

		damage = round(damage / 2) // borgs recieve half damage
		adjustBruteLoss(damage)

		if(M.powerlevel > 0)
			var/stunprob = 10

			switch(M.powerlevel)
				if(1 to 2)
					stunprob = 20
				if(3 to 4)
					stunprob = 30
				if(5 to 6)
					stunprob = 40
				if(7 to 8)
					stunprob = 60
				if(9)
					stunprob = 70
				if(10)
					stunprob = 95

			if(prob(stunprob))
				M.powerlevel -= 3
				if(M.powerlevel < 0)
					M.powerlevel = 0

				visible_message(SPAN_DANGER("The [M.name] has electrified [src]!"))

				flash_screen("noise")

				make_sparks(5, TRUE, src)

				if(prob(stunprob) && M.powerlevel >= 8)
					adjustBruteLoss(M.powerlevel * rand(6, 10))

		updatehealth()

/mob/living/silicon/robot/attack_hand(mob/user)
	add_fingerprint(user)

	if(opened && !wiresexposed && (!issilicon(user)))
		var/datum/robot_component/cell_component = components[ROBOT_SLOT_CELL]
		if(isnotnull(cell))
			cell.updateicon()
			cell.add_fingerprint(user)
			user.put_in_active_hand(cell)
			to_chat(user, "You remove \the [cell].")
			cell = null
			cell_component.wrapped = null
			cell_component.installed = ROBOT_COMPONENT_UNINSTALLED
			updateicon()
		else if(cell_component.installed == ROBOT_COMPONENT_BROKEN)
			cell_component.installed = ROBOT_COMPONENT_UNINSTALLED
			var/obj/item/broken_device = cell_component.wrapped
			to_chat(user, "You remove \the [broken_device].")
			user.put_in_active_hand(broken_device)