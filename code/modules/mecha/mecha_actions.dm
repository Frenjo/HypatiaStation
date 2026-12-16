/*
 * Exosuit Actions
 *
 * The action buttons which a pilot has while they're inside an exosuit.
 * Those for special controls are in the same file as the exosuit that they belong to.
 */

// Returns the types of the actions which control this exosuit, in order from left to right.
// Subtypes should add their special controls to the end, ejecting and equipment always come after them.
/obj/mecha/proc/get_action_types()
	return list(
		/datum/action/mecha/view_stats,
		/datum/action/mecha/lights,
		/datum/action/mecha/internals,
		/datum/action/mecha/port
	)

// Gives the pilot all of their actions.
/obj/mecha/proc/grant_actions()
	remove_actions()
	actions = list()

	var/list/action_types = get_action_types()
	if(!isbrain(occupant)) // MMIs have to be removed by somebody else.
		action_types.Add(/datum/action/mecha/eject)
	for(var/action_type in action_types)
		actions.Add(new action_type(src))
	for_no_type_check(var/obj/item/mecha_equipment/equip, equipment)
		var/equipment_action_type = equip.get_action_type()
		if(isnotnull(equipment_action_type))
			actions.Add(new equipment_action_type(equip))

	for_no_type_check(var/datum/action/mecha/action, actions)
		action.grant(occupant, FALSE)
	occupant.update_action_buttons()

// Takes all of the pilot's actions away from them.
/obj/mecha/proc/remove_actions()
	for_no_type_check(var/datum/action/mecha/action, actions)
		action.remove(FALSE)
	QDEL_LIST(actions)
	actions = null
	occupant?.update_action_buttons()

// Updates how the pilot's buttons look, this should be called whenever something that they control changes.
/obj/mecha/proc/update_actions()
	for_no_type_check(var/datum/action/mecha/action, actions)
		action.update_button()

// Called when equipment is attached or removed, in case somebody is piloting the exosuit.
/obj/mecha/proc/add_equipment_action(obj/item/mecha_equipment/equip)
	var/action_type = equip.get_action_type()
	if(isnull(occupant) || isnull(action_type))
		return
	var/datum/action/mecha/action = new action_type(equip)
	LAZYADD(actions, action)
	action.grant(occupant)

/obj/mecha/proc/remove_equipment_action(obj/item/mecha_equipment/equip)
	for_no_type_check(var/datum/action/mecha/action, actions)
		if(action.target == equip)
			actions.Remove(action)
			qdel(action)
			return

// Changes which piece of equipment is used when the pilot clicks on something.
/obj/mecha/proc/select_equipment(obj/item/mecha_equipment/equip)
	if(selected == equip || !equip.selectable || !(equip in equipment))
		return
	selected = equip
	occupant_message("You switch to [equip]")
	visible_message("[src] raises [equip]")
	send_byjax(occupant, "exosuit.browser", "eq_list", get_equipment_list())
	update_actions()

/*
 * Controls
 */
/datum/action/mecha
	check_flags = ACTION_CHECK_CONSCIOUS
	background_icon = 'icons/hud/mecha_action.dmi'
	background_icon_state = "blank_off"
	button_icon = 'icons/hud/mecha_action.dmi'

	var/toggle_icon_state = null // If this is set then the picture is this, followed by "_on" or "_off".

// Returns TRUE if this is currently turned on or selected.
/datum/action/mecha/proc/is_active()
	return FALSE

/datum/action/mecha/update_button()
	var/suffix = is_active() ? "on" : "off"
	background_icon_state = "blank_[suffix]"
	if(isnotnull(toggle_icon_state))
		button_icon_state = "[toggle_icon_state]_[suffix]"
	. = ..()

/datum/action/mecha/view_stats
	name = "View Stats"
	button_icon_state = "view_stats"

/datum/action/mecha/view_stats/trigger()
	. = ..()
	if(!.)
		return
	var/obj/mecha/mech = target
	mech.view_stats()

/datum/action/mecha/lights
	name = "Toggle Lights"
	toggle_icon_state = "lights"

/datum/action/mecha/lights/is_active()
	var/obj/mecha/mech = target
	return mech.lights

/datum/action/mecha/lights/trigger()
	. = ..()
	if(!.)
		return
	var/obj/mecha/mech = target
	mech.toggle_lights()

/datum/action/mecha/internals
	name = "Toggle Internal Air Tank Usage"
	toggle_icon_state = "internals"

/datum/action/mecha/internals/is_active()
	var/obj/mecha/mech = target
	return mech.use_internal_tank

/datum/action/mecha/internals/trigger()
	. = ..()
	if(!.)
		return
	var/obj/mecha/mech = target
	mech.toggle_internal_tank()

/datum/action/mecha/port
	name = "Connect To Or Disconnect From Port"
	toggle_icon_state = "port"

/datum/action/mecha/port/is_available()
	var/obj/mecha/mech = target
	return ..() && isnotnull(mech.internal_tank)

/datum/action/mecha/port/is_active()
	var/obj/mecha/mech = target
	return isnotnull(mech.connected_port)

/datum/action/mecha/port/trigger()
	. = ..()
	if(!.)
		return
	var/obj/mecha/mech = target
	mech.toggle_port()

/datum/action/mecha/eject
	name = "Eject"
	button_icon_state = "eject"

/datum/action/mecha/eject/trigger()
	. = ..()
	if(!.)
		return
	var/obj/mecha/mech = target
	mech.eject()

/*
 * Equipment
 */
// Returns the type of the action which this equipment gives to the pilot, or null if it's always on.
/obj/item/mecha_equipment/proc/get_action_type()
	if(selectable)
		return /datum/action/mecha/equipment/select
	if(toggleable)
		return /datum/action/mecha/equipment/toggle
	return null

/datum/action/mecha/equipment/update_button()
	var/obj/item/mecha_equipment/equip = target
	button_icon = equip.icon
	button_icon_state = equip.get_button_icon_state()
	. = ..()

/datum/action/mecha/equipment/select/get_button_name()
	return "Select [target.name]"

/datum/action/mecha/equipment/select/is_active()
	var/obj/item/mecha_equipment/equip = target
	return equip.chassis?.selected == equip

/datum/action/mecha/equipment/select/trigger()
	. = ..()
	if(!.)
		return
	var/obj/item/mecha_equipment/equip = target
	equip.chassis.select_equipment(equip)

/datum/action/mecha/equipment/toggle/get_button_name()
	return "Toggle [target.name]"

/datum/action/mecha/equipment/toggle/is_active()
	var/obj/item/mecha_equipment/equip = target
	return equip.is_active()

/datum/action/mecha/equipment/toggle/trigger()
	. = ..()
	if(!.)
		return
	var/obj/item/mecha_equipment/equip = target
	equip.toggle_active()