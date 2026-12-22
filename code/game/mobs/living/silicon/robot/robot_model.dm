// Returns a list of the models which we can choose from, with their names as the keys.
/mob/living/silicon/robot/proc/get_available_models()
	RETURN_TYPE(/list)

	. = list(
		"Standard" = /obj/item/robot_model/standard,
		"Engineering" = /obj/item/robot_model/engineering,
		"Medical" = /obj/item/robot_model/medical,
		"Miner" = /obj/item/robot_model/miner,
		"Janitor" = /obj/item/robot_model/janitor,
		"Service" = /obj/item/robot_model/service,
		"Security" = /obj/item/robot_model/security,
		"Peacekeeper" = /obj/item/robot_model/peacekeeper,
		"Cargo" = /obj/item/robot_model/cargo
	)
	if(crisis && IS_SEC_LEVEL(/decl/security_level/red)) // Leaving this in until it's balanced appropriately.
		.["Combat"] = /obj/item/robot_model/combat

// Returns TRUE if we've picked a model, rather than waiting to pick one.
/mob/living/silicon/robot/proc/has_picked_model()
	return !istype(model, /obj/item/robot_model/default)

/mob/living/silicon/robot/proc/pick_model()
	if(has_picked_model())
		return

	var/list/models = get_available_models()
	if(isnotnull(models["Combat"]))
		to_chat(src, SPAN_WARNING("Crisis mode active. Combat model available."))

	var/static/list/radial_buttons = list() // Every button that's been made so far, with their models' types as the keys.
	var/list/radial_models = list()
	for(var/model_name in models)
		var/obj/item/robot_model/temp_model = models[model_name]
		if(isnull(radial_buttons[temp_model]))
			var/temp_sprite_path = temp_model::sprite_path
			var/temp_state = temp_model::model_select_sprite
			var/image/radial_button = image(icon = temp_sprite_path, icon_state = temp_state)
			radial_button.add_overlay(image(icon = temp_sprite_path, icon_state = "eyes-[temp_state]"))
			radial_buttons[temp_model] = radial_button
		radial_models[model_name] = radial_buttons[temp_model]
	var/input_model = show_radial_menu(src, src, radial_models, 48)
	if(isnull(input_model) || has_picked_model())
		return

	reset_model(models[input_model])

// Returns us to the default model, so that another one can be chosen.
/mob/living/silicon/robot/proc/reset_model(model_type = /obj/item/robot_model/default)
	uneq_all()
	for(var/camera_network in model.camera_networks)
		camera?.network.Remove(camera_network)
	QDEL_NULL(model)
	status_flags |= CANPUSH
	transform_to_model(model_type)

/mob/living/silicon/robot/proc/transform_to_model(model_path)
	model = new model_path(src)

	// Resets pass flags, currently only modified by swarmer borgs.
	pass_flags = initial(pass_flags)
	if(hovering)
		SET_PASS_FLAGS(src, PASS_FLAG_TABLE)

	// Performs model-specific on-transform actions.
	model.on_transform_to(src)
	model.grant_actions(src)

	// Camera networks
	if(isnotnull(camera) && ("Robots" in camera.network))
		for(var/network in model.camera_networks)
			camera.network.Add(network)

	// Languages
	model.add_languages(src)
	learn_link_language()

	// Pushable status, flying robots are always too light to stay put.
	if(!model.can_be_pushed && !frame_type::can_hover)
		status_flags &= ~CANPUSH

	// Displays the playstyle string if applicable.
	var/playstyle_string = model.get_playstyle_string()
	if(isnotnull(playstyle_string))
		to_chat(src, playstyle_string)

	// Custom_sprite check and entry.
	if(custom_sprite)
		model.sprites["Custom"] = "[ckey]-[model.display_name]"

	// If the model's icon is set explicitly then use that, otherwise use the display name.
	var/model_icon = model.model_icon
	if(isnull(model_icon))
		model_icon = lowertext(model.display_name)
	set_hud_model_icon(model_icon)
	feedback_inc("cyborg_[lowertext(model.display_name)]", 1)
	updatename()

	icon_state = model.sprites[model.sprites[1]]
	choose_icon(model.sprites)
	radio.config(model.channels)

	// If the robot's emagged, then ensure that it gets the new model's emag items.
	if(emagged)
		model.on_emag(src)

	notify_ai(2)

// Sets the icon for the robot's model on its HUD.
/mob/living/silicon/robot/proc/set_hud_model_icon(new_icon_state)
	var/datum/hud/robot/robot_hud = hud_used
	if(istype(robot_hud))
		robot_hud.model_icon.icon_state = new_icon_state

/mob/living/silicon/robot/proc/choose_icon(list/model_sprites)
	set waitfor = FALSE
	if(!length(model_sprites))
		to_chat(src, "Something is badly wrong with the sprite selection. Harass a coder.")
		return

	var/icontype
	if(custom_sprite)
		icontype = "Custom"
	else
		var/list/options = list()
		for(var/sprite_name in model_sprites)
			var/image/radial_button = image(icon = model.sprite_path, icon_state = model_sprites[sprite_name])
			radial_button.add_overlay(image(icon = model.sprite_path, icon_state = "eyes-[model_sprites[sprite_name]]"))
			options[sprite_name] = radial_button
		icontype = show_radial_menu(src, src, options, 48)

	if(icontype)
		icon_state = model_sprites[icontype]
	else
		icon_state = model_sprites[model_sprites[1]]

	remove_overlay("eyes")
	updateicon()
	to_chat(src, "Your icon has been set. You now require a model reset to change it.")