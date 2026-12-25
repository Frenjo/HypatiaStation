////////////////////////////////
///// Construction datums //////
////////////////////////////////
/datum/component/construction/mecha
	radial_messages = TRUE // Displayed step messages should be visible to those nearby as well as the user.

	var/base_icon_state = null

	var/central_circuit = null
	var/peripherals_circuit = null

/datum/component/construction/mecha/initialise()
	steps = get_steps()
	. = ..()

/datum/component/construction/mecha/proc/get_steps()
	RETURN_TYPE(/list)

	. = get_frame_steps() + get_circuit_steps() + get_stock_part_steps() + get_other_steps()
	if(isnotnull(steps)) // Not every exosuit has its own final steps.
		. += steps

/datum/component/construction/mecha/proc/get_frame_steps()
	RETURN_TYPE(/list)

	. = list(
		list(
			"desc" = "The hydraulic systems are disconnected.",
			"key" = /decl/tool/wrench,
			"message" = "connected hydraulic systems"
		),
		list(
			"desc" = "The hydraulic systems are connected.",
			"key" = /decl/tool/screwdriver,
			"message" = "activated hydraulic systems",
			"back_key" = /decl/tool/wrench,
			"back_message" = "disconnected hydraulic systems"
		),
		list(
			"desc" = "The hydraulic systems are active.",
			"key" = /obj/item/stack/cable_coil,
			"amount" = 4,
			"message" = "added wiring",
			"back_key" = /decl/tool/screwdriver,
			"back_message" = "deactivated hydraulic systems"
		),
		list(
			"desc" = "The wiring is added.",
			"key" = /decl/tool/wirecutters,
			"message" = "adjusted wiring",
			"back_key" = /decl/tool/screwdriver,
			"back_message" = "removed wiring"
		)
	)

/datum/component/construction/mecha/proc/get_circuit_steps()
	RETURN_TYPE(/list)

	. = list(
		list(
			"desc" = "The wiring is adjusted.",
			"key" = central_circuit,
			"action" = CONSTRUCTION_ACTION_DELETE,
			"message" = "installed central control module",
			"back_key" = /decl/tool/screwdriver,
			"back_message" = "disconnected wiring"
		),
		list(
			"desc" = "The central control module is installed.",
			"key" = /decl/tool/screwdriver,
			"message" = "secured central control module",
			"back_key" = /decl/tool/crowbar,
			"back_message" = "removed central control module"
		),
		list(
			"desc" = "The central control module is secured.",
			"key" = peripherals_circuit,
			"action" = CONSTRUCTION_ACTION_DELETE,
			"message" = "installed peripherals control module",
			"back_key" = /decl/tool/screwdriver,
			"back_message" = "unfastened central control module"
		),
		list(
			"desc" = "The peripherals control module is installed.",
			"key" = /decl/tool/screwdriver,
			"message" = "secured peripherals control module",
			"back_key" = /decl/tool/crowbar,
			"back_message" = "removed peripherals control module"
		)
	)

/datum/component/construction/mecha/proc/get_stock_part_steps()
	RETURN_TYPE(/list)

	. = list()

/datum/component/construction/mecha/proc/get_other_steps()
	RETURN_TYPE(/list)

	. = list()

// Welding an exosuit is instant and doesn't use any fuel, as long as the welder is lit.
/datum/component/construction/mecha/use_tool(tool_type, diff, obj/item/used_item, mob/living/user, amount = 0)
	if(tool_type != /decl/tool/welder)
		return ..()

	var/obj/item/welding_torch/torch = used_item
	if(!torch.remove_fuel(0, user))
		return FALSE
	playsound(parent_datum, 'sound/items/Welder2.ogg', 50, 1)
	return TRUE

/datum/component/construction/mecha/update_holder()
	. = ..()
	// By default, each step in mech construction has a single icon_state:
	// "[base_icon_state][index - 1]"
	// For example, Ripley's step 1 icon_state is "ripley0".
	if(!steps[index]["icon_state"] && base_icon_state)
		var/atom/holder = parent_datum
		holder.icon_state = "[base_icon_state][index - 1]"