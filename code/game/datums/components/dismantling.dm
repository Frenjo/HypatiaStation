/*
 * Dismantling
 *
 * Takes a machine apart once its maintenance panel is open if it has one, see MACHINERY_FLAG_CAN_DISMANTLE.
 * Machines can have extra steps by setting their dismantling_type to a subtype of this.
 *
 * The steps are written in the same way as an exosuit's, in the order that they'd be done while building the machine.
 * They start off completed, so taking the machine apart undoes them from the last one to the first.
 * The last step's "back_key" is the first thing to be done, and the first step's "back_key" is what finally dismantles it.
 *
 * Steps can also have "broken", which makes the machine count as broken for as long as it's on that step if it's TRUE.
 */
/datum/component/construction/machinery/dismantling
	steps = list(
		list("back_key" = /decl/tool/crowbar)
	)

/datum/component/construction/machinery/dismantling/initialise()
	index = length(steps)
	return ..()

// Machines pass tools on from attack_tool() instead, as that's before their other uses and needs the panel to be open.
/datum/component/construction/machinery/dismantling/on_attack_by(obj/item/I, mob/user)
	return FALSE

// Returns TRUE if anything has been undone yet. The maintenance panel can't be closed until it's all been put back.
/datum/component/construction/machinery/dismantling/proc/has_started()
	return index < length(steps)

/datum/component/construction/machinery/dismantling/use_item(diff, obj/item/used_item, mob/living/user)
	var/obj/machinery/machine = parent_datum
	var/is_finishing = diff == BACKWARD && index == 1
	if(is_finishing && !machine.can_dismantle(user))
		return FALSE
	if(!..())
		return FALSE
	// This could have changed while they were working.
	return machine.can_reach_parts() && (!is_finishing || machine.can_dismantle(user))

/datum/component/construction/machinery/dismantling/update_index(diff)
	var/obj/machinery/machine = parent_datum
	if(steps[index]["broken"])
		machine.stat &= ~BROKEN
	. = ..()
	if(index > 0 && steps[index]["broken"])
		machine.stat |= BROKEN

/datum/component/construction/machinery/dismantling/on_fully_undone()
	var/obj/machinery/machine = parent_datum
	create_frame()
	machine.dismantle()

// Creates the frame which the machine leaves behind, still with its cables.
/datum/component/construction/machinery/dismantling/proc/create_frame()
	var/obj/machinery/machine = parent_datum
	var/obj/machinery/constructable_frame/machine_frame/frame = new /obj/machinery/constructable_frame/machine_frame(machine.loc)
	frame.state = 2
	frame.icon_state = "box_1"