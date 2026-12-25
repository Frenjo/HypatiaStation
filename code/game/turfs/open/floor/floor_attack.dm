/turf/open/floor/attack_paw(mob/user)
	return attack_hand(user)

/turf/open/floor/attack_hand(mob/user)
	user.drag_pulled_towards(src)

/turf/open/floor/attack_tool(obj/item/tool, mob/user)
	if(iscrowbar(tool))
		var/decl/tool/crowbar/crowbar = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(!crowbar.do_job(tool, user, src, volume = 80))
			return TRUE

		if(broken || burnt)
			to_chat(user, SPAN_WARNING("You remove the broken plating."))
		else
			if(isnotnull(tile_path))
				var/obj/item/I = new tile_path(src)
				if(istype(src, /turf/open/floor/light))
					var/turf/open/floor/light/light_floor = src
					var/obj/item/stack/tile/light/light_stack = I
					light_stack.on = light_floor.get_on()
					light_stack.state = light_floor.get_state()
				to_chat(user, SPAN_WARNING("You remove \the [I]."))

		make_plating()
		return TRUE

	if(iscable(tool))
		to_chat(user, SPAN_WARNING("You must remove the plating first."))
		return TRUE

	if(istype(tool, /obj/item/shovel))
		to_chat(user, SPAN_WARNING("You cannot shovel this."))
		return TRUE

	return ..()

/turf/open/floor/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/stack/rods))
		to_chat(user, SPAN_WARNING("You must remove the plating first."))
		return TRUE

	return ..()