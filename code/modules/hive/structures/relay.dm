/*
 * Hive Relay
 *
 * Joins the station's telecommunications network, so that the hive can speak on the common channel, and control hivebots wherever the
 * network reaches. It can also decrypt department channels, which the hive can hear for as long as this is working.
 */
#define DECRYPTION_TIME (5 MINUTES)

/decl/hive_blueprint/relay
	structure_type = /obj/machinery/hive/relay
	description = "Connects us to the station, so we can control hivebots there and speak on its common channel. It also decrypts other channels."

	kit_cost = alist(/decl/material/steel = 20 MATERIAL_SHEETS, /decl/material/glass = 10 MATERIAL_SHEETS, /decl/material/silver = 3 MATERIAL_SHEETS)
	required_system = /decl/hive_system/network_relay

/obj/machinery/hive/relay
	name = "hive relay"
	desc = "A tall antenna on top of some old radio equipment. It's listening to something."
	icon_state = "hive_relay"

	max_health = 75
	health = 75
	part_types = list(/obj/item/stock_part/scanning_module)

	var/obj/machinery/telecoms/relay/hive/network_relay = null
	var/is_online = FALSE
	var/was_powered = FALSE

	var/list/decrypted_channels = list() // The names of these, starting with the oldest.
	var/decrypting_channel = null
	var/decryption_progress = 0
	// The other channels are too well protected, so they have to come from a headset.
	var/static/list/weak_channels = list(
		CHANNEL_ENGINEERING, CHANNEL_MEDICAL, CHANNEL_MINING, CHANNEL_SCIENCE, CHANNEL_SERVICE, CHANNEL_SUPPLY
	)

/obj/machinery/hive/relay/Destroy()
	var/datum/hive/old_hive = hive
	. = ..()
	QDEL_NULL(network_relay)
	old_hive?.update_radios()

// A worse scanning module can't hold as many channels, so the newest ones are lost.
/obj/machinery/hive/relay/refresh_parts()
	. = ..()
	var/max_channels = get_max_channels()
	if(length(decrypted_channels) > max_channels)
		decrypted_channels.Cut(max_channels + 1)
		hive?.update_radios()
	if(length(decrypted_channels) >= max_channels)
		stop_decrypting()

/obj/machinery/hive/relay/process()
	..()
	update_connection()
	if(was_powered && is_online && !power_node.has_power)
		hive.tell_player(SPAN_WARNING("Your [name] is running from its power cell. You'll lose contact with the station when that's empty!"))
	was_powered = power_node.has_power
	if(!is_online || isnull(decrypting_channel))
		return
	decryption_progress += HIVE_PROCESS_TIME
	if(decryption_progress >= DECRYPTION_TIME)
		decrypted_channels.Add(decrypting_channel)
		hive?.tell_player(SPAN_NOTICE("Your [name] has decrypted the station's [lowertext(decrypting_channel)] channel."))
		stop_decrypting()
		hive?.update_radios()

/obj/machinery/hive/relay/update_icon()
	icon_state = is_working() ? "hive_relay" : "hive_relay-off"

/obj/machinery/hive/relay/proc/get_max_channels()
	return get_part_rating(/obj/item/stock_part/scanning_module)

// Joins or leaves the station's network if we've started or stopped working.
/obj/machinery/hive/relay/proc/update_connection()
	var/should_be_online = isnotnull(hive) && is_working()
	if(is_online == should_be_online)
		return
	is_online = should_be_online
	if(is_online)
		if(isnull(network_relay))
			network_relay = new /obj/machinery/telecoms/relay/hive(src)
		network_relay.link_to_hubs()
		hive.tell_player(SPAN_NOTICE("Your [name] is online. You can control hivebots on the station, and speak on its common channel."))
		hive.warn_ais_of_relay()
	else
		hive?.tell_player(SPAN_WARNING("Your [name] is offline!"))
	network_relay?.process()
	hive?.update_radios()

// Returns TRUE if the telecommunications network connects us to a level.
/obj/machinery/hive/relay/proc/can_reach_level(level)
	if(!network_relay?.on)
		return FALSE
	for(var/obj/machinery/telecoms/hub/hub in network_relay.links)
		if(!hub.on)
			continue
		for(var/obj/machinery/telecoms/relay/relay in hub.links)
			if(relay.on && relay.broadcasting && relay.receiving && relay.listening_level == level)
				return TRUE
	return FALSE

// Starts decrypting a channel, which takes a few minutes. Returns TRUE if successful.
/obj/machinery/hive/relay/proc/start_decrypting(channel_name)
	if(isnotnull(decrypting_channel) || !is_online || length(decrypted_channels) >= get_max_channels())
		return FALSE
	if(!(channel_name in weak_channels) || (channel_name in hive.get_heard_channels()))
		return FALSE
	decrypting_channel = channel_name
	return TRUE

/obj/machinery/hive/relay/proc/stop_decrypting()
	decrypting_channel = null
	decryption_progress = 0

/obj/machinery/hive/relay/proc/drop_channel(channel_name)
	decrypted_channels.Remove(channel_name)
	if(decrypting_channel == channel_name)
		stop_decrypting()

/obj/machinery/hive/relay/get_part_effect(part_type, rating)
	return "Decrypts up to [rating] channel\s"

/obj/machinery/hive/relay/get_ui_data(mob/living/silicon/hive_mainframe/mainframe)
	. = ..()
	.["channel_count"] = "[length(decrypted_channels)] / [get_max_channels()]"
	.["channels"] = list()
	for(var/channel_name in weak_channels | hive.headset_channels)
		.["channels"] += list(get_channel_ui_data(channel_name))

/obj/machinery/hive/relay/proc/get_channel_ui_data(channel_name)
	RETURN_TYPE(/alist)

	. = alist("name" = channel_name, "status" = null, "button" = "Drop", "available" = TRUE)
	if(channel_name in hive.headset_channels)
		.["status"] = "From Headset"
	else if(channel_name in decrypted_channels)
		.["status"] = is_online ? "Listening" : "No Power"
	else if(channel_name == decrypting_channel)
		.["status"] = is_online ? "[round(decryption_progress / (1 MINUTE), 0.1)] of [get_minutes_text(DECRYPTION_TIME / (1 MINUTE))]" : "Paused"
		.["button"] = "Stop"
	else
		.["button"] = "Decrypt"
		.["available"] = is_online && isnull(decrypting_channel) && length(decrypted_channels) < get_max_channels()

/*
 * The part of us which the station's telecommunications hub is linked to.
 */
/obj/machinery/telecoms/relay/hive
	name = "hive relay"
	id = "Unknown Relay"
	circuitboard = null
	power_state = USE_POWER_OFF
	autolinkers = list("m_relay") // The same as the one in the mining outpost.

// We only work while the hive relay that we're inside does, and the area's power and temperature don't matter.
/obj/machinery/telecoms/relay/hive/process()
	var/obj/machinery/hive/relay/relay = loc
	on = istype(relay) && relay.is_online && !(stat & EMPED)
	if(traffic > 0)
		traffic -= netspeed

/obj/machinery/telecoms/relay/hive/proc/link_to_hubs()
	for(var/obj/machinery/telecoms/hub/hub in GLOBL.telecoms_list)
		add_link(hub)
		hub.add_link(src)

#undef DECRYPTION_TIME