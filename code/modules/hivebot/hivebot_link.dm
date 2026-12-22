/*
 * Hivebot Links
 *
 * Hivebots have one of these instead of a normal binary communication device, and it can be fitted to any other robot as well.
 * Whichever of the two a robot has decides whether it can use robot talk or a hive's trinary. That's all they change, so a robot with one of
 * these keeps its own laws and access, and a hivebot without one is still part of its hive.
 */
/obj/item/robot_part/component/binary_communication_device/hivebot
	name = "hivebot link"
	desc = "A binary communication device with something else growing through its circuits. It only ever talks to one hive."
	icon_state = "binary_link_hivebot"

	language_type = /decl/language/binary/trinary

	var/datum/hivebot_hive/hivebot_hive = null
	var/mob/living/silicon/robot/fitted_robot = null

/obj/item/robot_part/component/binary_communication_device/hivebot/New(loc, datum/hivebot_hive/new_hive)
	. = ..()
	set_hive(new_hive)

/obj/item/robot_part/component/binary_communication_device/hivebot/Destroy()
	fitted_robot = null
	set_hive(null)
	return ..()

/obj/item/robot_part/component/binary_communication_device/hivebot/proc/set_hive(datum/hivebot_hive/new_hive)
	hivebot_hive?.links.Remove(src)
	hivebot_hive = new_hive
	hivebot_hive?.links.Add(src)

/obj/item/robot_part/component/binary_communication_device/hivebot/on_fit(mob/living/silicon/robot/robby)
	. = ..()
	fitted_robot = robby
	if(isnull(hivebot_hive))
		set_hive(robby.get_hivebot_hive())
	if(isnull(hivebot_hive?.mainframe)) // Either there isn't anybody to talk to, or we're inside a new hivebot which hasn't joined its hive yet.
		return
	to_chat(robby, SPAN_ALIUM("A faint hum settles underneath your thoughts."))
	to_chat(robby, "<b>You're linked to a hive of hivebots.</b> You can talk to them with [LANGUAGE_PREFIX_KEY]t, but you can't use robot talk. Your laws are the same as before.")
	hivebot_hive.tell_player(SPAN_NOTICE("[robby] can now use the hive's channel."))
	log_game("[key_name(robby)] was linked to [hivebot_hive.mainframe]'s hive by a hivebot link.")

/obj/item/robot_part/component/binary_communication_device/hivebot/on_remove(mob/living/silicon/robot/robby)
	. = ..()
	fitted_robot = null
	if(GC_DESTROYED(robby) || isnull(hivebot_hive?.mainframe))
		return
	to_chat(robby, SPAN_ALIUM("The hum underneath your thoughts fades away."))
	hivebot_hive.tell_player(SPAN_WARNING("[robby] can't use the hive's channel any more."))

// Returns the hive that we can talk to, or null if there isn't one. Hivebots which have outlived their mainframe can still talk to each other.
/obj/item/robot_part/component/binary_communication_device/hivebot/proc/get_reachable_hive()
	RETURN_TYPE(/datum/hivebot_hive)

	if(isnull(hivebot_hive?.mainframe) && fitted_robot?.get_hivebot_hive() != hivebot_hive)
		return null
	return hivebot_hive

/mob/living/silicon/robot/get_trinary_hive()
	var/obj/item/robot_part/component/binary_communication_device/hivebot/link = get_binary_link()
	return istype(link) ? link.get_reachable_hive() : null

/mob/living/silicon/robot/hivebot/get_starting_part_type(component_name)
	if(component_name == ROBOT_SLOT_BINARY_LINK)
		return /obj/item/robot_part/component/binary_communication_device/hivebot
	return ..()

/*
 * The Hive
 */
/datum/hivebot_hive
	var/list/obj/item/robot_part/component/binary_communication_device/hivebot/links = list() // Every link of ours, whether it's inside of a robot or not.
	var/static/alist/link_cost = alist(
		/decl/material/steel = 5 MATERIAL_SHEETS, /decl/material/glass = 5 MATERIAL_SHEETS,
		/decl/material/gold = 2 MATERIAL_SHEETS, /decl/material/silver = 2 MATERIAL_SHEETS
	)

// Makes a link next to our mainframe. Returns the link, or null if we can't.
/datum/hivebot_hive/proc/make_link()
	RETURN_TYPE(/obj/item/robot_part/component/binary_communication_device/hivebot)

	if(isnull(mainframe) || !has_system(/decl/hivebot_system/neural_links) || !use_materials(link_cost))
		return null
	return dispense(/obj/item/robot_part/component/binary_communication_device/hivebot, src, mainframe)

// Makes the link inside of a hivebot that's joined us into one of ours.
/datum/hivebot_hive/proc/claim_link(mob/living/silicon/robot/hivebot/hivebot)
	var/datum/robot_component/component = hivebot.components[ROBOT_SLOT_BINARY_LINK]
	var/obj/item/robot_part/component/binary_communication_device/hivebot/link = component?.get_part()
	if(istype(link))
		link.set_hive(src)

// Called when we lose our mainframe, which only our own hivebots can still talk without.
/datum/hivebot_hive/proc/silence_links()
	for_no_type_check(var/obj/item/robot_part/component/binary_communication_device/hivebot/link, links)
		if(isnotnull(link.fitted_robot) && link.fitted_robot.get_hivebot_hive() != src)
			to_chat(link.fitted_robot, SPAN_DANGER("The hum underneath your thoughts stops all at once. The hive's mainframe is gone."))

/*
 * The Crew tab's part of the mainframe's window.
 */
/mob/living/silicon/hivebot_mainframe/proc/add_link_ui_data(alist/data)
	data["link_cost"] = get_cost_ui_data(hivebot_hive.link_cost)
	data["link_available"] = hivebot_hive.has_system(/decl/hivebot_system/neural_links) && hivebot_hive.has_materials(hivebot_hive.link_cost)