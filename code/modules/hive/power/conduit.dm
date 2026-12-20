/*
 * Hive Conduit
 *
 * Connects a hive's structures to its generator. Pieces connect to anything next to them by themselves. Like the station's cables,
 * cutting one while it's live can give somebody a shock.
 */
#define CONDUIT_PER_SHEET 5

/obj/structure/hive_conduit
	name = "hive conduit"
	desc = "A thick bundle of cables. The connectors don't match anything that the station uses."
	icon = 'icons/obj/power_cond_hive.dmi'
	icon_state = "conduit-0-off"
	layer = 2.39 // The same as the station's heavy cables.
	anchored = TRUE

/obj/structure/hive_conduit/New()
	. = ..()
	var/datum/component/hive_node/node = add_component(/datum/component/hive_node/conduit)
	node.connect()

/datum/component/hive_node/conduit/on_update(had_power)
	var/obj/structure/hive_conduit/conduit = parent_datum
	conduit.icon_state = "conduit-[directions][has_power ? "" : "-off"]"

/obj/structure/hive_conduit/get_examine_text(mob/user)
	. = ..()
	GET_COMPONENT(node, /datum/component/hive_node)
	. += SPAN_INFO(node.has_power ? "It's humming quietly." : "It doesn't have any power.")

/obj/structure/hive_conduit/attack_tool(obj/item/tool, mob/user)
	if(iswirecutter(tool))
		if(try_shock(user))
			return TRUE
		user.visible_message(
			SPAN_WARNING("[user] cuts \the [src]."),
			SPAN_NOTICE("You cut \the [src].")
		)
		playsound(src, 'sound/items/Wirecutter.ogg', 50, 1)
		qdel(src)
		return TRUE
	return ..()

// Might shock somebody who's touching us. Returns TRUE if it does.
/obj/structure/hive_conduit/proc/try_shock(mob/user)
	GET_COMPONENT(node, /datum/component/hive_node)
	if(!iscarbon(user) || !node.is_connected() || prob(50))
		return FALSE
	if(!electrocute_mob(user, node.powernet, src))
		return FALSE
	make_sparks(5, TRUE, src)
	return TRUE

/obj/structure/hive_conduit/ex_act(severity)
	if(severity < 3 || prob(50))
		qdel(src)

/obj/structure/hive_conduit/blob_act()
	qdel(src)

/*
 * Conduit Layer
 *
 * Every hivebot has one of these. It's filled with steel from the mainframe or silo.
 */
/obj/item/hive_conduit_layer
	name = "conduit layer"
	desc = "Lays conduit on the floor, or picks it back up. Use it on your mainframe or silo to fill it."
	icon = 'icons/obj/power.dmi'
	icon_state = "coil"
	color = "#8e8e00"
	item_flags = ITEM_FLAG_NO_BLUDGEON

	var/amount = 0
	var/max_amount = 50

/obj/item/hive_conduit_layer/get_examine_text(mob/user)
	. = ..()
	. += SPAN_INFO("It has [amount] piece\s of conduit left.")

/obj/item/hive_conduit_layer/attack_self(mob/user)
	to_chat(user, SPAN_INFO("\The [src] has [amount] piece\s of conduit left."))

/obj/item/hive_conduit_layer/afterattack(atom/target, mob/living/user, proximity_flag, click_parameters)
	if(!proximity_flag)
		return
	var/datum/hive/hive = user.get_hive()
	if(isnull(hive))
		return

	if(target == hive.mainframe || istype(target, /obj/machinery/hive/silo))
		fill(target, user, hive)
	else if(istype(target, /obj/structure/hive_conduit))
		if(amount >= max_amount)
			to_chat(user, SPAN_WARNING("\The [src] is full."))
			return
		amount++
		to_chat(user, SPAN_INFO("You pick up \the [target]."))
		qdel(target)
	else if(isturf(target))
		lay(target, user)

/obj/item/hive_conduit_layer/proc/fill(atom/movable/store, mob/user, datum/hive/hive)
	if(store != hive.mainframe && store != hive.get_working_silo())
		to_chat(user, SPAN_WARNING("\The [store] isn't working."))
		return
	var/sheets = floor((max_amount - amount) / CONDUIT_PER_SHEET)
	if(!sheets)
		to_chat(user, SPAN_WARNING("\The [src] is full."))
		return
	sheets = min(sheets, floor(hive.get_material_amount(/decl/material/steel) / (1 MATERIAL_SHEET)))
	if(!sheets)
		to_chat(user, SPAN_WARNING("Your hive doesn't have any steel."))
		return
	hive.use_materials(alist(/decl/material/steel = sheets MATERIAL_SHEETS))
	amount += sheets * CONDUIT_PER_SHEET
	to_chat(user, SPAN_INFO("You fill \the [src] using [sheets] steel. It has [amount] piece\s of conduit."))

/obj/item/hive_conduit_layer/proc/lay(turf/open/place, mob/user)
	if(!istype(place) || isspace(place))
		return
	if(!amount)
		to_chat(user, SPAN_WARNING("\The [src] is empty. Use it on your mainframe or silo to fill it."))
		return
	for_no_type_check(var/atom/movable/thing, place)
		if(isnotnull(thing.get_component(/datum/component/hive_node)))
			to_chat(user, SPAN_WARNING("There's already \a [thing] there."))
			return
	amount--
	new /obj/structure/hive_conduit(place)
	playsound(place, 'sound/items/Deconstruct.ogg', 25, 1)

#undef CONDUIT_PER_SHEET