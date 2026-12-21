/obj/item/tank/jetpack/verb/moveup()
	set category = PANEL_OBJECT
	set name = "Move Upwards"

	if(allow_thrust(0.01, usr))
		var/turf/controllerlocation = locate(1, 1, usr.z)
		var/legal = FALSE
		for(var/obj/effect/landmark/zcontroller/controller in controllerlocation)
			legal = controller.up
			if(controller.up)
				var/turf/T = locate(usr.x, usr.y, controller.up_target)
				if(isnotnull(T) && (isspace(T) || isopenspace(T)))
					var/blocked = FALSE
					for_no_type_check(var/atom/movable/mover, T)
						if(mover.density)
							blocked = TRUE
							to_chat(usr, SPAN_WARNING("You bump into [mover.name]."))
							break
					if(!blocked)
						usr.Move(T)
						to_chat(usr, "You move upwards.")
				else
					to_chat(usr, SPAN_WARNING("There is something in your way."))
		if(!legal)
			to_chat(usr, "There is nothing of interest in this direction.")
	return TRUE

/obj/item/tank/jetpack/verb/movedown()
	set category = PANEL_OBJECT
	set name = "Move Downwards"

	if(allow_thrust(0.01, usr))
		var/turf/controllerlocation = locate(1, 1, usr.z)
		var/legal = FALSE
		for(var/obj/effect/landmark/zcontroller/controller in controllerlocation)
			legal = controller.down
			if(controller.down)
				var/turf/T = locate(usr.x, usr.y, controller.down_target)
				var/turf/S = locate(usr.x, usr.y, usr.z)
				if(isnotnull(T) && (isspace(S) || isopenspace(S)))
					var/blocked = FALSE
					for_no_type_check(var/atom/movable/mover, T)
						if(mover.density)
							blocked = TRUE
							to_chat(usr, SPAN_WARNING("You bump into [mover.name]."))
							break
					if(!blocked)
						usr.Move(T)
						to_chat(usr, "You move downwards.")
				else
					to_chat(usr, SPAN_WARNING("You can't move through the floor."))
		if(!legal)
			to_chat(usr, "There is nothing of interest in this direction.")
	return TRUE