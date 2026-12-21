/*
 * Base AI Module
 */
/obj/item/ai_module
	name = "\improper AI module"
	desc = "An AI Module for transmitting encrypted instructions to the AI."
	icon = 'icons/obj/items/module.dmi'
	icon_state = "std_mod"
	item_state = "electronic"

	obj_flags = OBJ_FLAG_CONDUCT
	force = 5.0
	w_class = WEIGHT_CLASS_SMALL
	throwforce = 5.0
	throw_speed = 3
	throw_range = 15

	origin_tech = alist(/decl/tech/programming = 3)

// Returns TRUE if this is ready to be used, and tells the user what's missing if it isn't.
/obj/item/ai_module/proc/can_install(mob/user)
	return TRUE

// Changes the target's laws. Returns TRUE if they've been changed.
/obj/item/ai_module/proc/install(mob/living/silicon/target, mob/user)
	if(!can_install(user))
		return FALSE

	transmitInstructions(target, user)
	to_chat(target.get_active_body(), SPAN_INFO("These are your laws now:"))
	target.show_laws()
	return TRUE

/obj/item/ai_module/proc/transmitInstructions(mob/living/silicon/target, mob/sender)
	to_chat(target.get_active_body(), SPAN_NOTICE("[sender] has uploaded a change to the laws you must follow, using a [name]. From now on: "))
	var/time = time2text(world.realtime,"hh:mm:ss")
	GLOBL.lawchanges.Add("[time] <B>:</B> [sender.name]([sender.key]) used [name] on [target.name]([target.key])")