/datum/mind
	var/memory

/datum/mind/proc/store_memory(new_text)
	memory += "[new_text]<BR>"

/datum/mind/proc/show_memory(mob/recipient)
	var/output = "<B>[current.real_name]'s Memory</B><HR>"
	output += memory

	if(length(objectives))
		output += "<HR><B>Objectives:</B>"

		var/obj_count = 1
		for_no_type_check(var/datum/objective/objective, objectives)
			output += "<B>Objective #[obj_count]</B>: [objective.explanation_text]"
			obj_count++

	SHOW_BROWSER(recipient, output, "window=memory")

/datum/mind/proc/edit_memory()
	if(isnull(global.PCticker?.mode))
		alert("Not before round-start!", "Alert")
		return

	var/out = "<B>[name]</B>[(current && (current.real_name != name)) ? " (as [current.real_name])" : ""]<br>"
	out += "Mind currently owned by key: [key] [active ? "(synced)" : "(not synced)"]<br>"
	out += "Assigned role: [assigned_job?.title]. <a href='byond://?src=\ref[src];role_edit=1'>Edit</a><br>"
	out += "Factions and special roles:<br>"

	// The current game mode's antagonists always go first.
	var/list/decl/special_role/roles = list()
	for(var/role_path in global.PCticker.mode.antagonist_roles)
		roles += GET_DECL_INSTANCE(role_path)
	for_no_type_check(var/decl/special_role/role, roles)
		if(isnotnull(role.panel_key) && role.has_panel_section(current))
			out += "[role.get_panel_section(src)]<br>"

	var/text = ""
	var/mob/living/carbon/human/H = current
	/*** IMPLANT ***/
	if(ishuman(current))
		if(H.is_mindshield_implanted())
			text = "Mindshield Implant: <a href='byond://?src=\ref[src];implant=shieldremove'>Remove</a> | <b>Implanted</b></br>"
		else
			text = "Mindshield Implant: <b>No Implant</b> | <a href='byond://?src=\ref[src];implant=shieldadd'>Implant him!</a></br>"
		if(H.is_loyalty_implanted())
			text = "Loyalty Implant: <a href='byond://?src=\ref[src];implant=loyaltyremove'>Remove</a> | <b>Implanted</b></br>"
		else
			text = "Loyalty Implant: <b>No Implant</b> | <a href='byond://?src=\ref[src];implant=loyaltyadd'>Implant him!</a></br>"
		out += "[text]<br>"
	else if(ismonkey(current))
		out += "Loyalty Implant: Don't implant that monkey!</br><br>"

	for_no_type_check(var/decl/special_role/role, get_ordered_special_roles("panel_order") - roles)
		if(role.has_panel_section(current))
			out += "[role.get_panel_section(src)]<br>"

	/*** MONKEY ***/
	if(iscarbon(current))
		text = "monkey"
		if(IS_GAME_MODE(/datum/game_mode/monkey))
			text = uppertext(text)
		text = "<i><b>[text]</b></i>: "
		if(ishuman(current))
			text += "<a href='byond://?src=\ref[src];monkey=healthy'>healthy</a>|<a href='byond://?src=\ref[src];monkey=infected'>infected</a>|<b>HUMAN</b>|other"
		else if(ismonkey(current))
			var/found = 0
			for_no_type_check(var/datum/disease/D, current.viruses)
				if(istype(D, /datum/disease/jungle_fever))
					found = 1

			if(found)
				text += "<a href='byond://?src=\ref[src];monkey=healthy'>healthy</a>|<b>INFECTED</b>|<a href='byond://?src=\ref[src];monkey=human'>human</a>|other"
			else
				text += "<b>HEALTHY</b>|<a href='byond://?src=\ref[src];monkey=infected'>infected</a>|<a href='byond://?src=\ref[src];monkey=human'>human</a>|other"

		else
			text += "healthy|infected|human|<b>OTHER</b>"
		out += "[text]<br>"

	if((has_special_role(/decl/special_role/revolutionary/head) || has_special_role(/decl/special_role/traitor) || has_special_role(/decl/special_role/operative)) \
		&& ishuman(current))
		text = "Uplink: <a href='byond://?src=\ref[src];common=uplink'>give</a>"
		var/obj/item/uplink/suplink = find_syndicate_uplink()
		var/crystals
		if(suplink)
			crystals = suplink.uses
		if(suplink)
			text += "|<a href='byond://?src=\ref[src];common=takeuplink'>take</a>"
			if(usr.client.holder.rights & R_FUN)
				text += ", <a href='byond://?src=\ref[src];common=crystals'>[crystals]</a> crystals"
			else
				text += ", [crystals] crystals"
		text += "." //hiel grammar
		out += text

	out += "<br>"

	out += "<b>Memory:</b><br>"
	out += memory
	out += "<br><a href='byond://?src=\ref[src];memory_edit=1'>Edit memory</a><br>"
	out += "Objectives:<br>"
	if(!length(objectives))
		out += "EMPTY<br>"
	else
		var/obj_count = 1
		for_no_type_check(var/datum/objective/objective, objectives)
			out += "<B>[obj_count]</B>: [objective.explanation_text] <a href='byond://?src=\ref[src];obj_edit=\ref[objective]'>Edit</a> <a href='byond://?src=\ref[src];obj_delete=\ref[objective]'>Delete</a> <a href='byond://?src=\ref[src];obj_completed=\ref[objective]'><font color=[objective.completed ? "green" : "red"]>Toggle Completion</font></a><br>"
			obj_count++
	out += "<a href='byond://?src=\ref[src];obj_add=1'>Add objective</a><br><br>"

	out += "<a href='byond://?src=\ref[src];obj_announce=1'>Announce objectives</a><br><br>"

	SHOW_BROWSER(usr, out, "window=edit_memory[src]")