/atom/movable/screen/robot
	icon = 'icons/hud/robot/robot.dmi'

/atom/movable/screen/robot/Click(location, control, params)
	if(!isrobot(usr))
		return FALSE
	return TRUE

// Lights
/atom/movable/screen/robot/lights
	name = "lights"
	icon_state = "lights0"
	screen_loc = UI_BORG_LIGHTS
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/robot/lights/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE
	var/mob/living/silicon/robot/robby = usr
	robby.toggle_lights()
	icon_state = "lights[robby.luminosity]"
	return TRUE

// Active modules
/atom/movable/screen/robot/active_module
	dir = SOUTHWEST
	mouse_over_pointer = MOUSE_HAND_POINTER

	var/module_number

/atom/movable/screen/robot/active_module/first
	name = "module1"
	icon_state = "inv1"
	screen_loc = UI_INV1
	module_number = 1

/atom/movable/screen/robot/active_module/second
	name = "module2"
	icon_state = "inv2"
	screen_loc = UI_INV2
	module_number = 2

/atom/movable/screen/robot/active_module/third
	name = "module3"
	icon_state = "inv3"
	screen_loc = UI_INV3
	module_number = 3

/atom/movable/screen/robot/active_module/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE
	var/mob/living/silicon/robot/robby = usr
	robby.toggle_module(module_number)
	return TRUE

// Store module
/atom/movable/screen/robot/store_module
	name = "store"
	icon_state = "store"
	screen_loc = UI_BORG_STORE
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/robot/store_module/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE
	var/mob/living/silicon/robot/robby = usr
	robby.uneq_active()
	return TRUE

// Model icon
/atom/movable/screen/robot/installed_model
	name = "model"
	icon = 'icons/hud/robot/model_icons.dmi'
	icon_state = "nomod"
	screen_loc = UI_BORG_MODEL
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/robot/installed_model/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE
	var/mob/living/silicon/robot/robby = usr
	if(!istype(robby.model, /obj/item/robot_model/default))
		return FALSE

	robby.pick_model()
	return TRUE

// Radio
/atom/movable/screen/robot/radio
	name = "radio"
	icon_state = "radio"
	dir = SOUTHWEST
	screen_loc = UI_MOVI
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/robot/radio/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE
	var/mob/living/silicon/robot/robby = usr
	robby.radio_menu()
	return TRUE

// Panel
/atom/movable/screen/robot/panel
	name = "panel"
	icon_state = "panel"
	screen_loc = UI_BORG_PANEL
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/robot/panel/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE
	var/mob/living/silicon/robot/robby = usr
	robby.installed_modules()
	return TRUE

// Cell charge
/atom/movable/screen/robot/cell
	name = "cell"
	icon_state = "charge-empty"
	screen_loc = UI_TOXIN
	updates_when_dead = TRUE

/atom/movable/screen/robot/cell/update_status(mob/living/silicon/robot/owner)
	if(isnotnull(owner.cell))
		var/cellcharge = owner.cell.charge / owner.cell.maxcharge
		switch(cellcharge)
			if(0.75 to INFINITY)
				icon_state = "charge4"
			if(0.5 to 0.75)
				icon_state = "charge3"
			if(0.25 to 0.5)
				icon_state = "charge2"
			if(0 to 0.25)
				icon_state = "charge1"
			else
				icon_state = "charge0"
	else
		icon_state = "charge-empty"

// Action intent
/atom/movable/screen/robot/action_intent
	name = "action intent"
	icon_state = "help"
	dir = SOUTHWEST
	screen_loc = UI_ACTI
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/robot/action_intent/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE
	var/mob/living/silicon/robot/robby = usr
	robby.a_intent_change("right")
	return TRUE