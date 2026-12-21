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
	if(!do_after(hivebot, blueprint.unpack_time, src) || GC_DESTROYED(src) || !can_unpack(hivebot))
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