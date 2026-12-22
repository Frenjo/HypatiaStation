/mob/living/silicon/robot/Life()
	set background = BACKGROUND_ENABLED

	. = ..()
	blinded = null

	//Status updates, death etc.
	clamp_values()
	handle_regular_status_updates()

	if(isnotnull(client))
		handle_regular_hud_updates()
		update_items()
		refresh_module_inventory()
	if(stat != DEAD) //still using power
		use_power()
		process_killswitch()
		process_locks()
	update_canmove()

/mob/living/silicon/robot/proc/clamp_values()
//	SetStunned(min(stunned, 30))
	SetParalysis(min(paralysis, 30))
//	SetWeakened(min(weakened, 20))
	sleeping = 0
	adjustBruteLoss(0)
	adjustToxLoss(0)
	adjustOxyLoss(0)
	adjustFireLoss(0)

/mob/living/silicon/robot/proc/use_power()
	for(var/V in components)
		var/datum/robot_component/C = components[V]
		C.update_power_state()

	if(isnotnull(cell) && is_component_functioning(ROBOT_SLOT_CELL) && cell.charge > 0)
		for(var/i in 1 to length(get_equipped_modules()))
			cell.use(3)

		has_power = TRUE
	else
		if(has_power)
			to_chat(src, SPAN_WARNING("You are now running on emergency backup power."))
		has_power = FALSE

/mob/living/silicon/robot/proc/handle_regular_status_updates()
	if(isnotnull(camera) && !scrambledcodes)
		camera.status = stat != DEAD && !wires.IsIndexCut(BORG_WIRE_CAMERA)

	updatehealth()

	if(sleeping)
		Paralyse(3)
		sleeping--

	if(resting)
		Weaken(5)

	if(health < get_death_health() && stat != DEAD) //die only once
		death()

	if(health < get_critical_health()) // Robot enters 'critically damaged' state.
		if(length(get_equipped_modules()))
			uneq_all()
			to_chat(src, SPAN_DANGER("SYSTEM ERROR: Critical damage sustained! All modules unresponsive!"))

	if(stat != DEAD) //Alive.
		if(paralysis || stunned || weakened || !has_power) //Stunned etc.
			stat = 1
			if(stunned > 0)
				AdjustStunned(-1)
			if(weakened > 0)
				AdjustWeakened(-1)
			if(paralysis > 0)
				AdjustParalysis(-1)
				blinded = 1
			else
				blinded = 0

		else	//Not stunned.
			stat = 0

	else //Dead.
		blinded = 1
		stat = 2

	if(stuttering)
		stuttering--

	if(eye_blind)
		eye_blind--
		blinded = 1

	if(ear_deaf > 0)
		ear_deaf--
	if(ear_damage < 25)
		ear_damage -= 0.05
		ear_damage = max(ear_damage, 0)

	density = !( lying )

	if(has_trait(/decl/trait/blind))
		blinded = 1
	if(has_trait(/decl/trait/deaf))
		ear_deaf = 1

	if(eye_blurry > 0)
		eye_blurry--
		eye_blurry = max(0, eye_blurry)

	if(druggy > 0)
		druggy--
		druggy = max(0, druggy)

	//update the state of modules and components here
	if(stat != 0)
		uneq_all()

	if(!is_component_functioning(ROBOT_SLOT_RADIO))
		radio.on = 0
	else
		radio.on = 1

	if(is_component_functioning(ROBOT_SLOT_CAMERA))
		blinded = 0
	else
		blinded = 1

	if(!is_component_functioning(ROBOT_SLOT_ACTUATOR))
		Paralyse(3)

	return TRUE

/mob/living/silicon/robot/proc/handle_regular_hud_updates()
	if(stat == DEAD || (MUTATION_XRAY in mutations) || sight_mode & BORGXRAY)
		sight |= SEE_TURFS
		sight |= SEE_MOBS
		sight |= SEE_OBJS
		see_in_dark = 8
		see_invisible = SEE_INVISIBLE_MINIMUM
	else if(sight_mode & BORGMESON && sight_mode & BORGTHERM)
		sight |= SEE_TURFS
		sight |= SEE_MOBS
		see_in_dark = 8
		see_invisible = SEE_INVISIBLE_MINIMUM
	else if(sight_mode & BORGMESON)
		sight |= SEE_TURFS
		see_in_dark = 8
		see_invisible = SEE_INVISIBLE_MINIMUM
	else if(sight_mode & BORGTHERM)
		sight |= SEE_MOBS
		see_in_dark = 8
		see_invisible = SEE_INVISIBLE_LEVEL_TWO
	else if(stat != DEAD)
		sight &= ~SEE_MOBS
		sight &= ~SEE_TURFS
		sight &= ~SEE_OBJS
		see_in_dark = 8
		see_invisible = SEE_INVISIBLE_LEVEL_TWO

	if(sight_mode & BORGNIGHT) // This works alongside any of the others.
		see_invisible = SEE_INVISIBLE_MINIMUM

	regular_hud_updates()
	// Various models get the advanced versions of their respective HUDs if they have them enabled.
	var/is_advanced = isnotnull(model.advanced_huds) && (sensor_mode in model.advanced_huds)
	switch(sensor_mode)
		if(SILICON_HUD_SECURITY)
			process_sec_hud(src, is_advanced)
		if(SILICON_HUD_MEDICAL)
			process_med_hud(src, is_advanced)

	hud_used?.update_elements()

	if(syndicate && isnotnull(client))
		if(IS_GAME_MODE(/datum/game_mode/traitor))
			var/decl/special_role/traitor/traitor_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
			for_no_type_check(var/datum/mind/tra, traitor_role.get_reported_antagonists())
				if(isnotnull(tra.current))
					// Anything from this file is cleared by regular_hud_updates(), so these don't build up.
					client.images.Add(image('icons/hud/hud.dmi', tra.current, "hudtraitor"))
		set_connected_ai(null)
		if(isnotnull(mind))
			mind.assign_special_role(/decl/special_role/traitor)

	client.screen.Remove(GLOBL.global_hud.blurry, GLOBL.global_hud.druggy, GLOBL.global_hud.vimpaired)

	if(stat != DEAD && !blinded)
		if(has_trait(/decl/trait/nearsighted))
			client.screen.Add(GLOBL.global_hud.vimpaired)

		if(eye_blurry)
			client.screen.Add(GLOBL.global_hud.blurry)

		if(druggy)
			client.screen.Add(GLOBL.global_hud.druggy)

	if(stat != DEAD)
		if(isnotnull(machine))
			if(!machine.check_eye(src))
				reset_view(null)
		else
			if(client && !client.adminobs)
				reset_view(null)

	return TRUE

/mob/living/silicon/robot/proc/update_items()
	if(isnotnull(client))
		client.screen.Remove(contents)
		for(var/obj/I in contents)
			if(isnotnull(I) && !(istype(I, /obj/item/cell) || isradio(I) || istype(I, /obj/machinery/camera) || istype(I, /obj/item/mmi)))
				client.screen.Add(I)
	var/static/list/slot_locations = list(UI_INV1, UI_INV2, UI_INV3)
	for(var/slot in 1 to length(module_slots))
		var/obj/item/module = module_slots[slot]
		if(isnull(module))
			continue
		module.screen_loc = slot_locations[slot]
		if(istype(module, /obj/item/stack))
			var/obj/item/stack/stack = module
			stack.show_amount()
	updateicon()

/mob/living/silicon/robot/proc/process_killswitch()
	if(killswitch)
		killswitch_time --
		if(killswitch_time <= 0)
			if(isnotnull(client))
				to_chat(src, SPAN_DANGER("Killswitch activated."))
			killswitch = 0
			spawn(5)
				gib()

/mob/living/silicon/robot/proc/process_locks()
	if(weapon_lock)
		uneq_all()
		weaponlock_time --
		if(weaponlock_time <= 0)
			if(isnotnull(client))
				to_chat(src, SPAN_DANGER("Weapon Lock Timed Out!"))
			weapon_lock = FALSE
			weaponlock_time = 120

/mob/living/silicon/robot/update_canmove()
	if(paralysis || stunned || weakened || buckled || lockcharge)
		canmove = FALSE
	else if(frame_type::can_hover && !has_power) // Backup power isn't enough to keep us in the air, and we don't have any legs.
		canmove = FALSE
	else
		canmove = TRUE

	update_hovering()
	return canmove