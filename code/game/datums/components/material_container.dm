/datum/component/material_container
	// An associative list of /decl/material typepaths to their corresponding amounts in cm3.
	// This isn't an alist because those don't keep their order, and materials should be shown in the order they were provided.
	VAR_PRIVATE/list/_stored_materials = list()
	// A list of /decl/material typepaths for materials which should only be displayed if actually present.
	VAR_PRIVATE/list/_hidden_materials = list(
		/decl/material/durasteel, /decl/material/imperium, /decl/material/valhollide,
		/decl/material/verdantium, /decl/material/morphium
	)
	VAR_PRIVATE/_max_capacity = 0 // The total amount of materials in cm3 that this container can store.
	VAR_PRIVATE/_has_individual_storage // If TRUE, max_capacity applies per material type instead of across all materials.

/datum/component/material_container/initialise(list/accepted_materials, per_material_storage = TRUE)
	. = ..()
	if(!isatom(parent_datum))
		. = FALSE
		CRASH("A material container component was added to a non-atom: [parent_datum.type]!")

	for(var/material_type in accepted_materials)
		_stored_materials[material_type] = 0
	_has_individual_storage = per_material_storage

/datum/component/material_container/proc/set_max_capacity(new_max_capacity)
	_max_capacity = new_max_capacity

// Returns a boolean indicating whether the container can accept material_type.
/datum/component/material_container/proc/can_contain(material_type)
	return (material_type in _stored_materials)

// Returns TRUE if the provided amount of material_type can be added to the container.
/datum/component/material_container/proc/can_add_amount(material_type, amount)
	if(!can_contain(material_type))
		return FALSE
	var/new_amount = _has_individual_storage ? (_stored_materials[material_type] + amount) : (get_total_amount() + amount)
	return new_amount <= _max_capacity

// Adds amount of material_type to the container if possible.
/datum/component/material_container/proc/add_amount(material_type, amount)
	if(!can_add_amount(material_type, amount))
		return FALSE
	_stored_materials[material_type] += amount
	return TRUE

// Adds material sheets to the container.
// Returns the count of sheets successfully added.
/datum/component/material_container/proc/add_sheets(obj/item/stack/sheet/sheets)
	. = 0
	var/material_type = sheets.material.type
	var/per_unit = sheets.material.per_unit
	if(!can_add_amount(material_type, per_unit))
		return
	while(can_add_amount(material_type, per_unit))
		if(!sheets.use(1))
			break
		add_amount(material_type, per_unit)
		.++

// Returns TRUE if the provided amount of material_type can be removed from the container.
/datum/component/material_container/proc/can_remove_amount(material_type, amount)
	if(!can_contain(material_type))
		return FALSE
	return _stored_materials[material_type] >= amount

// Removes amount of material_type from the container if possible.
/datum/component/material_container/proc/remove_amount(material_type, amount)
	if(!can_remove_amount(material_type, amount))
		return FALSE
	_stored_materials[material_type] -= amount
	return TRUE

// Returns the total stored amount of the provided material type.
/datum/component/material_container/proc/get_type_amount(material_type)
	if(!can_contain(material_type))
		return 0
	return _stored_materials[material_type]

// Returns the storage capacity of the provided material type.
/datum/component/material_container/proc/get_total_type_capacity(material_type)
	if(!can_contain(material_type))
		return 0
	return _has_individual_storage ? _max_capacity : get_total_capacity()

// Returns the remaining storage capacity of the provided material type.
/datum/component/material_container/proc/get_remaining_type_capacity(material_type)
	if(!can_contain(material_type))
		return 0
	var/capacity = get_total_type_capacity(material_type)
	return _has_individual_storage ? (capacity - get_type_amount(material_type)) : (capacity - get_total_amount())

// Returns the total amount of all stored materials.
/datum/component/material_container/proc/get_total_amount()
	for(var/material_type, material_amount in _stored_materials)
		. += material_amount

// Returns the total capacity of the container.
/datum/component/material_container/proc/get_total_capacity()
	return _has_individual_storage ? _max_capacity * length(_stored_materials) : _max_capacity

// Returns an associative list containing all materials the container can accept and their associated amounts.
// If include_hidden is set to TRUE, then hidden materials are also included even if they aren't present.
/datum/component/material_container/proc/get_all_materials(include_hidden = FALSE)
	RETURN_TYPE(/list)

	. = list()
	for(var/material_type, material_amount in _stored_materials)
		if((material_type in _hidden_materials) && !material_amount && !include_hidden)
			continue
		.[material_type] = material_amount

// Ejects all stored material sheets onto the ground.
/datum/component/material_container/proc/eject_all_sheets()
	for(var/material_type in _stored_materials)
		eject_sheets(material_type, INFINITY)

// Ejects number of material_type sheets onto the ground.
// Returns the number of sheets ejected.
/datum/component/material_container/proc/eject_sheets(decl/material/material_type, number)
	var/sheet_path = material_type::sheet_path
	if(isnull(sheet_path))
		return 0
	var/per_unit = material_type::per_unit
	. = 0
	var/total_amount = round(_stored_materials[material_type] / per_unit)
	var/sheet_amount = min(total_amount, number)
	if(sheet_amount > 0 && remove_amount(material_type, sheet_amount * per_unit))
		. = sheet_amount
		while(sheet_amount > 0) // This might be more than what fits in one stack.
			var/stack_amount = min(sheet_amount, /obj/item/stack/sheet::max_amount)
			new sheet_path(GET_TURF(parent_datum), stack_amount)
			sheet_amount -= stack_amount

// Ejects any sheets that no longer fit, for after the maximum capacity has been lowered.
/datum/component/material_container/proc/eject_excess()
	for_no_type_check(var/decl/material/material_type, _stored_materials)
		eject_sheets(material_type, ceil(-get_remaining_type_capacity(material_type) / material_type::per_unit))

// Adds the provided material amounts to the container's stored materials.
// Returns the total amount of materials added.
/datum/component/material_container/proc/add_materials(list/added_materials, multiplier = 1)
	. = 0
	for(var/material_type, material_amount in added_materials)
		var/to_add = material_amount * multiplier
		if(add_amount(material_type, to_add))
			. += to_add

// Returns TRUE if the container has all of the required material amounts.
/datum/component/material_container/proc/has_materials(list/required_materials, multiplier = 1)
	for(var/material_type, material_amount in required_materials)
		if(can_contain(material_type))
			if(_stored_materials[material_type] < material_amount * multiplier)
				return FALSE
		else
			return FALSE
	return TRUE

// Removes the provided material amounts from the container's stored materials.
// Returns the total amount of materials removed.
/datum/component/material_container/proc/remove_materials(list/required_materials, multiplier = 1)
	. = 0
	for(var/material_type, material_amount in required_materials)
		var/to_remove = material_amount * multiplier
		if(remove_amount(material_type, to_remove))
			. += to_remove

// Returns the data that NanoUI windows need to list the stored materials, with amounts in sheets.
/datum/component/material_container/proc/get_ui_data()
	RETURN_TYPE(/list)

	. = list()
	var/list/materials = get_all_materials()
	for_no_type_check_assoc(var/decl/material/material_type, material_amount, materials)
		var/sheet_count = material_amount / material_type::per_unit
		. += list(alist(
			"id" = "[material_type]",
			"name" = material_type::name,
			"colour" = material_type::colour_code,
			"amount" = round(sheet_count, 0.01),
			"sheets" = floor(sheet_count) // How many can be ejected.
		))

// Returns the data that NanoUI windows need to list what something costs, and whether there's enough of each material.
/datum/component/material_container/proc/get_cost_ui_data(list/required_materials)
	RETURN_TYPE(/list)

	. = list()
	for(var/material_type, material_amount in required_materials)
		. += list(alist(
			"text" = get_material_text(material_type, material_amount),
			"enough" = can_remove_amount(material_type, material_amount)
		))

// Ejects sheets using a NanoUI window's "eject_sheets" and "amount" parameters.
// Returns a description of what was ejected, or null if the container can't hold that material.
/datum/component/material_container/proc/eject_from_topic(datum/topic_input/topic)
	var/decl/material/material_type = topic.get_path("eject_sheets")
	if(!can_contain(material_type))
		return null
	var/ejected_amount = eject_sheets(material_type, clamp(round(topic.get_num("amount") || 1), 1, /obj/item/stack/sheet::max_amount))
	return "Ejected [ejected_amount] sheet\s of [lowertext(material_type::name)]."

// Returns an amount of a material as text, in sheets.
/proc/get_material_text(decl/material/material_type, amount)
	return "[round(amount / material_type::per_unit, 0.01)] [lowertext(material_type::name)]"