/*
 * Sight Actions
 *
 * Buttons which turn one of a robot's vision modes on and off.
 */
/datum/action/robot_sight
	name = "Toggle Vision"
	check_flags = ACTION_CHECK_CONSCIOUS
	button_icon = 'icons/obj/items/robot_modules.dmi'

	var/sight_mode = null
	var/active = FALSE

/datum/action/robot_sight/trigger()
	. = ..()
	if(!.)
		return
	set_active(!active)

/datum/action/robot_sight/remove(update_buttons = TRUE)
	set_active(FALSE)
	return ..()

/datum/action/robot_sight/update_button()
	if(active)
		background_icon = 'icons/hud/mecha_action.dmi'
		background_icon_state = "blank_on"
	else
		background_icon = initial(background_icon)
		background_icon_state = initial(background_icon_state)
	. = ..()

/datum/action/robot_sight/proc/set_active(new_active)
	var/mob/living/silicon/robot/robby = owner
	active = istype(robby) && new_active
	if(istype(robby))
		if(active)
			robby.sight_mode |= sight_mode
		else
			robby.sight_mode &= ~sight_mode
	update_button()

/datum/action/robot_sight/xray
	name = "X-ray Vision"
	button_icon_state = "xray"
	sight_mode = BORGXRAY

/datum/action/robot_sight/thermal
	name = "Thermal Vision"
	button_icon_state = "thermal"
	sight_mode = BORGTHERM

/datum/action/robot_sight/meson
	name = "Meson Vision"
	button_icon_state = "meson"
	sight_mode = BORGMESON

// This comes from a night vision camera instead of a model.
/datum/action/robot_sight/night
	name = "Night Vision"
	button_icon = 'icons/obj/items/clothing/glasses.dmi'
	button_icon_state = "night"
	sight_mode = BORGNIGHT