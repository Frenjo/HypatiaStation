/obj/item/frame
	name = "frame"
	desc = "Used for building machines."
	icon = 'icons/obj/machines/monitors.dmi'
	icon_state = "alarm_bitem"
	obj_flags = OBJ_FLAG_CONDUCT
	var/build_machine_type
	var/refund_amt = 2
	var/refund_type = /obj/item/stack/sheet/steel
	var/reverse = FALSE // Whether the resulting object faces towards the wall instead of away from it, like light fixtures do.

/obj/item/frame/attack_tool(obj/item/tool, mob/user)
	if(iswrench(tool))
		var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(wrench.do_job(tool, user, src))
			new refund_type(GET_TURF(src), refund_amt)
			qdel(src)
		return TRUE

	return ..()

// Tries to put this up on a wall, on the side that the user's standing on.
/obj/item/frame/proc/try_build(turf/on_wall, mob/user)
	if(get_dist(on_wall, user) > 1)
		return

	var/direction = get_dir(on_wall, user)
	if(!(direction in GLOBL.cardinal))
		return

	var/turf/location = GET_TURF(user)
	var/area/area = GET_AREA(location)
	if(!isfloorturf(location))
		to_chat(user, SPAN_WARNING("\The [src] cannot be placed on this spot."))
		return
	if(!area.requires_power || area.always_unpowered)
		to_chat(user, SPAN_WARNING("\The [src] cannot be placed in this area."))
		return
	if(!can_build_at(location, direction, user))
		return

	build_at(location, reverse ? GLOBL.reverse_dir[direction] : direction)
	qdel(src)

// Returns TRUE if there's room for this, otherwise tells the user why not. The direction is the one facing away from the wall.
/obj/item/frame/proc/can_build_at(turf/location, direction, mob/user)
	if(has_wall_item(location, direction))
		to_chat(user, SPAN_WARNING("There's already an item on this wall!"))
		return FALSE
	return TRUE

/obj/item/frame/proc/build_at(turf/location, direction)
	new build_machine_type(location, direction, src)

/*
APC ITEM
Handheld APC frame, for placing on walls
The original which most of the others were shamelessly copied from
*/
/obj/item/frame/apc
	name = "\improper APC frame"
	desc = "Used for repairing or building APCs"
	icon = 'icons/obj/items/apc_repair.dmi'
	icon_state = "apc_frame"
	build_machine_type = /obj/machinery/power/apc
	reverse = TRUE

/obj/item/frame/apc/can_build_at(turf/location, direction, mob/user)
	var/area/area = GET_AREA(location)
	if(isnotnull(area.get_apc()))
		to_chat(user, SPAN_WARNING("This area already has an APC."))
		return FALSE // Only one APC per area.

	for(var/obj/machinery/power/terminal/terminal in location)
		if(isnotnull(terminal.master))
			to_chat(user, SPAN_WARNING("There is another network terminal here."))
			return FALSE
		new /obj/item/stack/cable_coil(location, 10)
		to_chat(user, "You cut the cables and disassemble the unused power terminal.")
		qdel(terminal)
	return TRUE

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
	reverse = TRUE

// The second argument for these is the light that they were made from, not a direction.
/obj/item/frame/light_fixture/build_at(turf/location, direction)
	var/obj/machinery/light_frame/light_frame = new build_machine_type(location)
	light_frame.set_dir(direction)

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