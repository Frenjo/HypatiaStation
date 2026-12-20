/*
 * Hive
 *
 * Everything that a mainframe shares with its hivebots. This outlives the mainframe, as its hivebots can too.
 */
/datum/hive
	var/mob/living/silicon/hive_mainframe/mainframe = null
	var/list/mob/living/silicon/robot/hivebot/hivebots = list()
	var/list/obj/machinery/hive/structures = list()

/datum/hive/New(mob/living/silicon/hive_mainframe/new_mainframe)
	. = ..()
	mainframe = new_mainframe
	last_systems_update = world.time

/datum/hive/Destroy()
	GLOBL.awakened_hives.Remove(src)
	last_body = null
	for_no_type_check(var/mob/living/silicon/robot/hivebot/hivebot, hivebots)
		hivebot.hive = null
	hivebots.Cut()
	for_no_type_check(var/obj/machinery/hive/structure, structures)
		structure.hive = null
	structures.Cut()
	mainframe = null
	return ..()

// Tells our player something, wherever they are.
/datum/hive/proc/tell_player(message)
	if(isnotnull(mainframe))
		to_chat(mainframe.get_active_body(), message)

/datum/hive/proc/is_outsider(mob/living/user)
	return !istype(user) || user.get_hive() != src

// Tells our player about something that somebody's done, unless they're part of the hive.
/datum/hive/proc/report_outsider(mob/living/user, message)
	if(is_outsider(user))
		tell_player(message)

// Adds a hivebot to this hive, and removes it from any other.
/datum/hive/proc/add_hivebot(mob/living/silicon/robot/hivebot/hivebot)
	if(hivebot.hive == src)
		return
	hivebot.hive?.remove_hivebot(hivebot)
	hivebot.hive = src
	hivebots.Add(hivebot)
	update_radio(hivebot)

/datum/hive/proc/remove_hivebot(mob/living/silicon/robot/hivebot/hivebot)
	hivebots.Remove(hivebot)
	hivebot.hive = null
	update_radio(hivebot)
	if(mainframe?.picked_hivebot == hivebot)
		mainframe.picked_hivebot = null

/datum/hive/proc/add_structure(obj/machinery/hive/structure)
	structure.hive = src
	structures.Add(structure)

/datum/hive/proc/remove_structure(obj/machinery/hive/structure)
	structures.Remove(structure)
	structure.hive = null
	if(mainframe?.picked_structure == structure)
		mainframe.picked_structure = null

// Returns how many hivebots we have, including any that are being built.
/datum/hive/proc/count_hivebots()
	. = length(hivebots)
	for(var/obj/machinery/hive/fabricator/fabricator in structures)
		if(fabricator.is_building())
			.++

// Returns the models that our hivebots can use, with their names as the keys.
/datum/hive/proc/get_hivebot_models()
	RETURN_TYPE(/list)

	. = list("Basic" = /obj/item/robot_model/hivebot, "Engineering" = /obj/item/robot_model/hivebot/engineering)
	if(has_system(/decl/hive_system/sanitation))
		.["Janitor"] = /obj/item/robot_model/hivebot/janitor
	if(has_system(/decl/hive_system/defence))
		.["Security"] = /obj/item/robot_model/hivebot/security

// Returns one of our structures, or null if we haven't built any of that type.
/datum/hive/proc/get_structure(structure_type)
	RETURN_TYPE(/obj/machinery/hive)

	for_no_type_check(var/obj/machinery/hive/structure, structures)
		if(istype(structure, structure_type))
			return structure
	return null

// Returns the powernet that's keeping us running, or null if nothing's making any power. The mainframe's comes first, in case there are several.
/datum/hive/proc/get_powernet()
	RETURN_TYPE(/datum/powernet/hive)

	var/datum/component/hive_node/node = mainframe?.get_component(/datum/component/hive_node)
	if(node?.is_connected())
		return node.powernet
	for_no_type_check(var/obj/machinery/hive/structure, structures)
		if(structure.power_node?.supply > 0)
			return structure.power_node.powernet
	return null

// Returns a short description of what our structures are running from.
/datum/hive/proc/get_power_status()
	var/datum/powernet/hive/powernet = get_powernet()
	if(isnotnull(powernet))
		return "Using [get_kilowatt_text(powernet.load)] of [get_kilowatt_text(powernet.avail)]"
	for_no_type_check(var/obj/machinery/hive/structure, structures)
		if(structure.is_working())
			return "On Power Cells"
	return "No Power"

// Returns how many of a type of structure we have.
/datum/hive/proc/count_structures(structure_type)
	. = 0
	for_no_type_check(var/obj/machinery/hive/structure, structures)
		if(istype(structure, structure_type))
			.++

// Returns TRUE if we haven't reached the limit for a type of structure.
/datum/hive/proc/can_have_more(decl/hive_blueprint/blueprint)
	return count_structures(blueprint.structure_type) < blueprint.max_count

// Returns TRUE if we've recovered whatever we need to make a type of structure.
/datum/hive/proc/can_make_structure(decl/hive_blueprint/blueprint)
	return isnull(blueprint.required_system) || has_system(blueprint.required_system)

// Returns TRUE if the mainframe can reach something, which has to be on the same level unless our relay connects us to the one that it's on.
// Hivebots which have outlived their mainframe don't need one, so they're always in range.
/datum/hive/proc/is_in_range(atom/thing)
	if(isnull(mainframe))
		return TRUE
	var/turf/mainframe_turf = GET_TURF(mainframe)
	var/turf/place = GET_TURF(thing)
	if(isnull(mainframe_turf) || isnull(place))
		return FALSE
	if(mainframe_turf.z == place.z)
		return TRUE
	var/obj/machinery/hive/relay/relay = get_online_relay()
	return relay?.can_reach_level(place.z)

// Returns the closest hivebot that nobody's using, or null if there aren't any. Any with power come first, as one without can't move.
/datum/hive/proc/get_nearest_empty_hivebot(atom/location)
	RETURN_TYPE(/mob/living/silicon/robot/hivebot)

	var/nearest_distance = INFINITY
	var/turf/start = GET_TURF(location)
	for_no_type_check(var/mob/living/silicon/robot/hivebot/hivebot, hivebots)
		if(hivebot.stat == DEAD || !hivebot.is_empty_shell())
			continue
		var/turf/place = GET_TURF(hivebot)
		var/distance = get_dist(start, place)
		if(start?.z != place?.z) // Anything on our own level is closer.
			distance += world.maxx + world.maxy
		if(!hivebot.has_power)
			distance += (world.maxx + world.maxy) * 2
		if(distance < nearest_distance)
			nearest_distance = distance
			. = hivebot