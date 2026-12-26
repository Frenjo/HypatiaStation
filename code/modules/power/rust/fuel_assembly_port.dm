// Originally from code/WorkInProgress/Cael_Aislinn/Rust/fuel_assembly_port.dm.
/obj/machinery/rust_wallmount/fuel_assembly_port
	name = "fuel assembly port"
	icon_state = "port2"
	density = FALSE

	open_icon_state = "port2"
	closed_icon_state = "port0"

	module_type = /obj/item/module/rust_fuel_port
	frame_type = /obj/item/frame/rust/fuel_assembly_port

	var/obj/item/fuel_assembly/cur_assembly
	var/busy = 0

/obj/machinery/rust_wallmount/fuel_assembly_port/can_open_cover(mob/user)
	if(isnotnull(cur_assembly))
		to_chat(user, SPAN_WARNING("You cannot open the cover while there is a fuel assembly inside!"))
		return FALSE
	return TRUE

/obj/machinery/rust_wallmount/fuel_assembly_port/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/fuel_assembly) && !opened)
		if(isnotnull(cur_assembly))
			to_chat(user, SPAN_WARNING("There is already a fuel rod assembly inside!"))
			return TRUE
		cur_assembly = I
		user.drop_item()
		I.forceMove(src)
		icon_state = "port1"
		to_chat(user, SPAN_INFO("You insert \the [I] into \the [src]. Touch the panel again to insert \the [I] into the injector."))
		return TRUE
	return ..()

/obj/machinery/rust_wallmount/fuel_assembly_port/attack_hand(mob/user)
	add_fingerprint(user)
	if(stat & (BROKEN|NOPOWER) || opened)
		return

	if(cur_assembly)
		if(try_insert_assembly())
			to_chat(user, SPAN_INFO("[icon2html(src, user)] [src] inserts its fuel rod assembly into an injector."))
		else
			if(eject_assembly())
				to_chat(user, SPAN_WARNING("[icon2html(src, user)] [src] ejects its fuel assembly. Check the fuel injector status."))
			else if(try_draw_assembly())
				to_chat(user, SPAN_INFO("[icon2html(src, user)] [src] draws a fuel rod assembly from an injector."))
	else if(try_draw_assembly())
		to_chat(user, SPAN_INFO("[icon2html(src, user)] [src] draws a fuel rod assembly from an injector."))
	else
		to_chat(user, SPAN_WARNING("[icon2html(src, user)] [src] was unable to draw a fuel rod assembly from an injector."))

/obj/machinery/rust_wallmount/fuel_assembly_port/proc/try_insert_assembly()
	var/success = 0
	if(cur_assembly)
		var/turf/check_turf = get_step(GET_TURF(src), src.dir)
		check_turf = get_step(check_turf, src.dir)
		for(var/obj/machinery/power/rust_fuel_injector/I in check_turf)
			if(I.stat & (BROKEN|NOPOWER))
				break
			if(I.cur_assembly)
				break
			if(I.state != 2)
				break

			I.cur_assembly = cur_assembly
			cur_assembly.forceMove(I)
			cur_assembly = null
			icon_state = "port0"
			success = 1

	return success

/obj/machinery/rust_wallmount/fuel_assembly_port/proc/eject_assembly()
	if(cur_assembly)
		cur_assembly.forceMove(loc)//get_step(GET_TURF(src), src.dir)
		cur_assembly = null
		icon_state = "port0"
		return TRUE

/obj/machinery/rust_wallmount/fuel_assembly_port/proc/try_draw_assembly()
	var/success = 0
	if(!cur_assembly)
		var/turf/check_turf = get_step(GET_TURF(src), src.dir)
		check_turf = get_step(check_turf, src.dir)
		for(var/obj/machinery/power/rust_fuel_injector/I in check_turf)
			if(I.stat & (BROKEN|NOPOWER))
				break
			if(!I.cur_assembly)
				break
			if(I.injecting)
				break
			if(I.state != 2)
				break

			cur_assembly = I.cur_assembly
			cur_assembly.forceMove(src)
			I.cur_assembly = null
			icon_state = "port1"
			success = 1
			break

	return success

/obj/machinery/rust_wallmount/fuel_assembly_port/verb/eject_assembly_verb()
	set category = null
	set name = "Eject Assembly From Port"
	set src in oview(1)

	eject_assembly()