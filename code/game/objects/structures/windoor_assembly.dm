/* Windoor (window door) assembly -Nodrak
 * Step 1: Create a windoor out of rglass
 * Step 2: Add r-glass to the assembly to make a secure windoor (Optional)
 * Step 3: Rotate or Flip the assembly to face and open the way you want
 * Step 4: Wrench the assembly in place
 * Step 5: Add cables to the assembly
 * Step 6: Set access for the door.
 * Step 7: Screwdriver the door to complete
 */

/obj/structure/windoor_assembly
	icon = 'icons/obj/doors/windoor.dmi'

	name = "windoor assembly"
	icon_state = "l_windoor_assembly01"
	anchored = FALSE
	density = FALSE
	dir = NORTH

	var/ini_dir
	var/obj/item/airlock_electronics/electronics = null

	//Vars to help with the icon's name
	var/facing = "l"	//Does the windoor open to the left or right?
	var/secure = ""		//Whether or not this creates a secure windoor
	var/state = "01"	//How far the door assembly has progressed in terms of sprites

/obj/structure/windoor_assembly/New(dir = NORTH)
	..()
	src.ini_dir = src.dir
	update_nearby_tiles(need_rebuild = 1)

/obj/structure/windoor_assembly/Destroy()
	density = FALSE
	update_nearby_tiles()
	QDEL_NULL(electronics)
	return ..()

/obj/structure/windoor_assembly/update_icon()
	icon_state = "[facing]_[secure]windoor_assembly[state]"

/obj/structure/windoor_assembly/CanPass(atom/movable/mover, turf/target, height = 0, air_group = 0)
	if(istype(mover) && HAS_PASS_FLAGS(mover, PASS_FLAG_GLASS))
		return TRUE
	if(get_dir(loc, target) == dir) //Make sure looking at appropriate border
		if(air_group)
			return FALSE
		return !density
	else
		return TRUE

/obj/structure/windoor_assembly/CheckExit(atom/movable/mover, turf/target)
	if(istype(mover) && HAS_PASS_FLAGS(mover, PASS_FLAG_GLASS))
		return TRUE
	if(get_dir(loc, target) == dir)
		return !density
	else
		return TRUE

//I really should have spread this out across more states but thin little windoors are hard to sprite.
/obj/structure/windoor_assembly/attack_tool(obj/item/tool, mob/user)
	switch(state)
		if("01")
			if(iswelder(tool) && !anchored)
				var/decl/tool/welder/welder = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(welder.do_job(
					tool, user, src, 4 SECONDS,
					message = "You start to disassemble the windoor assembly.",
					others_message = "[user] disassembles the windoor assembly."
				) && !anchored)
					to_chat(user, SPAN_INFO("You disassembled the windoor assembly!"))
					new /obj/item/stack/sheet/glass/reinforced(GET_TURF(src), 5)
					if(secure)
						new /obj/item/stack/rods(GET_TURF(src), 4)
					qdel(src)
				return TRUE

			//Wrenching an unsecure assembly anchors it in place, and the other way around. Step 4 complete or undone.
			if(iswrench(tool))
				var/was_anchored = anchored
				var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(wrench.do_job(
					tool, user, src, 4 SECONDS,
					message = "You start to [anchored ? "unsecure the windoor assembly from" : "secure the windoor assembly to"] the floor.",
					others_message = "[user] [anchored ? "unsecures the windoor assembly from" : "secures the windoor assembly to"] the floor.",
					volume = 100
				) && state == "01" && anchored == was_anchored)
					anchored = !anchored
					to_chat(user, SPAN_INFO("You've [anchored ? "" : "un"]secured the windoor assembly!"))
					update_name()
				return TRUE

			//Adding cable to the assembly. Step 5 complete.
			if(iscable(tool) && anchored)
				var/decl/tool/cable_coil/cable = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(cable.do_job(
					tool, user, src, 4 SECONDS,
					message = "You start to wire the windoor assembly.",
					others_message = "[user] wires the windoor assembly.",
					amount = 1
				) && state == "01" && anchored && cable.use_up(tool, 1))
					to_chat(user, SPAN_INFO("You wire the windoor!"))
					state = "02"
					update_name()
					update_icon()
				return TRUE

		if("02")
			//Removing wire from the assembly. Step 5 undone.
			if(iswirecutter(tool) && isnull(electronics))
				var/decl/tool/wirecutters/wirecutters = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(wirecutters.do_job(
					tool, user, src, 4 SECONDS,
					message = "You start to cut the wires from the windoor assembly.",
					others_message = "[user] cuts the wires from the windoor assembly.",
					volume = 100
				) && state == "02" && isnull(electronics))
					to_chat(user, SPAN_INFO("You cut the windoor wires!"))
					new /obj/item/stack/cable_coil(GET_TURF(user), 1)
					state = "01"
					update_name()
					update_icon()
				return TRUE

			//Screwdriver to remove airlock electronics. Step 6 undone.
			if(isscrewdriver(tool) && isnotnull(electronics))
				var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(screwdriver.do_job(
					tool, user, src, 4 SECONDS,
					message = "You start to uninstall electronics from the windoor assembly.",
					others_message = "[user] removes the electronics from the windoor assembly.",
					volume = 100
				) && isnotnull(electronics))
					to_chat(user, SPAN_INFO("You've removed the airlock electronics!"))
					electronics.forceMove(loc)
					electronics = null
					update_name()
				return TRUE

			//Crowbar to complete the assembly, Step 7 complete.
			if(iscrowbar(tool))
				if(isnull(electronics))
					to_chat(user, SPAN_WARNING("The assembly is missing electronics."))
					return TRUE
				CLOSE_BROWSER(user, "window=windoor_access")
				var/decl/tool/crowbar/crowbar = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(crowbar.do_job(
					tool, user, src, 4 SECONDS,
					message = "You start prying the windoor into the frame.",
					others_message = "[user] pries the windoor into the frame.",
					volume = 100
				) && isnotnull(electronics))
					to_chat(user, SPAN_INFO("You finish the windoor!"))
					finish()
				return TRUE

	return ..()

/obj/structure/windoor_assembly/attack_by(obj/item/I, mob/user)
	//Adding rods makes the assembly a secure windoor assembly. Step 2 (optional) complete.
	if(state == "01" && istype(I, /obj/item/stack/rods) && !secure)
		var/obj/item/stack/rods/rods = I
		if(rods.amount < 4)
			to_chat(user, SPAN_WARNING("You need more rods to do this."))
			return TRUE
		to_chat(user, SPAN_INFO("You start to reinforce the windoor with rods."))
		if(do_after(user, 4 SECONDS, src, bar_over_user = TRUE) && !GC_DESTROYED(src) && state == "01" && !secure && rods.use(4))
			to_chat(user, SPAN_INFO("You reinforce the windoor."))
			secure = "secure_"
			update_name()
			update_icon()
		return TRUE

	//Adding airlock electronics for access. Step 6 complete.
	if(state == "02" && istype(I, /obj/item/airlock_electronics) && isnull(electronics) && I.icon_state != "door_electronics_smoked")
		playsound(src, 'sound/items/Screwdriver.ogg', 100, 1)
		user.visible_message(
			"[user] installs the electronics into the windoor assembly.",
			"You start to install electronics into the windoor assembly."
		)
		if(do_after(user, 4 SECONDS, src, bar_over_user = TRUE) && !GC_DESTROYED(src) && !GC_DESTROYED(I) && state == "02" && isnull(electronics))
			user.drop_item()
			I.forceMove(src)
			to_chat(user, SPAN_INFO("You've installed the airlock electronics!"))
			electronics = I
			update_name()
		return TRUE

	return ..()

/obj/structure/windoor_assembly/proc/update_name()
	if(isnotnull(electronics))
		name = "Near finished Windoor Assembly"
		return
	var/progress = state == "02" ? "Wired " : (anchored ? "Anchored " : "")
	name = "[secure ? "Secure " : ""][progress]Windoor Assembly"

// Replaces this with the finished windoor.
/obj/structure/windoor_assembly/proc/finish()
	var/windoor_path = secure ? /obj/machinery/door/window/brigdoor : /obj/machinery/door/window
	var/obj/machinery/door/window/windoor = new windoor_path(loc)
	windoor.base_state = "[facing == "l" ? "left" : "right"][secure ? "secure" : ""]"
	windoor.icon_state = "[windoor.base_state]open"
	windoor.set_dir(dir)
	windoor.density = FALSE

	if(electronics.one_access)
		windoor.req_access = null
		windoor.req_one_access = electronics.conf_access
	else
		windoor.req_access = electronics.conf_access
	windoor.electronics = electronics
	electronics.forceMove(windoor)
	electronics = null // Otherwise this would delete them.
	qdel(src)


//Rotates the windoor assembly clockwise
/obj/structure/windoor_assembly/verb/revrotate()
	set category = null
	set name = "Rotate Windoor Assembly"
	set src in oview(1)

	if(src.anchored)
		to_chat(usr, SPAN_WARNING("It is fastened to the floor; therefore, you can't rotate it!"))
		return FALSE
	if(src.state != "01")
		update_nearby_tiles(need_rebuild = 1) //Compel updates before

	src.set_dir(turn(src.dir, 270))

	if(src.state != "01")
		update_nearby_tiles(need_rebuild = 1)

	src.ini_dir = src.dir
	update_icon()
	return

//Flips the windoor assembly, determines whather the door opens to the left or the right
/obj/structure/windoor_assembly/verb/flip()
	set category = null
	set name = "Flip Windoor Assembly"
	set src in oview(1)

	if(src.facing == "l")
		to_chat(usr, "The windoor will now slide to the right.")
		src.facing = "r"
	else
		src.facing = "l"
		to_chat(usr, "The windoor will now slide to the left.")

	update_icon()
	return

/obj/structure/windoor_assembly/proc/update_nearby_tiles(need_rebuild)
	if(!global.PCair)
		return FALSE

	global.PCair.mark_for_update(loc)

	return TRUE