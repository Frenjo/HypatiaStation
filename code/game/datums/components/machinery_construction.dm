/*
 * Machinery Construction
 *
 * The parts of construction which are the same for frames and for the machines that they turn into.
 * Its messages go in the chat, and using cable or sheets of material can take time as well.
 */
// Returns TRUE for anything that this step needs, so that nobody hits it because they didn't have enough cable.
/datum/component/construction/machinery/check_step(obj/item/used_item, mob/living/user)
	if(!is_right_key(used_item))
		return FALSE
	. = ..()
	return TRUE

/datum/component/construction/machinery/use_stack(amount, obj/item/stack/used_stack, mob/living/user)
	if(iscable(used_stack))
		var/decl/tool/cable_coil/cable = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		return use_tool(cable.type, FORWARD, used_stack, user, amount) && cable.use_up(used_stack, amount)

	if(used_stack.amount >= amount)
		var/atom/holder = parent_datum
		var/old_index = index
		playsound(holder, 'sound/items/Deconstruct.ogg', 50, 1)
		if(!do_after(user, user.start_work(steps[index]["delay"]), holder, bar_over_user = TRUE) || GC_DESTROYED(holder) || index != old_index)
			return FALSE
	return ..()

/datum/component/construction/machinery/show_message(message, mob/living/user)
	to_chat(user, message)