/*
 * Construction
 *
 * This is a heavily modified version of tgstation's /datum/component/construction.
 *
 * It's for things which are built by using the right items on them in order, one step at a time.
 * Each step is a list, which can have:
 *	"key" - What it needs, which can be either a type of item or a /decl/tool type.
 *	"amount" - How much of the key it uses, if that's a stack.
 *	"action" - What happens to the item. CONSTRUCTION_ACTION_DELETE uses it up, otherwise the user keeps it.
 *	"message" - The balloon alert for finishing it.
 *	"desc" and "icon_state" - What the holder looks like while it's waiting for this step.
 *	"back_key" - Undoes the step before this one, which gives back whatever that used. Leave it out for steps that can't be undone.
 *	"back_message" - The balloon alert for undoing the step before this one.
 *	"no_refund" - If TRUE, undoing this step doesn't give anything back.
 */
#define FORWARD 1
#define BACKWARD -1

#define CONSTRUCTION_ACTION_DELETE "delete"

/datum/component/construction
	var/list/steps
	var/index = 1 // The step that we're waiting for.

	// What we make when every step is done.
	// This replaces the holder if it's an atom, or gets added to it in place of this component if it's another component.
	var/result

	var/radial_messages = FALSE // If TRUE, balloon alerts for step completion will be displayed radially instead of just to the user.

/datum/component/construction/initialise()
	. = ..()
	if(!isatom(parent_datum))
		. = FALSE
		CRASH("A construction component was added to a non-atom: [parent_datum.type]!")
	update_holder()

/datum/component/construction/on_attack_by(obj/item/I, mob/user)
	return check_step(I, user)

/datum/component/construction/proc/check_step(obj/item/used_item, mob/living/user)
	var/diff = is_right_key(used_item)
	if(diff && custom_action(diff, used_item, user))
		update_index(diff)
		return TRUE
	return FALSE

/datum/component/construction/proc/is_right_key(obj/item/used_item) // returns index step
	var/list/step = steps[index]
	if(is_tool_or_type(used_item, step["key"]))
		return FORWARD //to the first step -> forward
	else if(isnotnull(step["back_key"]) && is_tool_or_type(used_item, step["back_key"]))
		return BACKWARD //to the last step -> backwards
	return FALSE

/datum/component/construction/proc/custom_action(diff, obj/item/used_item, mob/living/user)
	var/target_index = index + diff
	var/list/current_step = steps[index]
	var/list/target_step

	if(target_index > 0 && target_index <= length(steps))
		target_step = steps[target_index]

	. = TRUE

	var/atom/holder = parent_datum
	// The item could be several tools at once, so this goes by the one that the step asked for.
	var/used_key = diff == FORWARD ? current_step["key"] : current_step["back_key"]
	if(used_key == /decl/tool/welder)
		var/obj/item/welding_torch/W = used_item
		if(!W.remove_fuel(0, user))
			return FALSE
		playsound(holder, 'sound/items/Welder2.ogg', 50, 1)
	else if(ispath(used_key, /decl/tool))
		var/decl/tool/tool = GET_DECL_INSTANCE(used_key)
		playsound(holder, tool.use_sound, 50, 1)

	else if(iscable(used_item))
		var/obj/item/stack/cable_coil/C = used_item
		if(C.amount < current_step["amount"])
			to_chat(user, SPAN_WARNING("There's not enough cable to finish the task."))
			return FALSE
		C.use(current_step["amount"])
		playsound(holder, 'sound/items/Deconstruct.ogg', 50, 1)
	else if(istype(used_item, /obj/item/stack))
		var/obj/item/stack/S = used_item
		if(S.amount < current_step["amount"])
			to_chat(user, SPAN_WARNING("There's not enough material in this stack."))
			return FALSE
		S.use(current_step["amount"])

	if(diff == FORWARD && current_step["action"] == CONSTRUCTION_ACTION_DELETE)
		qdel(used_item)

	if(. && diff == BACKWARD && isnotnull(target_step) && !target_step["no_refund"])
		var/target_step_key = target_step["key"]
		if(target_step["action"] == CONSTRUCTION_ACTION_DELETE)
			new target_step_key(GET_TURF(holder))
		else if(ispath(target_step_key, /obj/item/stack) && target_step["amount"])
			new target_step_key(GET_TURF(holder), target_step["amount"])

	if(.)
		var/list/step = steps[index]
		var/message = null
		if(diff == FORWARD && isnotnull(step["message"]))
			message = step["message"]
		else if(diff == BACKWARD && isnotnull(step["back_message"]))
			message = step["back_message"]
		if(isnotnull(message))
			if(radial_messages)
				holder.balloon_alert_visible(message)
			else
				holder.balloon_alert(user, message)

/datum/component/construction/proc/update_holder()
	var/list/step = steps[index]
	var/atom/holder = parent_datum
	if(isnotnull(step["desc"]))
		holder.desc = step["desc"]
	if(isnotnull(step["icon_state"]))
		holder.icon_state = step["icon_state"]

/datum/component/construction/proc/on_step()
	if(index > length(steps)) // The last step has been completed.
		spawn_result()
	else
		update_holder()

/datum/component/construction/proc/update_index(diff)
	index += diff
	on_step()

/datum/component/construction/proc/spawn_result()
	var/atom/holder = parent_datum
	if(ispath(result, /datum/component))
		holder.remove_component(src)
		holder.add_component(result)
	else if(isnotnull(result))
		new result(GET_TURF(holder))
		qdel(holder)

/*
 * Unordered Construction
 *
 * The same thing, but its steps are just a list of keys which can be done in any order and can't be undone.
 */
/datum/component/construction/unordered/check_step(obj/item/used_item, mob/living/user)
	for(var/key in steps)
		if(is_tool_or_type(used_item, key) && custom_action(key, used_item, user))
			steps.Remove(key)
			on_step()
			return TRUE
	return FALSE

/datum/component/construction/unordered/custom_action(key, obj/item/used_item, mob/living/user)
	return TRUE

/datum/component/construction/unordered/update_holder()
	return

/datum/component/construction/unordered/on_step()
	if(!length(steps))
		spawn_result()