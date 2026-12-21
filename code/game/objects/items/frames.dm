/obj/item/frame
	name = "frame"
	desc = "Used for building machines."
	icon = 'icons/obj/machines/monitors.dmi'
	icon_state = "alarm_bitem"
	obj_flags = OBJ_FLAG_CONDUCT
	var/build_machine_type
	var/refund_amt = 2
	var/refund_type = /obj/item/stack/sheet/steel
	var/reverse = 0 // if resulting object faces opposite its dir (like light fixtures)

/obj/item/frame/attack_tool(obj/item/tool, mob/user)
	if(iswrench(tool))
		var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(wrench.do_job(tool, user, src))
			new refund_type(GET_TURF(src), refund_amt)
			qdel(src)
		return TRUE

	return ..()

/obj/item/frame/proc/try_build(turf/on_wall)
	if(get_dist(on_wall, usr) > 1)
		return

	var/ndir = get_dir(on_wall, usr)
	if(!(ndir in GLOBL.cardinal))
		return

	var/turf/loc = GET_TURF(usr)
	var/area/A = loc.loc
	if(!isfloorturf(loc))
		to_chat(usr, SPAN_WARNING("\The [src] cannot be placed on this spot."))
		return
	if(!A.requires_power || A.always_unpowered)
		to_chat(usr, SPAN_WARNING("\The [src] cannot be placed in this area."))
		return

	if(has_wall_item(loc, ndir))
		to_chat(usr, SPAN_WARNING("There's already an item on this wall!"))
		return

	new build_machine_type(loc, ndir, src)
	qdel(src)

/*
AIR ALARM ITEM
Handheld air alarm frame, for placing on walls
Code shamelessly copied from apc_frame
*/
/obj/item/frame/alarm
	name = "air alarm frame"
	desc = "Used for building Air Alarms"
	build_machine_type = /obj/machinery/air_alarm

/*
FIRE ALARM ITEM
Handheld fire alarm frame, for placing on walls
Code shamelessly copied from apc_frame
*/
/obj/item/frame/firealarm
	name = "fire alarm frame"
	desc = "Used for building Fire Alarms"
	icon_state = "fire_bitem"
	build_machine_type = /obj/machinery/fire_alarm

/*
TUBE LIGHT FIXTURE ITEM
Handheld tube light fixture, for placing on walls.
Code not shamelessly copied from apc_frame. -Frenjo
*/
/obj/item/frame/light_fixture
	name = "light fixture frame"
	desc = "Used for building lights."
	icon = 'icons/obj/lighting.dmi'
	icon_state = "tube-construct-item"
	build_machine_type = /obj/machinery/light_frame
	reverse = 1

/*
BULB LIGHT FIXTURE ITEM
Handheld bulb light fixture, for placing on walls.
Code not shamelessly copied from apc_frame. -Frenjo
*/
/obj/item/frame/light_fixture/small
	name = "small light fixture frame"
	desc = "Used for building small lights."
	icon_state = "bulb-construct-item"
	build_machine_type = /obj/machinery/light_frame/small
	refund_amt = 1