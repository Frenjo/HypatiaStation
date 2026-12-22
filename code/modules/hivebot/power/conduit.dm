/*
 * Hivebot Conduit
 *
 * Connects a hive's structures to its generator. Pieces connect to anything next to them by themselves. Like the station's cables,
 * cutting one while it's live can give somebody a shock.
 */
#define CONDUIT_PER_SHEET 5

/obj/structure/hivebot_conduit
	name = "hivebot conduit"
	desc = "A thick bundle of cables. The connectors don't match anything that the station uses."
	icon = 'icons/obj/power_cond_hivebot.dmi'
	icon_state = "conduit-0-off"
	layer = 2.39 // The same as the station's heavy cables.
	anchored = TRUE

/obj/structure/hivebot_conduit/New()
	. = ..()
	var/datum/component/hivebot_node/node = add_component(/datum/component/hivebot_node/conduit)
	node.connect()

/datum/component/hivebot_node/conduit/on_update(had_power)
	var/obj/structure/hivebot_conduit/conduit = parent_datum
	conduit.icon_state = "conduit-[directions][has_power ? "" : "-off"]"

/obj/structure/hivebot_conduit/get_examine_text(mob/user)
	. = ..()
	GET_COMPONENT(node, /datum/component/hivebot_node)
	. += SPAN_INFO(node.has_power ? "It's humming quietly." : "It doesn't have any power.")

/obj/structure/hivebot_conduit/attack_tool(obj/item/tool, mob/user)
	if(iswirecutter(tool))
		if(try_shock(user))
			return TRUE
		var/decl/tool/wirecutters/wirecutters = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(wirecutters.do_job(tool, user, src, message = SPAN_NOTICE("You cut \the [src]."), others_message = SPAN_WARNING("[user] cuts \the [src].")))
			qdel(src)
		return TRUE
	return ..()

// Might shock somebody who's touching us. Returns TRUE if it does.
/obj/structure/hivebot_conduit/proc/try_shock(mob/user)
	GET_COMPONENT(node, /datum/component/hivebot_node)
	if(!iscarbon(user) || !node.is_connected() || prob(50))
		return FALSE
	if(!electrocute_mob(user, node.powernet, src))
		return FALSE
	make_sparks(5, TRUE, src)
	return TRUE

/obj/structure/hivebot_conduit/ex_act(severity)
	if(severity < 3 || prob(50))
		qdel(src)

/obj/structure/hivebot_conduit/blob_act()
	qdel(src)

/*
 * Conduit Layer
 *
 * Every hivebot has one of these. It's filled with steel from the mainframe or silo.
 */
/obj/item/hivebot_conduit_layer
	name = "conduit layer"
	desc = "Lays conduit on the floor, or picks it back up. Use it on your mainframe or silo to fill it."
	icon = 'icons/obj/power.dmi'
	icon_state = "coil"
	color = "#8e8e00"
	item_flags = ITEM_FLAG_NO_BLUDGEON

	var/amount = 0
	var/max_amount = 50

/obj/item/hivebot_conduit_layer/get_examine_text(mob/user)
	. = ..()
	. += SPAN_INFO("It has [amount] piece\s of conduit left.")

/obj/item/hivebot_conduit_layer/attack_self(mob/user)
	to_chat(user, SPAN_INFO("\The [src] has [amount] piece\s of conduit left."))

/obj/item/hivebot_conduit_layer/afterattack(atom/target, mob/living/user, proximity_flag, click_parameters)
	if(!proximity_flag)
		return
	var/datum/hivebot_hive/hivebot_hive = user.get_hivebot_hive()
	if(isnull(hivebot_hive))
		return

	if(hivebot_hive.is_material_store(target))
		fill(target, user, hivebot_hive)
	else if(istype(target, /obj/structure/hivebot_conduit))
		if(amount >= max_amount)
			to_chat(user, SPAN_WARNING("\The [src] is full."))
			return
		amount++
		to_chat(user, SPAN_INFO("You pick up \the [target]."))
		qdel(target)
	else if(isturf(target))
		lay(target, user)

/obj/item/hivebot_conduit_layer/proc/fill(atom/movable/store, mob/user, datum/hivebot_hive/hivebot_hive)
	var/sheets = floor((max_amount - amount) / CONDUIT_PER_SHEET)
	if(!sheets)
		to_chat(user, SPAN_WARNING("\The [src] is full."))
		return
	sheets = hivebot_hive.take_steel(store, user, sheets)
	if(!sheets)
		return
	amount += sheets * CONDUIT_PER_SHEET
	to_chat(user, SPAN_INFO("You fill \the [src] using [sheets] steel. It has [amount] piece\s of conduit."))

/obj/item/hivebot_conduit_layer/proc/lay(turf/open/place, mob/user)
	if(!istype(place) || isspace(place))
		return
	if(!amount)
		to_chat(user, SPAN_WARNING("\The [src] is empty. Use it on your mainframe or silo to fill it."))
		return
	for_no_type_check(var/atom/movable/thing, place)
		if(isnotnull(thing.get_component(/datum/component/hivebot_node)))
			to_chat(user, SPAN_WARNING("There's already \a [thing] there."))
			return
	amount--
	new /obj/structure/hivebot_conduit(place)
	playsound(place, 'sound/items/Deconstruct.ogg', 25, 1)

#undef CONDUIT_PER_SHEET