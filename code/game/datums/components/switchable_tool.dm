/*
 * Switchable Tool
 *
 * Lets an item switch between modes, which each count as different types of tool.
 * With two modes it swaps straight to the other one, and with more it opens a radial menu to choose from.
 * The item has to call switch_tool() from attack_self(), and can set its icon for each mode in update_icon() by checking iswrench(src) and so on.
 */
/datum/component/switchable_tool
	VAR_PRIVATE/list/modes // Each of these is an alist to use for the item's tool_types.
	VAR_PRIVATE/current_mode = 1
	VAR_PRIVATE/switch_sound

/datum/component/switchable_tool/initialise(list/modes, switch_sound = 'sound/effects/pop.ogg')
	. = ..()
	if(!isitem(parent_datum))
		. = FALSE
		CRASH("A switchable tool component was added to a non-item: [parent_datum.type]!")
	if(length(modes) < 2)
		. = FALSE
		CRASH("A switchable tool component was added to [parent_datum.type] with less than two modes!")

	src.modes = modes
	src.switch_sound = switch_sound

	// Items start off in their first mode.
	var/obj/item/parent = parent_datum
	parent.tool_types = modes[current_mode]

/datum/component/switchable_tool/get_examine_text(mob/user)
	return SPAN_INFO("It's in <em>[get_mode_name(current_mode)]</em> mode. Use it in your hand to change this.")

// Returns the /decl/tool instances of the tools which a mode counts as.
/datum/component/switchable_tool/proc/get_mode_tools(mode)
	RETURN_TYPE(/list/decl/tool)

	. = list()
	for(var/tool_type in modes[mode])
		. += GET_DECL_INSTANCE(tool_type)

// Returns the names of the tools which a mode counts as, IE "wrench" or "crowbar and wirecutters".
/datum/component/switchable_tool/proc/get_mode_name(mode)
	var/list/tool_names = list()
	for(var/decl/tool/tool in get_mode_tools(mode))
		tool_names += tool.name
	return english_list(tool_names)

// Changes the mode on behalf of the user, asking them which one if there are more than two.
/datum/component/switchable_tool/proc/choose_mode(mob/user)
	set waitfor = FALSE

	if(length(modes) == 2)
		set_mode(current_mode == 1 ? 2 : 1, user)
		return

	var/list/modes_by_name = list()
	var/list/choices = list()
	for(var/mode in 1 to length(modes))
		var/mode_name = get_mode_name(mode)
		var/decl/tool/tool = get_mode_tools(mode)[1] // The menu shows the first tool of each mode.
		modes_by_name[mode_name] = mode
		choices[mode_name] = image(icon = tool.menu_icon, icon_state = tool.menu_icon_state)

	var/chosen_name = show_radial_menu(user, user, choices, held_item = parent_datum)
	if(isnull(chosen_name) || GC_DESTROYED(src)) // They closed the menu, or the tool was destroyed while it was open.
		return
	set_mode(modes_by_name[chosen_name], user)

/datum/component/switchable_tool/proc/set_mode(new_mode, mob/user)
	if(new_mode == current_mode)
		return

	var/obj/item/parent = parent_datum
	current_mode = new_mode
	parent.tool_types = modes[current_mode]
	parent.update_icon()

	if(isnotnull(switch_sound))
		playsound(parent, switch_sound, 50, 0)
	to_chat(user, SPAN_NOTICE("You switch \the [parent] to [get_mode_name(current_mode)] mode."))
	user.update_inv_l_hand()
	user.update_inv_r_hand()
	parent.add_fingerprint(user)

// Changes the mode of this if it's a switchable tool.
/obj/item/proc/switch_tool(mob/user)
	GET_COMPONENT(switcher, /datum/component/switchable_tool)
	switcher?.choose_mode(user)