/*
 * Hive Radio
 *
 * Hives can always hear the station's common channel, as it isn't encrypted. They hear a department's channel once a hivebot has
 * overridden a headset which has it, or their hive relay has decrypted it. They need a working relay to speak on the common channel.
 */
#define HEADSET_OVERRIDE_TIME (10 SECONDS)

/datum/hive
	var/list/headset_channels = list() // The names of the channels that we've got from headsets.
	var/have_warned_ais = FALSE // Whether station AIs know about our relay.
	// Every channel that we can get from a headset.
	var/static/list/department_channels = list(
		CHANNEL_COMMAND, CHANNEL_SECURITY, CHANNEL_ENGINEERING, CHANNEL_MEDICAL, CHANNEL_SCIENCE, CHANNEL_MINING, CHANNEL_SUPPLY,
		CHANNEL_SERVICE, CHANNEL_AI_PRIVATE
	)

// Returns our relay, or null if it isn't working.
/datum/hive/proc/get_online_relay()
	RETURN_TYPE(/obj/machinery/hive/relay)

	var/obj/machinery/hive/relay/relay = get_structure(/obj/machinery/hive/relay)
	return relay?.is_online ? relay : null

// Returns the names of every encrypted channel that we can hear.
/datum/hive/proc/get_heard_channels()
	RETURN_TYPE(/list)

	var/obj/machinery/hive/relay/relay = get_online_relay()
	return department_channels & (headset_channels | relay?.decrypted_channels)

// Returns the names of the channels on a headset that we haven't already got from one.
/datum/hive/proc/get_new_channels(obj/item/radio/headset/headset)
	RETURN_TYPE(/list)

	return (department_channels & headset.channels) - headset_channels

// Stops us from hearing a channel, however we got it.
/datum/hive/proc/drop_channel(channel_name)
	headset_channels.Remove(channel_name)
	var/obj/machinery/hive/relay/relay = get_structure(/obj/machinery/hive/relay)
	if(isnotnull(relay))
		relay.decrypted_channels.Remove(channel_name)
		if(relay.decrypting_channel == channel_name)
			relay.stop_decrypting()
	update_radios()

// Tells station AIs about our relay the first time that it joins their network, but not where it is.
/datum/hive/proc/warn_ais_of_relay()
	if(have_warned_ais)
		return
	have_warned_ais = TRUE
	for_no_type_check(var/mob/living/silicon/ai/ai, GLOBL.ai_list)
		to_chat(ai.get_active_body(), SPAN_WARNING("Network Alert: An unknown relay has joined the telecommunications network."))

/datum/hive/proc/update_radios()
	update_radio(mainframe)
	for_no_type_check(var/mob/living/silicon/robot/hivebot/hivebot, hivebots)
		update_radio(hivebot)

// Updates which channels one of our bodies can hear.
/datum/hive/proc/update_radio(mob/living/silicon/body)
	var/obj/item/radio/borg/hive/radio = body?.radio
	radio?.recalculateChannels()

/*
 * Overriding Headsets
 */
// Overrides a headset that's been left lying around, so that the hive can hear its channels.
/mob/living/silicon/robot/hivebot/proc/override_headset(obj/item/radio/headset/headset)
	if(isnull(hive) || !isturf(headset.loc))
		return
	if(!headset.Adjacent(src))
		to_chat(src, SPAN_WARNING("You need to be next to \the [headset] to override it."))
		return
	if(!length(hive.get_new_channels(headset)))
		to_chat(src, SPAN_WARNING("\The [headset] doesn't have any channels that you haven't already taken."))
		return
	if(!run_override(headset, HEADSET_OVERRIDE_TIME))
		return

	var/list/new_channels = hive?.get_new_channels(headset) // Somebody might have taken its keys out.
	if(!length(new_channels))
		to_chat(src, SPAN_WARNING("The override has failed."))
		return
	hive.headset_channels |= new_channels
	hive.update_radios()
	hive.tell_player(SPAN_NOTICE("Your hive can now hear the station's [lowertext(english_list(new_channels))] channel\s."))

/*
 * The radio inside of mainframes and hivebots.
 */
/obj/item/radio/borg/hive
	name = "hive radio"
	canhear_range = 0 // Nobody else can hear what we're listening to.
	subspace_transmission = TRUE // We only speak through the telecommunications network.

/obj/item/radio/borg/hive/recalculateChannels()
	for(var/channel_name in channels)
		unregister_radio(src, GLOBL.radio_channels[channel_name])
		secure_radio_connections[channel_name] = null
	channels = list()

	var/mob/living/body = loc
	var/datum/hive/hive = istype(body) ? body.get_hive() : null
	if(isnotnull(hive))
		channels |= hive.get_heard_channels()
	if(isnotnull(keyslot)) // Anybody can put one of these in a hivebot while its panel's open.
		channels |= keyslot.channels
	syndie = !!keyslot?.syndie
	for(var/channel_name in channels)
		channels[channel_name] = FREQ_LISTENING
		secure_radio_connections[channel_name] = register_radio(src, null, GLOBL.radio_channels[channel_name], RADIO_CHAT)

/obj/item/radio/borg/hive/talk_into(mob/living/M, message, channel, verbage = "says", decl/language/speaking = null)
	if(M != loc)
		return
	var/datum/hive/hive = M.get_hive()
	if(isnull(hive?.get_online_relay()))
		to_chat(M, SPAN_WARNING("You need a working hive relay to speak on the radio."))
	else if(isnotnull(channel))
		to_chat(M, SPAN_WARNING("You can only speak on the common channel."))
	else
		..()

// These would stay switched off afterwards, and mainframes don't have any way to switch theirs back on.
/obj/item/radio/borg/hive/emp_act(severity)
	return

#undef HEADSET_OVERRIDE_TIME