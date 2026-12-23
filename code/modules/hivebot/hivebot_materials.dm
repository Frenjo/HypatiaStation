/*
 * Hivebot Materials
 *
 * These are kept in the mainframe's own small store and any hivebot silos, see structures/silo.dm.
 * Anything that's added fills the mainframe first, while anything that's spent comes out of the silos first.
 */
/datum/hivebot_hive
	// Every material that we can store.
	var/static/list/accepted_materials = list(
		/decl/material/steel, /decl/material/glass, /decl/material/gold,
		/decl/material/silver, /decl/material/plasma
	)
	// What each type of ore is smelted into.
	var/static/list/ore_materials = list(
		/obj/item/ore/iron = /decl/material/steel,
		/obj/item/ore/glass = /decl/material/glass,
		/obj/item/ore/gold = /decl/material/gold,
		/obj/item/ore/silver = /decl/material/silver,
		/obj/item/ore/plasma = /decl/material/plasma
	)

// Returns everything that we can spend materials from, in the order that they're used.
/datum/hivebot_hive/proc/get_material_containers()
	RETURN_TYPE(/list/datum/component/material_container)

	. = list()
	for_no_type_check(var/obj/machinery/hivebot/silo/silo, get_online_structures(/obj/machinery/hivebot/silo))
		. += silo.get_component(/datum/component/material_container)
	if(isnotnull(mainframe))
		. += mainframe.get_component(/datum/component/material_container)

// Returns how much of a material we can spend, in cm3.
// When checking several materials, get the containers once and provide them each time.
/datum/hivebot_hive/proc/get_material_amount(material_type, list/datum/component/material_container/containers = get_material_containers())
	. = 0
	for_no_type_check(var/datum/component/material_container/container, containers)
		. += container.get_type_amount(material_type)

/datum/hivebot_hive/proc/has_materials(alist/cost, list/datum/component/material_container/containers = get_material_containers())
	for(var/material_type, amount in cost)
		if(get_material_amount(material_type, containers) < amount)
			return FALSE
	return TRUE

// Returns TRUE if a hivebot's tool can be filled from this.
/datum/hivebot_hive/proc/is_material_store(atom/target)
	return target == mainframe || istype(target, /obj/machinery/hivebot/silo)

// Returns TRUE if a store shares its materials with the rest of our hive.
/datum/hivebot_hive/proc/is_store_online(atom/movable/store)
	return store == mainframe || (store in get_online_structures(/obj/machinery/hivebot/silo))

// Takes up to some sheets of steel from our mainframe or silo to fill a hivebot's tool. Returns how many sheets it took.
/datum/hivebot_hive/proc/take_steel(atom/movable/store, mob/user, sheets)
	if(!is_store_online(store))
		to_chat(user, SPAN_WARNING("\The [store] isn't working."))
		return 0
	sheets = min(sheets, floor(get_material_amount(/decl/material/steel) / (1 MATERIAL_SHEET)))
	if(!sheets)
		to_chat(user, SPAN_WARNING("Your hive doesn't have any steel."))
		return 0
	use_materials(alist(/decl/material/steel = sheets MATERIAL_SHEETS))
	return sheets

// Spends some materials. Returns TRUE if we had enough, otherwise nothing is spent.
/datum/hivebot_hive/proc/use_materials(alist/cost)
	var/list/datum/component/material_container/containers = get_material_containers()
	if(!has_materials(cost, containers))
		return FALSE
	for(var/material_type, amount in cost)
		var/amount_left = amount
		for_no_type_check(var/datum/component/material_container/container, containers)
			var/used = min(amount_left, container.get_type_amount(material_type))
			container.remove_amount(material_type, used)
			amount_left -= used
	return TRUE

// Drops some sheets for a hivebot or the crew to pick up. Returns how many there were.
/datum/hivebot_hive/proc/drop_materials(material_type, sheets)
	. = 0
	for_no_type_check(var/datum/component/material_container/container, get_material_containers())
		. += container.eject_sheets(material_type, sheets - .)

// Puts some materials back into our stores, or drops them beside a place if there isn't room.
/datum/hivebot_hive/proc/refund_materials(alist/cost, atom/place)
	var/list/datum/component/material_container/containers = get_material_containers()
	for(var/material_type, amount in cost)
		var/added = FALSE
		for_no_type_check(var/datum/component/material_container/container, containers)
			if(container.add_amount(material_type, amount))
				added = TRUE
				break
		var/decl/material/material = material_type
		var/sheet_path = material::sheet_path
		if(!added && isnotnull(sheet_path))
			new sheet_path(GET_TURF(place), floor(amount / material::per_unit))

// Returns the material that we'd get from some ore or sheets, or null if we can't use them.
/datum/hivebot_hive/proc/get_accepted_material(obj/item/thing)
	var/obj/item/stack/sheet/sheets = thing
	if(!istype(sheets))
		return ore_materials[thing.type]
	if(isnull(sheets.matter_amounts)) // Cyborg sheets refill for free.
		return null
	var/material_type = sheets.material?.type
	return (material_type in accepted_materials) ? material_type : null

// Adds sheets, ore, or a bag of either to one of our stores. Returns FALSE if it isn't any of those.
// A store that can't smelt only holds sheets, and isn't connected to our others. ore_yield is how many sheets each piece of ore makes.
/datum/hivebot_hive/proc/insert_materials(obj/item/I, mob/user, atom/movable/store, can_smelt = TRUE, ore_yield = 1)
	var/list/obj/item/things = list(I)
	if(istype(I, /obj/item/bag/ore) || istype(I, /obj/item/bag/sheetsnatcher))
		I.storage.hide_from(user)
		things = I.contents.Copy()
		if(!length(things))
			to_chat(user, SPAN_WARNING("\The [I] is empty."))
			return TRUE
	else if(!istype(I, /obj/item/stack/sheet) && !istype(I, /obj/item/ore))
		return FALSE

	var/list/datum/component/material_container/containers = list()
	if(can_smelt && is_store_online(store))
		for_no_type_check(var/datum/component/material_container/container, get_material_containers())
			containers.Insert(1, container) // The other way around from how they're spent.
	else
		containers += store.get_component(/datum/component/material_container)

	var/alist/added = alist()
	var/problem = null // Why we couldn't use the last thing that we tried.
	for_no_type_check(var/obj/item/thing, things)
		var/material_type = get_accepted_material(thing)
		if(isnull(material_type))
			problem = "\The [store] can't use \the [thing]."
			continue
		var/is_sheets = istype(thing, /obj/item/stack/sheet)
		if(!is_sheets && !can_smelt)
			problem = "\The [store] needs power to smelt ore."
			continue

		var/added_sheets = 0
		for_no_type_check(var/datum/component/material_container/container, containers)
			if(is_sheets)
				added_sheets += container.add_sheets(thing)
			else if(container.add_amount(material_type, ore_yield MATERIAL_SHEETS))
				added_sheets += ore_yield
				qdel(thing)
			if(GC_DESTROYED(thing))
				break
		if(added_sheets)
			added[material_type] += added_sheets
		else
			problem = "\The [store] can't hold any more of that."

	if(!length(added))
		to_chat(user, SPAN_WARNING(problem))
		return TRUE

	var/list/descriptions = list()
	for_no_type_check_assoc(var/decl/material/material_type, amount, added)
		descriptions += "[round(amount, 0.01)] [lowertext(material_type::name)]"
		if(is_outsider(user))
			sheets_given += amount
	var/description = english_list(descriptions)
	user.visible_message(
		SPAN_INFO("[user] adds some materials to \the [store]."),
		SPAN_INFO("You add [description] to \the [store].")
	)
	report_outsider(user, SPAN_NOTICE("[user] has added [description] to \the [store]."))
	return TRUE

// Returns what anything that we make comes out of, or null if there's nothing left. This is whichever silo is closest to our camera, but the
// mainframe comes before any silos on other levels if it's on the same one as our camera.
/datum/hivebot_hive/proc/get_dispenser()
	RETURN_TYPE(/atom/movable)

	. = mainframe
	var/turf/mainframe_turf = GET_TURF(mainframe)
	var/turf/camera = GET_TURF(mainframe?.get_camera_radar()) || mainframe_turf
	var/nearest_distance = (isnotnull(mainframe_turf) && mainframe_turf.z == camera.z) ? 1000 : INFINITY
	for_no_type_check(var/obj/machinery/hivebot/silo/silo, get_online_structures(/obj/machinery/hivebot/silo))
		var/distance = silo.z == camera?.z ? get_dist(silo, camera) : 1000 // Another level is always further away.
		if(distance < nearest_distance)
			nearest_distance = distance
			. = silo

// Creates something next to our dispenser or another source, which is given the provided argument. Returns the new item.
/datum/hivebot_hive/proc/dispense(item_type, argument, atom/movable/source = get_dispenser())
	RETURN_TYPE(/obj/item)

	. = new item_type(get_open_turf_beside(source), argument)
	source.visible_message(SPAN_INFO("\The [source] dispenses \a [.]."))

// Makes a kit, which a hivebot can unpack into a structure. Returns the kit, or null if we can't make it.
/datum/hivebot_hive/proc/make_kit(decl/hivebot_blueprint/blueprint)
	RETURN_TYPE(/obj/item/hivebot_kit)

	if(isnull(get_dispenser()) || !can_make_structure(blueprint))
		return null
	if(!use_materials(blueprint.kit_cost))
		return null
	return dispense(/obj/item/hivebot_kit, blueprint)

// Drops half of everything in a store which has been destroyed. The rest is lost.
/proc/drop_half_materials(atom/movable/store)
	var/datum/component/material_container/container = store.get_component(/datum/component/material_container)
	for_no_type_check_assoc(var/decl/material/material_type, amount, container.get_all_materials())
		container.eject_sheets(material_type, floor(amount / material_type::per_unit / 2))

/*
 * Giving the station materials
 *
 * Hivebots can empty their sheet snatchers into the station's machines, which load each stack in their own way.
 */
/obj/item/bag/sheetsnatcher/robot/hivebot/handle_attack(atom/thing, mob/source)
	var/mob/living/silicon/robot/hivebot/hivebot = source
	if(!istype(hivebot) || !istype(thing, /obj/machinery) || istype(thing, /obj/machinery/hivebot) || isnull(thing.get_component(/datum/component/material_container)))
		return ..()
	hivebot.give_sheets(src, thing)
	return TRUE

/mob/living/silicon/robot/hivebot/proc/give_sheets(obj/item/bag/sheetsnatcher/bag, obj/machinery/machine)
	var/datum/storage/bag/sheet_snatcher/storage = bag.storage
	var/sheets_before = storage.get_sheet_count()
	if(!sheets_before)
		to_chat(src, SPAN_WARNING("\The [bag] is empty."))
		return
	storage.hide_from(src)
	for(var/obj/item/stack/sheet/sheets in bag.contents.Copy())
		machine.attack_by(sheets, src)
		if(stat != CONSCIOUS || !Adjacent(machine))
			break
	var/sheets_given = sheets_before - storage.get_sheet_count()
	if(sheets_given)
		hivebot_hive?.purpose?.on_sheets_given(hivebot_hive, sheets_given)

/mob/living/silicon/robot/hivebot/is_listed_on_robotics_console()
	return !!hivebot_hive?.purpose?.is_on_robotics_console