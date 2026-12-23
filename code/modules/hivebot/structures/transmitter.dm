/*
 * Hivebot Power Transmitter
 *
 * Joins up with every other transmitter that its hive has, as if there was conduit between them, so that two bases can share their power.
 * Those on another level have to be somewhere that the mainframe can reach, which usually needs a relay.
 * This works without any power of its own, as otherwise a base that ran out could never be started again.
 */
#define TRANSMITTER_SOUND_INTERVAL (10 SECONDS)

/decl/hivebot_blueprint/transmitter
	structure_type = /obj/machinery/hivebot/transmitter
	description = "Shares power with our other transmitters, without any conduit. We need one at each end, and a relay if they're on different levels."

	kit_cost = alist(/decl/material/steel = 20 MATERIAL_SHEETS, /decl/material/glass = 5 MATERIAL_SHEETS, /decl/material/gold = 5 MATERIAL_SHEETS)
	unpack_time = 30 SECONDS
	required_system = /decl/hivebot_system/expansion

/obj/machinery/hivebot/transmitter
	name = "hivebot power transmitter"
	desc = "A tall coil on a heavy base. Power goes in, but where does it go?"
	icon_state = "hivebot_transmitter"

	max_health = 75
	health = 75
	part_types = list(/obj/item/stock_part/capacitor)
	cell_type = null
	node_type = /datum/component/hivebot_node/structure/transmitter

	var/list/obj/machinery/hivebot/transmitter/partners = list() // Every other transmitter that we're linked to.
	var/next_sound = 0

/obj/machinery/hivebot/transmitter/Destroy()
	var/datum/hivebot_hive/old_hivebot_hive = hivebot_hive
	. = ..() // Our node needs to know who our partners are for this.
	partners.Cut()
	old_hivebot_hive?.update_transmitters()

/obj/machinery/hivebot/transmitter/refresh_parts()
	. = ..()
	var/static/list/use_by_rating = list(2 KILOWATTS, 1.5 KILOWATTS, 1 KILOWATTS, 0.5 KILOWATTS)
	power_use = get_value_by_rating(/obj/item/stock_part/capacitor, use_by_rating)
	update_demand()

/obj/machinery/hivebot/transmitter/process()
	hivebot_hive?.update_transmitters()
	..()
	if(is_transmitting() && world.time >= next_sound)
		next_sound = world.time + TRANSMITTER_SOUND_INTERVAL
		playsound(src, 'sound/effects/sparks/sparks1.ogg', 25, 1)

/obj/machinery/hivebot/transmitter/is_working()
	return !(stat & (BROKEN | EMPED)) && length(partners)

/obj/machinery/hivebot/transmitter/needs_power()
	return is_working()

// Returns TRUE if there's any power for us to share.
/obj/machinery/hivebot/transmitter/proc/is_transmitting()
	return is_working() && power_node.is_connected()

/obj/machinery/hivebot/transmitter/update_icon()
	icon_state = is_transmitting() ? "hivebot_transmitter" : "hivebot_transmitter-off"

/obj/machinery/hivebot/transmitter/get_power_text()
	return is_transmitting() ? SPAN_WARNING("The air around it is crackling with power.") : SPAN_INFO("It isn't doing anything.")

/obj/machinery/hivebot/transmitter/get_part_effect(part_type, rating)
	return "Uses [get_kilowatt_text(power_use)] while it's linked"

/obj/machinery/hivebot/transmitter/get_ui_status()
	if(stat & (BROKEN | EMPED))
		return "Not Working"
	if(length(partners))
		return power_node.is_connected() ? "Linked" : "No Power"
	return hivebot_hive.count_structures(type) > 1 ? "Out of Range" : "Needs Another Transmitter"

/obj/machinery/hivebot/transmitter/get_ui_data(mob/living/silicon/hivebot_mainframe/mainframe)
	. = ..()
	var/list/partner_names = list()
	for_no_type_check(var/obj/machinery/hivebot/transmitter/partner, partners)
		partner_names.Add(partner.get_label())
	.["linked_to"] = length(partner_names) ? jointext(partner_names, ", ") : "Nothing"

/*
 * Linking
 */
// Returns TRUE if nothing's stopping two of our hive's transmitters from sharing power.
/obj/machinery/hivebot/transmitter/proc/can_link_to(obj/machinery/hivebot/transmitter/other)
	if((stat | other.stat) & (BROKEN | EMPED))
		return FALSE
	if(!isturf(loc) || !isturf(other.loc))
		return FALSE
	if(z == other.z)
		return TRUE
	return isnotnull(hivebot_hive.mainframe) && hivebot_hive.is_in_range(src) && hivebot_hive.is_in_range(other)

// Works out which of our transmitters can reach each other. They all change together, as a link has to go both ways.
/datum/hivebot_hive/proc/update_transmitters()
	var/list/obj/machinery/hivebot/transmitter/transmitters = list()
	for(var/obj/machinery/hivebot/transmitter/transmitter in structures)
		transmitters.Add(transmitter)

	var/list/obj/machinery/hivebot/transmitter/changed = list()
	var/list/gained_names = list()
	var/list/lost_names = list()
	for_no_type_check(var/obj/machinery/hivebot/transmitter/transmitter, transmitters)
		var/list/obj/machinery/hivebot/transmitter/new_partners = list()
		for_no_type_check(var/obj/machinery/hivebot/transmitter/other, transmitters)
			if(other != transmitter && transmitter.can_link_to(other))
				new_partners.Add(other)
		if(!length(new_partners ^ transmitter.partners))
			continue
		if(!length(transmitter.partners))
			gained_names.Add(lowertext(transmitter.get_label()))
		else if(!length(new_partners))
			lost_names.Add(lowertext(transmitter.get_label()))
		transmitter.partners = new_partners
		changed.Add(transmitter)

	for_no_type_check(var/obj/machinery/hivebot/transmitter/transmitter, changed)
		transmitter.power_node.rebuild_powernet()
		transmitter.update_demand()
		transmitter.update_icon()
	if(length(gained_names))
		tell_player(SPAN_NOTICE("Your [english_list(gained_names)] [length(gained_names) > 1 ? "are" : "is"] now sharing power."))
	if(length(lost_names))
		tell_player(SPAN_WARNING("Your [english_list(lost_names)] [length(lost_names) > 1 ? "have" : "has"] lost [length(lost_names) > 1 ? "their" : "its"] link!"))

// Our partners count as being next to us.
/datum/component/hivebot_node/structure/transmitter/get_neighbours()
	. = ..()
	var/obj/machinery/hivebot/transmitter/transmitter = parent_datum
	for_no_type_check(var/obj/machinery/hivebot/transmitter/partner, transmitter.partners)
		if(isnotnull(partner.power_node?.location))
			. |= partner.power_node

#undef TRANSMITTER_SOUND_INTERVAL
