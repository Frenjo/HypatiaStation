/*
 * Load Map Template
 * Loads one of the map templates during a round, either onto a new level of its own or wherever the admin is.
 */
/client/proc/load_map_template()
	set category = PANEL_DEBUG
	set name = "Load Map Template"
	set desc = "Loads a map template, such as a ruin, into the world."

	if(!check_rights(R_SPAWN))
		return
	if(!global.CTmaster?.initialised)
		to_chat(src, SPAN_WARNING("The game is still starting up."))
		return

	var/list/templates = list()
	for(var/datum/map_template/template_type as anything in typesof(/datum/map_template))
		if(ispath(template_type, /datum/map_template/holodeck)) // These only work on the holodeck.
			continue
		if(isnotnull(initial(template_type.path)))
			templates["[initial(template_type.name)] ([initial(template_type.path)])"] = template_type

	var/chosen = input(src, "Which map template should be loaded?", "Load Map Template") as null | anything in templates
	if(isnull(chosen))
		return
	var/template_type = templates[chosen]
	var/datum/map_template/template = new template_type()
	if(istype(template, /datum/map_template/base))
		var/datum/map_template/base/base = template
		if(base.is_loaded()) // A second copy would share its areas with the first one, which would break its shuttle.
			to_chat(src, SPAN_WARNING("The [base.name] has already been loaded."))
			return
	var/datum/parsed_map/map = template.get_map()

	var/turf/corner = null
	switch(alert(src, "The [template.name] is [map.width] by [map.height] tiles. Where should it go? If it's put here, your tile will be the bottom left corner and anything under it will be replaced.", "Load Map Template", "New Level", "Here", "Cancel"))
		if("New Level")
			corner = template.load_on_new_level()
		if("Here")
			corner = GET_TURF(mob)
			if(isnull(corner))
				return
			if(corner.x + map.width - 1 > world.maxx || corner.y + map.height - 1 > world.maxy)
				to_chat(src, SPAN_WARNING("The [template.name] doesn't fit here."))
				return
			if(!template.load(corner))
				corner = null
		else
			return

	if(isnull(corner))
		to_chat(src, SPAN_WARNING("The [template.name] couldn't be loaded."))
		return

	var/middle_x = corner.x + floor(map.width / 2)
	var/middle_y = corner.y + floor(map.height / 2)
	log_admin("[key_name(src)] loaded the map template [template.name] at [corner.x], [corner.y], [corner.z].")
	message_admins("[key_name_admin(src)] loaded the map template [template.name] (<A href='byond://?_src_=holder;adminplayerobservecoodjump=1;X=[middle_x];Y=[middle_y];Z=[corner.z]'>JMP</a>)", 1)
	feedback_add_details("admin_verb", "LMT") //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!