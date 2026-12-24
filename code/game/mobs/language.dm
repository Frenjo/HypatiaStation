/*
 * Language Handling
 */
// Teaches the mob a language by typepath. Returns TRUE if it didn't already know it.
/mob/proc/add_language(language_type)
	var/decl/language/new_language = GET_DECL_INSTANCE(language_type)
	if(new_language in languages)
		return FALSE

	languages.Add(new_language)
	return TRUE

// Makes the mob forget a language by typepath. Returns TRUE if it knew it.
/mob/proc/remove_language(language_type)
	return languages.Remove(GET_DECL_INSTANCE(language_type))

// Can we speak this language, as opposed to just understanding it?
/mob/proc/can_speak(decl/language/speaking)
	return (universal_speak || (speaking in languages))

// Returns the language that we speak when we don't use a language key, or null for Common.
/mob/proc/get_default_language()
	RETURN_TYPE(/decl/language)

	return null

//TBD
/mob/verb/check_languages()
	set category = PANEL_IC
	set name = "Check Known Languages"
	set src = usr

	var/dat = "<b><font size = 5>Known Languages</font></b><br/><br/>"

	for_no_type_check(var/decl/language/L, languages)
		dat += "<b>[L.name] ([can_speak(L) ? "[LANGUAGE_PREFIX_KEY][L.key]" : "only understood"])</b><br/>[L.desc]<br/><br/>"

	SHOW_BROWSER(src, dat, "window=checklanguage")