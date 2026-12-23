/*
 * Hivebot Hive
 *
 * Everything that a mainframe shares with its hivebots. This outlives the mainframe, as its hivebots can too.
 */
/datum/hivebot_hive
	var/mob/living/silicon/hivebot_mainframe/mainframe = null
	var/list/mob/living/silicon/robot/hivebot/hivebots = list()
	var/list/obj/machinery/hivebot/structures = list()

/datum/hivebot_hive/New(mob/living/silicon/hivebot_mainframe/new_mainframe)
	. = ..()
	mainframe = new_mainframe
	last_systems_update = world.time

/datum/hivebot_hive/Destroy()
	GLOBL.awakened_hivebot_hives.Remove(src)
	last_body = null
	for_no_type_check(var/mob/living/silicon/robot/hivebot/hivebot, hivebots)
		hivebot.hivebot_hive = null
	hivebots.Cut()
	for_no_type_check(var/obj/machinery/hivebot/structure, structures)
		structure.hivebot_hive = null
	structures.Cut()
	for_no_type_check(var/mob/living/simple/hostile/hivebot/summoned/hivebot, summoned)
		hivebot.hivebot_hive = null
	summoned.Cut()
	for_no_type_check(var/obj/item/robot_part/component/binary_communication_device/hivebot/link, links.Copy())
		link.set_hive(null)
	mainframe = null
	return ..()

// Tells our player something, wherever they are.
/datum/hivebot_hive/proc/tell_player(message)
	if(isnotnull(mainframe))
		to_chat(mainframe.get_active_body(), message)

// Tells our player, all of our autonomous hivebots and any AI that's joined us something.
/datum/hivebot_hive/proc/tell_members(message)
	tell_player(message)
	for_no_type_check(var/mob/living/silicon/robot/hivebot/hivebot, hivebots)
		if(hivebot.autonomous)
			to_chat(hivebot, message)
	for_no_type_check(var/mob/living/silicon/ai/ai, GLOBL.ai_list)
		if(ai.joined_hive == src && ai.stat != DEAD)
			to_chat(ai.get_active_body(), message)

// Tells our player that something of ours is being damaged.
/datum/hivebot_hive/proc/warn_of_damage(atom/thing, health, max_health)
	tell_player(SPAN_DANGER("Your [thing.name] is being damaged! Its integrity is at [round(health / max_health * 100)]%."))

/datum/hivebot_hive/proc/is_outsider(mob/living/user)
	return !istype(user) || user.get_hivebot_hive() != src

// Tells our player about something that somebody's done, unless they're part of the hive.
/datum/hivebot_hive/proc/report_outsider(mob/living/user, message)
	if(is_outsider(user))
		tell_player(message)

// Adds a hivebot to this hive, and removes it from any other.
/datum/hivebot_hive/proc/add_hivebot(mob/living/silicon/robot/hivebot/hivebot)
	if(hivebot.hivebot_hive == src)
		return
	hivebot.hivebot_hive?.remove_hivebot(hivebot)
	hivebot.hivebot_hive = src
	hivebots.Add(hivebot)
	claim_link(hivebot)
	update_radio(hivebot)

/datum/hivebot_hive/proc/remove_hivebot(mob/living/silicon/robot/hivebot/hivebot)
	hivebots.Remove(hivebot)
	hivebot.hivebot_hive = null
	update_radio(hivebot)
	if(mainframe?.picked_thing == hivebot)
		mainframe.picked_thing = null

// Adds a structure next to the others of its kind, with the lowest number that none of them are using.
/datum/hivebot_hive/proc/add_structure(obj/machinery/hivebot/structure)
	structure.hivebot_hive = src
	structure.number = 1
	var/position = length(structures) + 1
	for(var/i in 1 to length(structures))
		var/obj/machinery/hivebot/other = structures[i]
		if(other.type != structure.type)
			continue
		if(other.number != structure.number) // One of them has been taken down since.
			position = i
			break
		structure.number++
		position = i + 1
	structures.Insert(position, structure)

/datum/hivebot_hive/proc/remove_structure(obj/machinery/hivebot/structure)
	structures.Remove(structure)
	structure.hivebot_hive = null
	if(mainframe?.picked_thing == structure)
		mainframe.picked_thing = null

// Returns every structure of a type that's working and in range.
/datum/hivebot_hive/proc/get_online_structures(structure_type)
	RETURN_TYPE(/list/obj/machinery/hivebot)

	. = list()
	for_no_type_check(var/obj/machinery/hivebot/structure, structures)
		if(istype(structure, structure_type) && structure.is_working() && is_in_range(structure))
			. += structure

// Asks one of our players to pick from some of our structures, unless there's only one.
/datum/hivebot_hive/proc/ask_for_structure(mob/user, list/obj/machinery/hivebot/choices, question)
	RETURN_TYPE(/obj/machinery/hivebot)

	if(length(choices) <= 1)
		return length(choices) ? choices[1] : null
	var/list/named_choices = list()
	for_no_type_check(var/obj/machinery/hivebot/structure, choices)
		var/area/place = GET_AREA(structure)
		named_choices["[structure.get_label()] ([place?.name])"] = structure
	var/choice = input(user, question, "Hive") as null | anything in named_choices
	var/obj/machinery/hivebot/picked = isnull(choice) ? null : named_choices[choice]
	return (picked in structures) ? picked : null

// Returns how many hivebots we have, including any that are being built.
/datum/hivebot_hive/proc/count_hivebots()
	. = length(hivebots)
	for(var/obj/machinery/hivebot/fabricator/fabricator in structures)
		if(fabricator.is_building())
			.++

// Returns the models that our hivebots can use, with their names as the keys.
/datum/hivebot_hive/proc/get_hivebot_models()
	RETURN_TYPE(/list)

	. = list("Basic" = /obj/item/robot_model/hivebot, "Engineering" = /obj/item/robot_model/hivebot/engineering)
	if(has_system(/decl/hivebot_system/self_maintenance))
		.["Janitor"] = /obj/item/robot_model/hivebot/janitor
	if(has_system(/decl/hivebot_system/site_security))
		.["Security"] = /obj/item/robot_model/hivebot/security
		.["Strong"] = /obj/item/robot_model/hivebot/strong
	if(has_system(/decl/hivebot_system/integration))
		.["Coordinator"] = /obj/item/robot_model/hivebot/coordinator

// Returns one of our structures, or null if we haven't built any of that type.
/datum/hivebot_hive/proc/get_structure(structure_type, only_working = FALSE)
	RETURN_TYPE(/obj/machinery/hivebot)

	for_no_type_check(var/obj/machinery/hivebot/structure, structures)
		if(istype(structure, structure_type) && (!only_working || structure.is_working()))
			return structure
	return null

// Returns the powernet that's keeping us running, or null if nothing's making any power. The mainframe's comes first, in case there are several.
/datum/hivebot_hive/proc/get_powernet()
	RETURN_TYPE(/datum/powernet/hivebot)

	var/datum/component/hivebot_node/node = mainframe?.get_component(/datum/component/hivebot_node)
	if(node?.is_connected())
		return node.powernet
	for_no_type_check(var/obj/machinery/hivebot/structure, structures)
		if(structure.power_node?.supply > 0)
			return structure.power_node.powernet
	return null

// Returns a short description of what our structures are running from.
/datum/hivebot_hive/proc/get_power_status()
	var/datum/powernet/hivebot/powernet = get_powernet()
	if(isnotnull(powernet))
		return "Using [get_kilowatt_text(powernet.load)] of [get_kilowatt_text(powernet.avail)]"
	for_no_type_check(var/obj/machinery/hivebot/structure, structures)
		if(structure.is_working())
			return "On Power Cells"
	return "No Power"

// Returns how many of a type of structure we have.
/datum/hivebot_hive/proc/count_structures(structure_type, only_working = FALSE)
	. = 0
	for_no_type_check(var/obj/machinery/hivebot/structure, structures)
		if(istype(structure, structure_type) && (!only_working || structure.is_working()))
			.++

// Returns TRUE if we've recovered whatever we need to make a type of structure.
/datum/hivebot_hive/proc/can_make_structure(decl/hivebot_blueprint/blueprint)
	return isnull(blueprint.required_system) || has_system(blueprint.required_system)

// Returns TRUE if the mainframe can reach something, which has to be on the same level unless our relay or a linked AI connects us to the one that it's on.
// Hivebots which have outlived their mainframe don't need one, so they're always in range.
/datum/hivebot_hive/proc/is_in_range(atom/thing)
	if(isnull(mainframe))
		return TRUE
	var/turf/mainframe_turf = GET_TURF(mainframe)
	var/turf/place = GET_TURF(thing)
	if(isnull(mainframe_turf) || isnull(place))
		return FALSE
	if(mainframe_turf.z == place.z)
		return TRUE
	for_no_type_check(var/obj/machinery/hivebot/relay/relay, get_online_relays())
		if(relay.can_reach_level(place.z))
			return TRUE
	return isstationlevel(place.z) && has_ai_network()

// Returns the closest hivebot that nobody's using, or null if there aren't any. Any with power come first, as one without can't move.
/datum/hivebot_hive/proc/get_nearest_empty_hivebot(atom/location)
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