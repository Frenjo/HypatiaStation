// Updates the screentip to reflect what we're hovering over.
/atom/MouseEntered(location, control, params)
	. = ..()
	var/client/client = usr?.client
	var/datum/hud/active_hud = client?.mob?.hud_used
	if(isnotnull(active_hud))
		if(!client.prefs.screentip_pref || HAS_ATOM_FLAGS(src, ATOM_FLAG_NO_SCREENTIP))
			active_hud.screentip_text.maptext = ""
		else
			active_hud.screentip_text.maptext = "<span style='text-align: center; vertical-align: top; font-size: 10px; color: [client?.prefs?.screentip_colour]'>[name]</span>"