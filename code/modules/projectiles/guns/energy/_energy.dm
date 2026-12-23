/obj/item/gun/energy
	name = "energy gun"
	desc = "A basic energy-based gun."
	icon_state = "energy"

	fire_sound_text = "laser blast"

	var/list/fire_modes = null		// The ways that we can fire. We start on the first one.
	var/mode_icon_prefix = null		// Set this if we look different in each fire mode, such as "energy" for "energystun".
	// These are all set by set_fire_mode().
	var/decl/fire_mode/energy/fire_mode = null
	var/projectile_type = null
	var/charge_cost = 0				// How much energy is needed to fire.

	var/obj/item/cell/power_supply	// The installed power cell.
	var/cell_type = /obj/item/cell	// What type of power cell this uses.
	var/chambered_cost = 0			// How much energy was used by the shot that's currently loaded.
	var/use_robot_cell = FALSE		// Whether shots are powered by the cell of the cyborg that's holding us.

	var/gun_mode = GUN_MODE_PULSE	// Whether we fire pulses or beams.
	var/has_beam_mode = FALSE		// This is set automatically, based on whether any of our shots can be fired as beams.

	var/self_charging = FALSE // Set to TRUE if the gun is self-charging or used as a cyborg module.
	var/charge_tick = 0
	var/recharge_time = 1 SECOND // Time it takes for shots to recharge (in ticks)

/obj/item/gun/energy/New()
	. = ..()
	if(length(fire_modes))
		set_fire_mode(fire_modes[1])
	for(var/mode_path in fire_modes)
		var/decl/fire_mode/energy/mode = GET_DECL_INSTANCE(mode_path)
		var/obj/projectile/shot = mode.projectile_type
		if(initial(shot.has_beam_mode))
			has_beam_mode = TRUE
			break

	if(isnotnull(cell_type))
		power_supply = new cell_type(src)
	else
		power_supply = new /obj/item/cell(src)

/obj/item/gun/energy/initialise()
	. = ..()
	if(self_charging)
		START_PROCESSING(PCobj, src)

/obj/item/gun/energy/Destroy()
	if(self_charging)
		STOP_PROCESSING(PCobj, src)
	return ..()

// This is only called if self_charging = TRUE.
/obj/item/gun/energy/process()
	charge_tick++
	if(charge_tick < recharge_time)
		return
	charge_tick = 0

	if(isnull(power_supply))
		return // Sanity.
	if(power_supply.charge >= power_supply.maxcharge)
		return // Checks if we actually need to recharge.
	if(failcheck())
		return // Checks if the gun is going to fail.

	if(isrobot(loc)) // If it's a cyborg gun...
		var/mob/living/silicon/robot/R = loc
		if(!R.cell?.use(charge_cost)) // Takes power from the borg to recharge the shot.
			return

	power_supply.give(charge_cost)
	update_icon()

// Returns TRUE if the gun fails.
/obj/item/gun/energy/proc/failcheck()
	return FALSE

/obj/item/gun/energy/proc/set_fire_mode(mode_path)
	fire_mode = GET_DECL_INSTANCE(mode_path)
	projectile_type = fire_mode.projectile_type
	charge_cost = fire_mode.charge_cost
	fire_sound = fire_mode.fire_sound

// Switches to our next fire mode.
/obj/item/gun/energy/attack_self(mob/living/user)
	if(length(fire_modes) < 2)
		return ..()

	set_fire_mode(fire_modes[fire_modes.Find(fire_mode.type) % length(fire_modes) + 1])
	show_fire_mode(user)
	update_icon()

// Tells the user what they've just switched to.
/obj/item/gun/energy/proc/show_fire_mode(mob/living/user)
	balloon_alert(user, "set to [fire_mode.name]")

/obj/item/gun/energy/emp_act(severity)
	. = ..()
	power_supply.use(round(power_supply.maxcharge / severity))
	update_icon()

// Returns the cell which powers our shots.
/obj/item/gun/energy/proc/get_shot_cell()
	if(!use_robot_cell)
		return power_supply
	if(isrobot(loc))
		var/mob/living/silicon/robot/robby = loc
		return robby.cell
	return null

// Returns TRUE if our current shot is fired as a beam.
/obj/item/gun/energy/proc/fires_beam()
	var/obj/projectile/shot = projectile_type
	if(initial(shot.has_beam_mode))
		return gun_mode == GUN_MODE_BEAM
	return initial(shot.hitscan)

// Beams cost twice as much as pulses, as they can't be dodged.
/obj/item/gun/energy/proc/get_shot_cost()
	return fires_beam() ? charge_cost * 2 : charge_cost

// Returns how many more times we can fire, including the shot that's already loaded.
// This is null for guns that don't run out or shouldn't give themselves away.
/obj/item/gun/energy/proc/get_shots_left()
	if(isnull(projectile_type))
		return null

	var/obj/item/cell/shot_cell = get_shot_cell()
	if(istype(shot_cell, /obj/item/cell/infinite))
		return null

	var/power_left = shot_cell?.charge
	if(isnotnull(in_chamber))
		power_left += chambered_cost // We get this back if our settings are changed.
	return floor(power_left / get_shot_cost())

/obj/item/gun/energy/get_examine_text(mob/user)
	. = ..()
	if(has_beam_mode)
		. += SPAN_INFO("Its firing mode is set to <em>[gun_mode]</em>.")
	var/shots_left = get_shots_left()
	if(isnotnull(shots_left))
		. += SPAN_INFO("It has <em>[shots_left]</em> shot\s remaining.")

/obj/item/gun/energy/load_into_chamber()
	if(isnull(projectile_type))
		return FALSE // Something went very wrong.

	var/obj/item/cell/shot_cell = get_shot_cell()
	if(isnotnull(in_chamber))
		if(in_chamber.type == projectile_type && in_chamber.hitscan == fires_beam())
			return TRUE
		// Our settings were changed after this was loaded, so swap it for the right one.
		QDEL_NULL(in_chamber)
		shot_cell?.give(chambered_cost)

	var/shot_cost = get_shot_cost()
	if(!shot_cell?.use(shot_cost))
		return FALSE

	chambered_cost = shot_cost
	in_chamber = new projectile_type(src)
	if(fires_beam())
		in_chamber.become_beam()
	return TRUE

/obj/item/gun/energy/update_icon()
	var/ratio = power_supply.charge / power_supply.maxcharge
	ratio = round(ratio, 0.25) * 100
	if(isnotnull(mode_icon_prefix))
		icon_state = "[mode_icon_prefix][fire_mode.icon_suffix][ratio]"
	else
		icon_state = "[initial(icon_state)][ratio]"

/obj/item/gun/energy/AltClick(mob/user)
	if(loc != user || user.incapacitated())
		return ..()

	if(!has_beam_mode)
		to_chat(user, SPAN_WARNING("\The [src] does not have adjustable firing modes."))
		return

	switch(gun_mode)
		if(GUN_MODE_PULSE)
			gun_mode = GUN_MODE_BEAM
		if(GUN_MODE_BEAM)
			gun_mode = GUN_MODE_PULSE
	to_chat(user, SPAN_WARNING("\The [src]'s firing mode is now set to [gun_mode == GUN_MODE_PULSE ? "pulse" : "beam"]."))