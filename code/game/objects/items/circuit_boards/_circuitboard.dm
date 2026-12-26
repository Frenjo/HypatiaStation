/*
 * Circuit Board
 *
 * Common Parts: Igniter, timer, infra-red laser, infra-red sensor, t_scanner, capacitor,
 * valve, sensor unit, micro-manipulator, console screen, beaker, micro-laser, matter bin, power cells.
 *
 * Note: Once everything is added to the public areas, will add m_amt and g_amt to circuit boards since autolathe won't be able
 * to destroy them and players will be able to make replacements.
 */
/obj/item/circuitboard
	name = "circuit board"
	icon = 'icons/obj/items/module.dmi'
	icon_state = "id_mod"
	item_state = "electronic"

	density = FALSE
	anchored = FALSE

	w_class = WEIGHT_CLASS_SMALL

	origin_tech = alist(/decl/tech/programming = 2)

	var/build_path = null
	var/board_type = "computer"
	var/list/req_components = null
	var/frame_desc = null
	var/contain_parts = TRUE // If FALSE, the parts are kept outside of the machine, for ones which would mistake them for whatever else is inside.

	// An associative list of machine types to descriptions, for boards which can build several kinds of machine. A multitool chooses between them.
	var/alist/build_choices = null

	// The settings that this has kept from the computer it was last inside, see save_settings().
	var/alist/saved_settings = null

/obj/item/circuitboard/get_examine_text()
	. = ..()
	if(isnotnull(build_choices))
		. += SPAN_INFO("A <em>multitool</em> can change what it builds.")

/obj/item/circuitboard/attack_tool(obj/item/tool, mob/user)
	if(isnotnull(build_choices) && ismultitool(tool))
		var/list/options = list()
		for(var/machine_path, description in build_choices)
			options[capitalize(description)] = machine_path
		var/choice = input(user, "What should this circuit board build?", "Multitool-Circuitboard Interface") as null | anything in options
		if(isnull(choice) || GC_DESTROYED(src) || user.incapacitated() || !user.Adjacent(src))
			return TRUE
		set_build_choice(options[choice])
		to_chat(user, SPAN_NOTICE("You set \the [src] to build a [build_choices[build_path]]."))
		return TRUE

	return ..()

// Makes this build one of its build_choices.
/obj/item/circuitboard/proc/set_build_choice(machine_path)
	build_path = machine_path
	name = "circuit board ([build_choices[machine_path]])"

// Builds the machine that this is for out of a finished frame, which this should be inside. Returns the machine.
/obj/item/circuitboard/proc/build_machine(obj/frame)
	var/obj/machinery/machine = new build_path(frame.loc)
	machine.take_frame_parts(frame, contain_parts) // Things like disposal don't want their parts in them.
	load_settings(machine)
	return machine

/*
 * save_settings()
 *
 * Called when the computer that this is inside gets taken apart.
 * This keeps its settings and exactly what kind of computer it was, as several of them can share a board.
 */
/obj/item/circuitboard/proc/save_settings(obj/machinery/computer)
	if(computer.type != build_path)
		build_path = computer.type
		name = "circuit board ([computer.name])"

	saved_settings = alist()
	for(var/setting in computer.get_board_settings())
		// Changing the board to build something else shouldn't leave it with this one's name.
		if(computer.vars[setting] != initial(computer.vars[setting]))
			saved_settings[setting] = computer.vars[setting]

// Called when a computer is built with this, to give it back whatever was saved.
/obj/item/circuitboard/proc/load_settings(obj/machinery/computer)
	for(var/setting, value in saved_settings)
		computer.vars[setting] = value