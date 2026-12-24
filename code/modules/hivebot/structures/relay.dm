/*
 * Hivebot Relay
 *
 * Joins the station's telecommunications network, so that the hive can speak on the common channel, and control hivebots wherever the
 * network reaches. It can also decrypt department channels, which the hive can hear for as long as this is working.
 */
#define DECRYPTION_TIME (5 MINUTES)

/decl/hivebot_blueprint/relay
	structure_type = /obj/machinery/hivebot/relay
	description = "Connects us to the station, so we can control hivebots there and speak on its common channel. It also decrypts other channels."

	kit_cost = alist(/decl/material/steel = 20 MATERIAL_SHEETS, /decl/material/glass = 10 MATERIAL_SHEETS, /decl/material/silver = 3 MATERIAL_SHEETS)
	required_system = /decl/hivebot_system/network_relay

/obj/machinery/hivebot/relay
	name = "hivebot relay"
	desc = "A tall antenna on top of some old radio equipment. It's listening to something."
	icon_state = "hivebot_relay"

	max_health = 75
	health = 75
	part_types = list(/obj/item/stock_part/scanning_module)

	var/obj/machinery/telecoms/relay/hivebot/network_relay = null
	var/is_online = FALSE
	var/was_powered = FALSE

	var/list/decrypted_channels = list() // The names of these, starting with the oldest.
	var/decrypting_channel = null
	var/decryption_progress = 0
	// The other channels are too well protected, so they have to come from a headset.
	var/static/list/weak_channels = list(
		CHANNEL_ENGINEERING, CHANNEL_MEDICAL, CHANNEL_MINING, CHANNEL_SCIENCE, CHANNEL_SERVICE, CHANNEL_SUPPLY
	)

/obj/machinery/hivebot/relay/Destroy()
	var/datum/hivebot_hive/old_hivebot_hive = hivebot_hive
	. = ..()
	QDEL_NULL(network_relay)
	old_hivebot_hive?.update_radios()

// A worse scanning module can't hold as many channels, so the newest ones are lost.
/obj/machinery/hivebot/relay/refresh_parts()
	. = ..()
	var/max_channels = get_max_channels()
	if(length(decrypted_channels) > max_channels)
		decrypted_channels.Cut(max_channels + 1)
		hivebot_hive?.update_radios()
	if(length(decrypted_channels) >= max_channels)
		stop_decrypting()

/obj/machinery/hivebot/relay/process()
	..()
	update_connection()
	if(was_powered && is_online && !power_node.has_power)
		warn_of_power_loss()
	was_powered = power_node.has_power
	if(!is_online || isnull(decrypting_channel))
		return
	decryption_progress += HIVEBOT_PROCESS_TIME
	if(decryption_progress >= DECRYPTION_TIME)
		decrypted_channels.Add(decrypting_channel)
		hivebot_hive?.tell_player(SPAN_NOTICE("Your [lowertext(get_label())] has decrypted the station's [lowertext(decrypting_channel)] channel."))
		stop_decrypting()
		hivebot_hive?.update_radios()

// Warns our mainframe that it's about to lose the station, unless another relay still has power.
/obj/machinery/hivebot/relay/proc/warn_of_power_loss()
	var/list/obj/machinery/hivebot/relay/relays = hivebot_hive.get_online_relays()
	for_no_type_check(var/obj/machinery/hivebot/relay/other, relays)
		// If it's lost power at the same time as us but hasn't noticed yet, it gives the warning instead.
		if(other != src && (other.power_node.has_power || other.was_powered))
			return
	if(length(relays) > 1)
		hivebot_hive.tell_player(SPAN_WARNING("Your relays are running from their power cells. You'll lose contact with the station when they're all empty!"))
	else
		hivebot_hive.tell_player(SPAN_WARNING("Your [lowertext(get_label())] is running from its power cell. You'll lose contact with the station when that's empty!"))

/obj/machinery/hivebot/relay/update_icon()
	icon_state = is_working() ? "hivebot_relay" : "hivebot_relay-off"

/obj/machinery/hivebot/relay/proc/get_max_channels()
	return get_part_rating(/obj/item/stock_part/scanning_module)

// Joins or leaves the station's network if we've started or stopped working.
/obj/machinery/hivebot/relay/proc/update_connection()
	var/should_be_online = isnotnull(hivebot_hive) && is_working()
	if(is_online == should_be_online)
		return
	is_online = should_be_online
	if(is_online)
		if(isnull(network_relay))
			network_relay = new /obj/machinery/telecoms/relay/hivebot(src)
		network_relay.link_to_hubs()
		hivebot_hive.tell_player(SPAN_NOTICE("Your [lowertext(get_label())] is online. You can control hivebots on the station, and speak on its common channel."))
		hivebot_hive.warn_ais_of_relay()
	else
		hivebot_hive?.tell_player(SPAN_WARNING("Your [lowertext(get_label())] is offline!"))
	network_relay?.process()
	hivebot_hive?.update_radios()

// Returns TRUE if the telecommunications network connects us to a level.
/obj/machinery/hivebot/relay/proc/can_reach_level(level)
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
/obj/machinery/hivebot/relay/proc/start_decrypting(channel_name)
	if(isnotnull(decrypting_channel) || !is_online || length(decrypted_channels) >= get_max_channels())
		return FALSE
	if(!(channel_name in weak_channels) || (channel_name in hivebot_hive.headset_channels) || isnotnull(hivebot_hive.get_relay_with_channel(channel_name)))
		return FALSE
	decrypting_channel = channel_name
	return TRUE

/obj/machinery/hivebot/relay/proc/stop_decrypting()
	decrypting_channel = null
	decryption_progress = 0

/obj/machinery/hivebot/relay/proc/drop_channel(channel_name)
	decrypted_channels.Remove(channel_name)
	if(decrypting_channel == channel_name)
		stop_decrypting()

/obj/machinery/hivebot/relay/get_part_effect(part_type, rating)
	return "Decrypts up to [rating] channel\s"

/obj/machinery/hivebot/relay/get_ui_data(mob/living/silicon/hivebot_mainframe/mainframe)
	. = ..()
	.["channel_count"] = "[length(decrypted_channels)] / [get_max_channels()]"
	.["channels"] = list()
	for(var/channel_name in weak_channels | hivebot_hive.headset_channels)
		.["channels"] += list(get_channel_ui_data(channel_name))

/obj/machinery/hivebot/relay/proc/get_channel_ui_data(channel_name)
	RETURN_TYPE(/alist)

	. = alist("name" = channel_name, "text" = null, "button" = "Drop", "available" = TRUE)
	if(channel_name in hivebot_hive.headset_channels)
		.["text"] = "From Headset"
	else if(channel_name == decrypting_channel)
		.["text"] = "[round(decryption_progress / (1 MINUTE), 0.1)] of [get_minutes_text(DECRYPTION_TIME / (1 MINUTE))]"
		.["button"] = "Stop"
	else if(!(channel_name in decrypted_channels))
		.["button"] = "Decrypt"
		var/obj/machinery/hivebot/relay/other_relay = hivebot_hive.get_relay_with_channel(channel_name)
		if(isnotnull(other_relay))
			.["text"] = "On [other_relay.get_label()]"
			.["available"] = FALSE
			return
		.["available"] = is_online && isnull(decrypting_channel) && length(decrypted_channels) < get_max_channels()

/*
 * The part of us which the station's telecommunications hub is linked to.
 */
/obj/machinery/telecoms/relay/hivebot
	name = "hivebot relay"
	id = "Unknown Relay"
	circuitboard = null
	power_state = USE_POWER_OFF
	autolinkers = list("m_relay") // The same as the one in the mining outpost.

// We only work while the hivebot relay that we're inside does, and the area's power and temperature don't matter.
/obj/machinery/telecoms/relay/hivebot/process()
	var/obj/machinery/hivebot/relay/relay = loc
	on = istype(relay) && relay.is_online && !(stat & EMPED)
	if(traffic > 0)
		traffic -= netspeed

/obj/machinery/telecoms/relay/hivebot/proc/link_to_hubs()
	for(var/obj/machinery/telecoms/hub/hub in GLOBL.telecoms_list)
		add_link(hub)
		hub.add_link(src)

#undef DECRYPTION_TIME