////////////////////////////////
///// Construction datums //////
////////////////////////////////
/datum/component/construction/mecha
	radial_messages = TRUE // Displayed step messages should be visible to those nearby as well as the user.

	var/base_icon_state = null

	var/central_circuit = null
	var/peripherals_circuit = null
	var/optional_circuit = null
	var/optional_circuit_name = "targeting" // This should either be "targeting" or "medical".

	var/obj/item/stock_part/scanning_module/scanning_module = null
	var/obj/item/stock_part/capacitor/capacitor = null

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
	if(isnotnull(optional_circuit))
		. += list(
			list(
				"desc" = "The peripherals control module is secured.",
				"key" = optional_circuit,
				"action" = CONSTRUCTION_ACTION_DELETE,
				"message" = "installed [optional_circuit_name] module",
				"back_key" = /decl/tool/screwdriver,
				"back_message" = "unfastened peripherals control module"
			),
			list(
				"desc" = "The [optional_circuit_name] module is installed.",
				"key" = /decl/tool/screwdriver,
				"message" = "secured [optional_circuit_name] module",
				"back_key" = /decl/tool/crowbar,
				"back_message" = "removed [optional_circuit_name] module"
			)
		)

/datum/component/construction/mecha/proc/get_stock_part_steps()
	RETURN_TYPE(/list)

	. = list()
	if(isnotnull(scanning_module) && isnotnull(capacitor))
		. += list(
			list(
				"desc" = "The [optional_circuit_name] module is secured.",
				"key" = scanning_module,
				"action" = CONSTRUCTION_ACTION_DELETE,
				"message" = "installed [scanning_module::name]",
				"back_key" = /decl/tool/screwdriver,
				"back_message" = "unfastened [optional_circuit_name] module"
			),
			list(
				"desc" = "\A [scanning_module::name] is installed.",
				"key" = /decl/tool/screwdriver,
				"message" = "secured [scanning_module::name]",
				"back_key" = /decl/tool/crowbar,
				"back_message" = "removed [scanning_module::name]"
			),
			list(
				"desc" = "The [scanning_module::name] is secured.",
				"key" = capacitor,
				"action" = CONSTRUCTION_ACTION_DELETE,
				"message" = "installed [capacitor::name]",
				"back_key" = /decl/tool/screwdriver,
				"back_message" = "unfastened [scanning_module::name]"
			),
			list(
				"desc" = "\A [capacitor::name] is installed.",
				"key" = /decl/tool/screwdriver,
				"message" = "secured [capacitor::name]",
				"back_key" = /decl/tool/crowbar,
				"back_message" = "removed [capacitor::name]"
			)
		)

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