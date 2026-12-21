/*
 * Hivebot AI Links
 *
 * Somebody can fit a remote shell interface to an empty hivebot, which lets a station AI control it as well as the mainframe. Only one of
 * them can be inside it at a time. The first AI to use it owns the link until it dies, or somebody cuts the hivebot's AI control wire.
 * The AI keeps its own laws and access, but it's otherwise part of the hive while it's inside.
 * The hive can have one more hivebot while it has a working interface, and a linked AI's network reaches the station without a relay.
 * The mainframe can cut the link whenever it likes, and the AI is sent back to its core if the hive goes dormant.
 */
/mob/living/silicon/robot/hivebot
	var/obj/item/shell_interface/shell_interface = null
	var/mob/living/silicon/ai/linked_ai = null
	var/is_link_cut = FALSE // Whether our mainframe has cut the link.

/datum/hivebot_hive
	var/list/linked_ai_names = list() // Every AI that's used one of our hivebots.

/*
 * The Interface
 */
/mob/living/silicon/robot/hivebot/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/shell_interface))
		fit_interface(I, user)
		return TRUE
	return ..()

// Returns why a remote shell interface can't be fitted to us, or null if it can.
/mob/living/silicon/robot/hivebot/proc/get_interface_problem()
	if(!CONFIG_GET(/decl/configuration_entry/allow_ai_shells))
		return "It can't find a network to connect to."
	if(!opened)
		return "[src]'s cover has to be open first."
	if(stat == DEAD)
		return "[src] is too badly damaged."
	if(isnotnull(shell_interface))
		return "[src] already has one."
	if(on_offer || !is_empty_shell())
		return "[src] is in use."
	return null

/mob/living/silicon/robot/hivebot/proc/fit_interface(obj/item/shell_interface/new_interface, mob/user)
	var/problem = get_interface_problem()
	if(isnotnull(problem))
		to_chat(user, SPAN_WARNING(problem))
		return
	user.drop_item()
	new_interface.forceMove(src)
	shell_interface = new_interface
	is_link_cut = FALSE
	to_chat(user, SPAN_NOTICE("You fit \the [new_interface] to [src]."))
	log_game("[key_name(user)] fitted a remote shell interface to [src].")
	hivebot_hive?.tell_player(SPAN_WARNING("Somebody has fitted a remote shell interface to [src]. A station AI can control it too, unless you cut the link."))
	alert_ais(SPAN_NOTICE("NOTICE - New shell detected: [name]."))

/mob/living/silicon/robot/hivebot/get_removable_components()
	. = ..()
	if(isnotnull(shell_interface))
		. += shell_interface.name

/mob/living/silicon/robot/hivebot/pry_out_component(component_name, mob/user)
	if(component_name in components)
		return ..()
	if(isnull(shell_interface)) // Somebody else might have got here first.
		return
	to_chat(user, SPAN_NOTICE("You remove \the [shell_interface]."))
	hivebot_hive?.tell_player(SPAN_WARNING("Somebody has removed the remote shell interface from [src]."))
	drop_interface()

// Drops our interface next to us, which unlinks any AI.
/mob/living/silicon/robot/hivebot/proc/drop_interface()
	unlink_ai()
	var/turf/location = GET_TURF(src)
	if(isnotnull(location))
		shell_interface?.forceMove(location)
	shell_interface = null

/mob/living/silicon/robot/hivebot/dust()
	QDEL_NULL(shell_interface)
	..()

/mob/living/silicon/robot/hivebot/get_shell_examine_text()
	. = ..()
	if(isnotnull(shell_interface))
		. += SPAN_INFO("It has been fitted with a remote shell interface.")

/*
 * The Link
 */
/mob/living/silicon/robot/hivebot/proc/has_ai_inside()
	return isAI(shell_controller)

/mob/living/silicon/robot/hivebot/proc/has_working_interface()
	return isnotnull(shell_interface) && !is_link_cut && has_power && stat != DEAD

// Returns the AI that owns our link, or null if there isn't one or it's been destroyed.
/mob/living/silicon/robot/hivebot/get_linked_ai()
	if(isnotnull(linked_ai) && (GC_DESTROYED(linked_ai) || linked_ai.stat == DEAD))
		linked_ai = null
	return linked_ai

/mob/living/silicon/robot/hivebot/proc/link_to_ai(mob/living/silicon/ai/ai)
	if(linked_ai == ai)
		return
	linked_ai = ai
	hivebot_hive.linked_ai_names |= ai.real_name
	log_game("[key_name(ai)] linked to [src].")
	hivebot_hive.tell_player(SPAN_NOTICE("[ai.real_name] has linked to [src]."))

/mob/living/silicon/robot/hivebot/proc/unlink_ai()
	if(has_ai_inside())
		shell_controller.return_from_shell("The connection to your [shell_noun] has been severed!")
	linked_ai = null

// Cutting our AI control wire frees us for another AI.
/mob/living/silicon/robot/hivebot/reset_shell_owner()
	. = ..()
	linked_ai = null

// Returns a description of our link for our mainframe.
/mob/living/silicon/robot/hivebot/proc/get_link_text()
	var/mob/living/silicon/ai/ai = get_linked_ai()
	if(isnull(ai))
		return is_link_cut ? "No AI can link to it." : "Any station AI can link to it."
	return is_link_cut ? "[ai.real_name] can't control it." : "[ai.real_name] can control it too."

// Cuts our link, or restores it.
/mob/living/silicon/robot/hivebot/proc/toggle_link()
	if(isnull(shell_interface))
		return
	is_link_cut = !is_link_cut
	if(has_ai_inside())
		shell_controller.return_from_shell("The hive has cut your link to [src]!")
		return
	var/mob/living/silicon/ai/ai = get_linked_ai()
	if(isnotnull(ai))
		to_chat(ai.get_active_body(), is_link_cut ? SPAN_WARNING("The hive has cut your link to [src].") : SPAN_NOTICE("The hive has restored your link to [src]."))

/*
 * AI Control
 */
// Returns why no AI can reach us, or null if one can.
/mob/living/silicon/robot/hivebot/proc/get_link_problem()
	if(isnull(shell_interface))
		return "It doesn't have a remote shell interface."
	if(!hivebot_hive?.mainframe?.is_awake())
		return "Its hive is dormant."
	if(is_link_cut)
		return "The hive has cut its link."
	if(!hivebot_hive.is_on_station(src) && !hivebot_hive.is_in_range(src))
		return "It's out of range."
	return null

/mob/living/silicon/robot/hivebot/attack_ai(mob/user)
	if(isnotnull(shell_interface)) // Otherwise there's nothing for an AI to connect to.
		..()

/*
 * The Hive
 */
// Returns how many hivebots we can have, including any that are being built.
/datum/hivebot_hive/proc/get_max_hivebots()
	. = HIVEBOT_MAX_HIVEBOTS
	if(has_system(/decl/hivebot_system/wider_control))
		.++
	for_no_type_check(var/mob/living/silicon/robot/hivebot/hivebot, hivebots)
		if(hivebot.has_working_interface())
			.++
			break // Only the first one counts.

// Returns TRUE if a linked AI's network is working, which reaches the whole station.
/datum/hivebot_hive/proc/has_ai_network()
	for_no_type_check(var/mob/living/silicon/robot/hivebot/hivebot, hivebots)
		if(!hivebot.has_working_interface())
			continue
		var/mob/living/silicon/ai/ai = hivebot.get_linked_ai()
		if(isnotnull(ai) && isnull(ai.get_shell_problem()))
			return TRUE
	return FALSE

// Sends every AI that's inside one of our hivebots back to its core.
/datum/hivebot_hive/proc/send_ais_back()
	for_no_type_check(var/mob/living/silicon/robot/hivebot/hivebot, hivebots)
		if(hivebot.has_ai_inside())
			hivebot.shell_controller.return_from_shell("Your hivebot has stopped responding, as its mainframe has been destroyed!")