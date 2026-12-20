/*
 * Hive Radio
 *
 * Hives can always hear the station's common channel, as it isn't encrypted. They hear a department's channel once a hivebot has
 * overridden a headset which has it.
 * TODO: They can't speak on any of them until they have a hive relay.
 */
#define HEADSET_OVERRIDE_TIME (10 SECONDS)

/datum/hive
	var/list/heard_channels = list() // The names of the encrypted channels that we can hear, starting with the first that we found.
	// Every channel that we can get from a headset.
	var/static/list/department_channels = list(
		CHANNEL_COMMAND, CHANNEL_SECURITY, CHANNEL_ENGINEERING, CHANNEL_MEDICAL, CHANNEL_SCIENCE, CHANNEL_MINING, CHANNEL_SUPPLY,
		CHANNEL_SERVICE, CHANNEL_AI_PRIVATE
	)

// Returns the names of the channels on a headset that we can't hear yet.
/datum/hive/proc/get_new_channels(obj/item/radio/headset/headset)
	RETURN_TYPE(/list)

	return (department_channels & headset.channels) - heard_channels

/datum/hive/proc/hear_channels(list/new_channels)
	heard_channels |= new_channels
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
		to_chat(src, SPAN_WARNING("\The [headset] doesn't have any channels that you can't already hear."))
		return
	if(!run_override(headset, HEADSET_OVERRIDE_TIME))
		return

	var/list/new_channels = hive?.get_new_channels(headset) // Somebody might have taken its keys out.
	if(!length(new_channels))
		to_chat(src, SPAN_WARNING("The override has failed."))
		return
	hive.hear_channels(new_channels)
	hive.tell_player(SPAN_NOTICE("Your hive can now hear the station's [lowertext(english_list(new_channels))] channel\s."))

/*
 * The radio inside of mainframes and hivebots.
 */
/obj/item/radio/borg/hive
	name = "hive radio"
	canhear_range = 0 // Nobody else can hear what we're listening to.

/obj/item/radio/borg/hive/recalculateChannels()
	for(var/channel_name in channels)
		unregister_radio(src, GLOBL.radio_channels[channel_name])
		secure_radio_connections[channel_name] = null
	channels = list()

	var/mob/living/body = loc
	var/datum/hive/hive = istype(body) ? body.get_hive() : null
	if(isnotnull(hive))
		channels |= hive.heard_channels
	if(isnotnull(keyslot)) // Anybody can put one of these in a hivebot while its panel's open.
		channels |= keyslot.channels
	syndie = !!keyslot?.syndie
	for(var/channel_name in channels)
		channels[channel_name] = FREQ_LISTENING
		secure_radio_connections[channel_name] = register_radio(src, null, GLOBL.radio_channels[channel_name], RADIO_CHAT)

/obj/item/radio/borg/hive/talk_into(mob/living/M, message, channel, verbage = "says", decl/language/speaking = null)
	if(M == loc)
		to_chat(M, SPAN_WARNING("You can hear the radio, but you don't have any way to speak on it."))

// These would stay switched off afterwards, and mainframes don't have any way to switch theirs back on.
/obj/item/radio/borg/hive/emp_act(severity)
	return

#undef HEADSET_OVERRIDE_TIME