/*
 * Uplink Sources
 *
 * Somewhere that an uplink can be hidden when it's given to someone.
 */
/decl/uplink_source
	var/name				// The name of this in the player's preferences.
	var/obj/item/host_type	// The typepath of the item to hide the uplink in.
	var/host_name			// What to call that item in messages.
	var/fallback_type		// The typepath of the source to use instead if the user doesn't have that item.

/*
 * install()
 *
 * Hides an uplink in one of the user's items and tells them how to unlock it.
 * Returns TRUE if one was installed, FALSE if not.
 */
/decl/uplink_source/proc/install(mob/living/carbon/human/user)
	if(install_in_host(user))
		return TRUE

	var/decl/uplink_source/fallback = GET_DECL_INSTANCE(fallback_type)
	to_chat(user, "Could not locate a [host_name], installing into a [fallback.host_name] instead!")
	if(fallback.install_in_host(user))
		return TRUE

	to_chat(user, "Unfortunately, neither a [host_name] or a [fallback.host_name] relay could be installed.")
	return FALSE

/decl/uplink_source/proc/install_in_host(mob/living/carbon/human/user)
	SHOULD_NOT_OVERRIDE(TRUE)

	var/obj/item/host = locate(host_type) in user.contents
	if(isnull(host))
		return FALSE
	host.hidden_uplink = new /obj/item/uplink(host)
	set_trigger(user, host)
	return TRUE

// Sets how the uplink is unlocked, then tells the user and adds it to their memory.
/decl/uplink_source/proc/set_trigger(mob/living/carbon/human/user, obj/item/host)
	return

// Keeps a copy of what the user remembers, so they can forget it if the uplink is taken away.
/decl/uplink_source/proc/remember_trigger(mob/living/carbon/human/user, obj/item/host, text)
	user.mind.store_memory(text)
	host.hidden_uplink.memory_text = text

// PDA, unlocked by entering a code as the ringtone.
/decl/uplink_source/pda
	name = "PDA"
	host_type = /obj/item/pda
	host_name = "PDA"
	fallback_type = /decl/uplink_source/radio

/decl/uplink_source/pda/set_trigger(mob/living/carbon/human/user, obj/item/pda/host)
	host.lock_code = "[rand(100, 999)] [pick("Alpha", "Bravo", "Delta", "Omega")]"
	to_chat(user, "A portable object teleportation relay has been installed in your [host.name]. Simply enter the code \"[host.lock_code]\" into the ringtone select to unlock its hidden features.")
	remember_trigger(user, host, "<B>Uplink Passcode:</B> [host.lock_code] ([host.name]).")

// Radio, unlocked by tuning it to a frequency. This is usually a headset.
/decl/uplink_source/radio
	name = "Headset"
	host_type = /obj/item/radio
	host_name = "Radio"
	fallback_type = /decl/uplink_source/pda

/decl/uplink_source/radio/set_trigger(mob/living/carbon/human/user, obj/item/radio/host)
	var/list/frequencies = list()
	for(var/frequency in 1441 to 1489 step 2)
		if(frequency < 1451 || frequency > FREQUENCY_COMMON)
			frequencies.Add(frequency)
	host.traitor_frequency = pick(frequencies)
	to_chat(user, "A portable object teleportation relay has been installed in your [host.name]. Simply dial the frequency [format_frequency(host.traitor_frequency)] to unlock its hidden features.")
	remember_trigger(user, host, "<B>Radio Freq:</B> [format_frequency(host.traitor_frequency)] ([host.name]).")

// None, for players who don't want an uplink.
/decl/uplink_source/none
	name = "None"

/decl/uplink_source/none/install(mob/living/carbon/human/user)
	to_chat(user, "You have elected to not have an AntagCorp portable teleportation relay installed!")
	return FALSE

/*
 * give_uplink()
 *
 * Gives the mob an uplink, hidden in the place that's chosen in their preferences.
 * Returns TRUE if one was installed, FALSE if not.
 */
/mob/living/carbon/human/proc/give_uplink()
	var/chosen_name = client?.prefs.uplinklocation
	for_no_type_check(var/decl/uplink_source/source, GET_DECL_SUBTYPE_INSTANCES(/decl/uplink_source))
		if(source.name == chosen_name)
			return source.install(src)

	to_chat(src, "You have not selected a location for your relay in the antagonist options! Defaulting to PDA!")
	var/decl/uplink_source/pda/default_source = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	return default_source.install(src)