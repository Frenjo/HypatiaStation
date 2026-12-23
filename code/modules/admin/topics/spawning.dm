/*
 * Spawning
 */
/decl/admin_topic/create_object
	href_key = "create_object"
	required_rights = R_SPAWN

/decl/admin_topic/create_object/execute(mob/user, datum/admins/admin, list/href_list)
	return admin.create_object(user)

/decl/admin_topic/quick_create_object
	href_key = "quick_create_object"
	required_rights = R_SPAWN

/decl/admin_topic/quick_create_object/execute(mob/user, datum/admins/admin, list/href_list)
	return admin.quick_create_object(user)

/decl/admin_topic/create_turf
	href_key = "create_turf"
	required_rights = R_SPAWN

/decl/admin_topic/create_turf/execute(mob/user, datum/admins/admin, list/href_list)
	return admin.create_turf(user)

/decl/admin_topic/create_mob
	href_key = "create_mob"
	required_rights = R_SPAWN

/decl/admin_topic/create_mob/execute(mob/user, datum/admins/admin, list/href_list)
	return admin.create_mob(user)

//this is the laggiest thing ever
/decl/admin_topic/spawn_objects
	href_key = "object_list"
	required_rights = R_SPAWN

/decl/admin_topic/spawn_objects/execute(mob/user, datum/admins/admin, list/href_list)
	if(!CONFIG_GET(/decl/configuration_entry/allow_admin_spawning))
		to_chat(user, SPAN_WARNING("Spawning of items is not allowed."))
		return

	var/atom/loc = user.loc

	var/dirty_paths
	if (istext(href_list["object_list"]))
		dirty_paths = list(href_list["object_list"])
	else if (istype(href_list["object_list"], /list))
		dirty_paths = href_list["object_list"]

	var/paths = list()
	var/removed_paths = list()

	for(var/dirty_path in dirty_paths)
		var/path = text2path(dirty_path)
		if(!path)
			removed_paths += dirty_path
			continue
		else if(!ispath(path, /obj) && !ispath(path, /turf) && !ispath(path, /mob))
			removed_paths += dirty_path
			continue
		else if(ispath(path, /obj/item/gun/energy/pulse_rifle))
			if(!check_rights(R_FUN,0))
				removed_paths += dirty_path
				continue
		else if(ispath(path, /obj/item/melee/energy/blade))//Not an item one should be able to spawn./N
			if(!check_rights(R_FUN,0))
				removed_paths += dirty_path
				continue
		else if(ispath(path, /obj/effect/bhole))
			if(!check_rights(R_FUN,0))
				removed_paths += dirty_path
				continue
		paths += path

	if(!paths)
		alert(user, "The path list you sent is empty")
		return
	if(length(paths) > 5)
		alert(user, "Select fewer object types, (max 5)")
		return
	else if(length(removed_paths))
		alert(user, "Removed:\n" + jointext(removed_paths, "\n"))

	var/list/offset = splittext(href_list["offset"],",")
	var/number = dd_range(1, 100, text2num(href_list["object_count"]))
	var/X = length(offset) ? text2num(offset[1]) : 0
	var/Y = length(offset) > 1 ? text2num(offset[2]) : 0
	var/Z = length(offset) > 2 ? text2num(offset[3]) : 0
	var/tmp_dir = href_list["object_dir"]
	var/obj_dir = tmp_dir ? text2num(tmp_dir) : 2
	if(!obj_dir || !(obj_dir in list(1,2,4,8,5,6,9,10)))
		obj_dir = 2
	var/obj_name = sanitize(href_list["object_name"])
	var/where = href_list["object_where"]
	if(!(where in list("onfloor", "inhand", "inmarked")))
		where = "onfloor"

	if(where == "inhand")
		to_chat(user, SPAN_WARNING("Support for inhand not available yet. Will spawn on floor."))
		where = "onfloor"

	if(where == "inhand")	//Can only give when human or monkey
		if(!(ishuman(user) || isprimitive(user)))
			to_chat(user, SPAN_WARNING("Can only spawn in hand when you're a human or a monkey."))
			where = "onfloor"
		else if(user.get_active_hand())
			to_chat(user, SPAN_WARNING("Your active hand is full. Spawning on floor."))
			where = "onfloor"

	if(where == "inmarked")
		if(!admin.marked_datum)
			to_chat(user, SPAN_WARNING("You don't have any object marked. Abandoning spawn."))
			return
		else
			if(!isatom(admin.marked_datum))
				to_chat(user, SPAN_WARNING("The object you have marked cannot be used as a target. Target must be of type /atom. Abandoning spawn."))
				return

	var/atom/target //Where the object will be spawned
	switch ( where )
		if ( "onfloor" )
			switch (href_list["offset_type"])
				if ("absolute")
					target = locate(0 + X,0 + Y,0 + Z)
				if ("relative")
					target = locate(loc.x + X,loc.y + Y,loc.z + Z)
		if ( "inmarked" )
			target = admin.marked_datum

	if(target)
		for(var/path in paths)
			for(var/i = 0; i < number; i++)
				if(path in typesof(/turf))
					var/turf/O = target
					var/turf/N = O.change_turf(path)
					if(N)
						if(obj_name)
							N.name = obj_name
				else
					var/atom/O = new path(target)
					if(O)
						O.set_dir(obj_dir)
						if(obj_name)
							O.name = obj_name
							if(ismob(O))
								var/mob/M = O
								M.real_name = obj_name

	if(number == 1)
		log_admin("[key_name(user)] created a [english_list(paths)]")
		for(var/path in paths)
			if(ispath(path, /mob))
				message_admins("[key_name_admin(user)] created a [english_list(paths)]", 1)
				break
	else
		log_admin("[key_name(user)] created [number]ea [english_list(paths)]")
		for(var/path in paths)
			if(ispath(path, /mob))
				message_admins("[key_name_admin(user)] created [number]ea [english_list(paths)]", 1)
				break