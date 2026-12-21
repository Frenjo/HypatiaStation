/*
 * Robot Modules
 *
 * Shows a cyborg the modules which are inside of its model. Nothing else can be put inside of this.
 */
/datum/storage/robot_modules
	ui_type = /datum/storage_ui/robot_modules
	use_sound = null

// Only the cyborg which has the model can open this.
/datum/storage/robot_modules/open(mob/user)
	if(holder.loc != user)
		return
	return ..()

// These stay in the order that the model lists them in, no matter when they were last used.
/datum/storage/robot_modules/get_displayed_contents()
	var/obj/item/robot_model/model = holder
	return model.get_stored_modules()

// Modules are a part of the cyborg, so searching it doesn't find them.
/datum/storage/robot_modules/return_inv()
	return list()

/datum/storage/robot_modules/can_be_inserted(obj/item/W, stop_messages = FALSE)
	return FALSE

// Clicking on the inventory stores the selected module.
/datum/storage/robot_modules/handle_attack_by(obj/item/I, mob/user)
	var/mob/living/silicon/robot/robby = user
	if(!istype(robby) || holder.loc != robby || I != robby.module_active)
		return FALSE

	robby.uneq_active()
	return TRUE

/datum/storage_ui/robot_modules
	var/list/shown_modules = list() // Everything that's on the screen, as modules can be used up while this is open.

/datum/storage_ui/robot_modules/show_to(mob/user)
	user.client.screen.Remove(shown_modules)
	shown_modules = storage.get_displayed_contents()
	return ..()

/datum/storage_ui/robot_modules/hide_from(mob/user)
	user.client?.screen.Remove(shown_modules)
	shown_modules.Cut()
	return ..()

// The width is based on how many modules there are in total, so that it doesn't change as they're equipped.
/datum/storage_ui/robot_modules/update_layout()
	var/obj/item/robot_model/model = storage.holder
	storage.storage_slots = length(model.modules)
	. = ..()
	for(var/obj/item/stack/stack in storage.get_displayed_contents())
		stack.show_amount()