// Returns a list of the /decl/emote typepaths that this type of mob can use.
// This is only called once per type, so it can't depend on anything that differs between mobs of the same type.
/mob/living/proc/get_emote_paths()
	return list(/decl/emote/deathgasp)

/mob/living/carbon/get_emote_paths()
	return ..() + list(
		/decl/emote/collapse, /decl/emote/drool, /decl/emote/moan,
		/decl/emote/shake, /decl/emote/shiver, /decl/emote/twitch,
		/decl/emote/vocal/choke, /decl/emote/vocal/gasp, /decl/emote/vocal/whimper
	)

// Returns an associative list of emotes by their key, which is shared between everything with the same get_emotes_type().
/mob/living/proc/get_emotes()
	var/static/list/emotes_by_type = list()

	var/emotes_type = get_emotes_type()
	. = emotes_by_type[emotes_type]
	if(isnull(.))
		. = list()
		for(var/emote_path in get_emote_paths())
			var/decl/emote/emote = GET_DECL_INSTANCE(emote_path)
			.[emote.key] = emote
		emotes_by_type[emotes_type] = .

// Returns the typepath that our emotes are stored under.
/mob/living/proc/get_emotes_type()
	return type

// Called whenever the mob tries to use an emote that it has access to, even if it isn't able to perform it.
/mob/living/proc/on_emote(emote_key)
	return

// Returns TRUE if the emote was handled.
/mob/living/emote(act, message_type = EMOTE_VISIBLE, message = null)
	if(act == "me" || act == "custom")
		if(stat || is_silenced())
			return TRUE
		if(isnotnull(client) && (client.prefs.muted & MUTE_IC))
			FEEDBACK_IC_MUTED(src)
			return TRUE
		if(act == "me" && (!message || client?.handle_spam_prevention(message, MUTE_IC)))
			return TRUE
		custom_emote(message_type, message)
		return TRUE

	if(act == "help")
		show_emote_help()
		return TRUE

	var/param = null
	var/separator = findtext(act, "-")
	if(separator)
		param = copytext(act, separator + 1)
		act = copytext(act, 1, separator)

	if(findtext(act, "s", -1) && !findtext(act, "_", -2)) // Removes ending s's unless they are prefixed with a '_'.
		act = copytext(act, 1, -1)

	var/decl/emote/emote = get_emotes()[act]
	if(isnull(emote) || !emote.can_use_emote(src))
		if(usr == src) // Don't tell mobs about emotes that they didn't try to use themselves.
			to_chat(src, SPAN_INFO("Unusable emote '[act]'. Say *help for a list."))
		return FALSE

	on_emote(emote.key)
	emote.do_emote(src, param)
	return TRUE

/mob/living/proc/show_emote_help()
	var/list/emotes = get_emotes()
	var/list/keys = list()
	for(var/key in emotes)
		var/decl/emote/emote = emotes[key]
		if(emote.can_use_emote(src))
			keys.Add("[key][emote.accepts_target ? "-(none)/mob" : emote.parameter_hint]")
	to_chat(src, jointext(keys, ", "))
