// Returns the icon state for our eye lights.
/mob/living/silicon/robot/proc/get_eyes_state()
	return "eyes-[icon_state]"

// Returns TRUE if our eyes are on, which depends on whether anybody's awake in here.
/mob/living/silicon/robot/proc/is_lit()
	return stat == CONSCIOUS && !is_empty_shell()

// Adds or removes the overlay for our eye lights.
/mob/living/silicon/robot/proc/update_eye_lights()
	if(!is_lit())
		remove_overlay(eye_lights)
		return

	// Sets up the robot's eye overlay appearance if not done already.
	if(isnull(eye_lights))
		eye_lights = new /mutable_appearance()
	eye_lights.icon = icon
	eye_lights.icon_state = get_eyes_state()
	eye_lights.plane = opened ? FLOAT_PLANE : ABOVE_DEFAULT_PLANE // They'd show through our open panel otherwise.
	eye_lights.color = COLOR_WHITE
	eye_lights.appearance_flags = PIXEL_SCALE
	add_overlay(eye_lights)

// The monolithic updateicon() method.
/mob/living/silicon/robot/updateicon()
	cut_overlays()
	if(!custom_sprite)
		if(isnotnull(model?.sprite_path))
			icon = model.sprite_path
		else
			icon = initial(icon)

	var/is_combat = istype(model, /obj/item/robot_model/combat)
	var/is_mobile = is_combat && istype(module_active, /obj/item/robot_module/combat_mobility)
	if(is_combat)
		icon_state = (is_mobile && hovering) ? "[model_sprite]-overcharge" : model_sprite

	update_eye_lights() // Comes before rolling, as those sprites don't have their own eyes.

	if(is_mobile && !frame_type::can_hover)
		icon_state = "[model_sprite]-roll"
		remove_overlay(eye_lights) // Our head's tucked in.

	if(opened)
		var/panel_type = "-c"
		if(wiresexposed)
			panel_type = "+w"
		else if(isnotnull(cell))
			panel_type = "+c"
		if(custom_sprite) // Custom borgs also have custom panels, heh.
			add_overlay("[ckey]-openpanel [panel_type]")
		var/panel_shape = ""
		for(var/shape in list("eyebot", "twinpod")) // These are different shapes to the drones, so they have their own panels.
			if(dd_hasprefix(model_sprite, "[shape]-"))
				panel_shape = "-[shape]"
				break
		add_overlay(image(panel_icon, "ov-openpanel[panel_shape] [panel_type]"))

	if(module_active && istype(module_active, /obj/item/robot_module/combat_shield))
		add_overlay("[icon_state]-shield")

	if((istype(model, /obj/item/robot_model/miner) || istype(model, /obj/item/robot_model/hivebot)) && isnotnull(installed_jetpack()))
		add_overlay("jetpack-[icon_state]")