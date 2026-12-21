/*
 * Hivebot Kit
 *
 * A packed structure. People can carry these, while hivebots have to pull them.
 */
/obj/item/hivebot_kit
	name = "hivebot kit"
	desc = "A heavy box of unfamiliar parts. There aren't any instructions."
	icon = 'icons/obj/storage/crate.dmi'
	icon_state = "crate"

	w_class = WEIGHT_CLASS_BULKY
	force = 5
	throw_speed = 1
	throw_range = 2

	var/decl/hivebot_blueprint/blueprint = null
	var/has_parts = FALSE // Whether we were packed up from a structure, so its own parts are inside.

/obj/item/hivebot_kit/New(loc, decl/hivebot_blueprint/new_blueprint)
	. = ..()
	if(isnotnull(new_blueprint))
		blueprint = new_blueprint
		name = "[blueprint.structure_type::name] kit"

/obj/item/hivebot_kit/attack_robot(mob/user)
	if(istype(user, /mob/living/silicon/robot/hivebot))
		unpack(user)
	else
		attack_self(user)

/obj/item/hivebot_kit/attack_self(mob/user)
	to_chat(user, SPAN_WARNING("You can't work out how \the [src] goes together."))

// Returns TRUE if the hivebot can unpack us here, otherwise tells them why not.
/obj/item/hivebot_kit/proc/can_unpack(mob/living/silicon/robot/hivebot/hivebot)
	if(isnull(blueprint) || isnull(hivebot.hivebot_hive))
		return FALSE
	if(!Adjacent(hivebot))
		to_chat(hivebot, SPAN_WARNING("You need to be next to \the [src] to unpack it."))
		return FALSE
	if(!isopenturf(loc) || isspace(loc) || is_blocked_turf(loc))
		to_chat(hivebot, SPAN_WARNING("There isn't enough room to unpack \the [src] here."))
		return FALSE
	if(blueprint.needs_cable)
		var/obj/structure/cable/cable = locate() in loc
		if(isnull(cable) || cable.is_under_floor())
			to_chat(hivebot, SPAN_WARNING("\The [src] has to be unpacked on top of an exposed cable."))
			return FALSE
	if(!hivebot.hivebot_hive.can_have_more(blueprint))
		to_chat(hivebot, SPAN_WARNING("Your hive can't have any more of these."))
		return FALSE
	return TRUE

/obj/item/hivebot_kit/proc/unpack(mob/living/silicon/robot/hivebot/hivebot)
	if(!can_unpack(hivebot))
		return
	hivebot.visible_message(
		SPAN_NOTICE("[hivebot] starts to unpack \the [src]."),
		SPAN_NOTICE("You start to unpack \the [src].")
	)
	if(!do_after(hivebot, hivebot.start_work(blueprint.unpack_time), src) || GC_DESTROYED(src) || !can_unpack(hivebot))
		return

	var/obj/machinery/hivebot/structure = new blueprint.structure_type(loc)
	if(has_parts)
		structure.take_parts_from(src)
	hivebot.hivebot_hive.add_structure(structure)
	if(!has_parts)
		hivebot.hivebot_hive.structures_built++
	transfer_fingerprints_to(structure)
	hivebot.visible_message(
		SPAN_NOTICE("[hivebot] finishes unpacking \the [structure]."),
		SPAN_NOTICE("You finish unpacking \the [structure].")
	)
	qdel(src)

/*
 * Kit Carrier
 *
 * Strong hivebots can carry one kit with this, while others have to drag them.
 */
/obj/item/hivebot_kit_carrier
	name = "kit carrier"
	desc = "A pair of heavy clamps, sized to hold a hivebot kit."
	icon = 'icons/obj/items/devices/device.dmi'
	icon_state = "gripper"

	var/obj/item/hivebot_kit/carried = null

/obj/item/hivebot_kit_carrier/Destroy()
	drop_kit()
	return ..()

// Lets go of the kit wherever we are, such as when our hivebot is destroyed.
/obj/item/hivebot_kit_carrier/proc/drop_kit()
	carried?.forceMove(GET_TURF(src))
	carried = null

/obj/item/hivebot_kit_carrier/get_examine_text(mob/user, distance)
	. = ..()
	if(isnotnull(carried))
		. += SPAN_INFO("It's holding \a [carried].")

/obj/item/hivebot_kit_carrier/attack_self(mob/user)
	put_down(GET_TURF(user), user)

/obj/item/hivebot_kit_carrier/afterattack(atom/target, mob/user, proximity)
	if(!proximity)
		return
	if(isnotnull(carried))
		put_down(GET_TURF(target), user)
	else if(istype(target, /obj/item/hivebot_kit) && isturf(target.loc))
		pick_up(target, user)

/obj/item/hivebot_kit_carrier/proc/pick_up(obj/item/hivebot_kit/kit, mob/user)
	if(user.pulling == kit)
		user.stop_pulling()
	kit.forceMove(src)
	carried = kit
	user.visible_message(
		SPAN_NOTICE("[user] lifts \the [kit]."),
		SPAN_NOTICE("You lift \the [kit].")
	)

/obj/item/hivebot_kit_carrier/proc/put_down(turf/turf, mob/user)
	if(isnull(carried))
		to_chat(user, SPAN_WARNING("You aren't carrying anything."))
		return
	var/blocked = !isopenturf(turf) || turf.density
	for(var/obj/thing in turf) // People and hivebots don't get in the way, as it can go down under them.
		if(thing.density)
			blocked = TRUE
			break
	if(blocked)
		to_chat(user, SPAN_WARNING("There isn't enough room to put \the [carried] down there."))
		return
	carried.forceMove(turf)
	user.visible_message(
		SPAN_NOTICE("[user] puts \the [carried] down."),
		SPAN_NOTICE("You put \the [carried] down.")
	)
	carried = null