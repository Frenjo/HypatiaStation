/*
 * Hive Kit
 *
 * A packed structure. People can carry these, while hivebots have to pull them.
 */
/obj/item/hive_kit
	name = "hive kit"
	desc = "A heavy box of unfamiliar parts. There aren't any instructions."
	icon = 'icons/obj/storage/crate.dmi'
	icon_state = "crate"

	w_class = WEIGHT_CLASS_BULKY
	force = 5
	throw_speed = 1
	throw_range = 2

	var/obj/machinery/hive/structure_type = null
	var/has_parts = FALSE // Whether we were packed up from a structure, so its own parts are inside.

/obj/item/hive_kit/New(loc, new_structure_type)
	. = ..()
	if(isnotnull(new_structure_type))
		structure_type = new_structure_type
	if(isnotnull(structure_type))
		name = "[structure_type::name] kit"

/obj/item/hive_kit/attack_robot(mob/user)
	if(istype(user, /mob/living/silicon/robot/hivebot))
		unpack(user)
	else
		attack_self(user)

/obj/item/hive_kit/attack_self(mob/user)
	to_chat(user, SPAN_WARNING("You can't work out how \the [src] goes together."))

// Returns TRUE if the hivebot can unpack us here, otherwise tells them why not.
/obj/item/hive_kit/proc/can_unpack(mob/living/silicon/robot/hivebot/hivebot)
	if(isnull(structure_type) || isnull(hivebot.hive))
		return FALSE
	if(!Adjacent(hivebot))
		to_chat(hivebot, SPAN_WARNING("You need to be next to \the [src] to unpack it."))
		return FALSE
	if(!isopenturf(loc) || isspace(loc) || is_blocked_turf(loc))
		to_chat(hivebot, SPAN_WARNING("There isn't enough room to unpack \the [src] here."))
		return FALSE
	if(structure_type::needs_cable)
		var/obj/structure/cable/cable = locate() in loc
		if(isnull(cable) || cable.is_under_floor())
			to_chat(hivebot, SPAN_WARNING("\The [src] has to be unpacked on top of an exposed cable."))
			return FALSE
	if(!hivebot.hive.can_have_more(structure_type))
		to_chat(hivebot, SPAN_WARNING("Your hive can't have any more of these."))
		return FALSE
	return TRUE

/obj/item/hive_kit/proc/unpack(mob/living/silicon/robot/hivebot/hivebot)
	if(!can_unpack(hivebot))
		return
	hivebot.visible_message(
		SPAN_NOTICE("[hivebot] starts to unpack \the [src]."),
		SPAN_NOTICE("You start to unpack \the [src].")
	)
	if(!do_after(hivebot, structure_type::unpack_time, src) || GC_DESTROYED(src) || !can_unpack(hivebot))
		return

	var/obj/machinery/hive/structure = new structure_type(loc)
	if(has_parts)
		structure.take_parts_from(src)
	hivebot.hive.add_structure(structure)
	if(!has_parts)
		hivebot.hive.structures_built++
	transfer_fingerprints_to(structure)
	hivebot.visible_message(
		SPAN_NOTICE("[hivebot] finishes unpacking \the [structure]."),
		SPAN_NOTICE("You finish unpacking \the [structure].")
	)
	qdel(src)