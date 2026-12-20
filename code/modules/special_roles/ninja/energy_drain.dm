/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<SPACE NINJA ENERGY DRAIN>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
Draining energy and downloading research with the gloves.
*/

//=======//POWER//=======//

/*
 * drain_ninja_charge()
 *
 * Called by /obj/item/clothing/gloves/ninja/proc/drain_power() once a second.
 * Takes up to the provided amount of charge and returns how much was taken.
 */
/atom/proc/drain_ninja_charge(amount)
	return 0

/*
 * drain_power()
 *
 * Keeps on draining something until it's empty, the suit is full or the ninja stops.
 * The multiplier changes how much is drained and silent leaves out the noise.
 */
/obj/item/clothing/gloves/ninja/proc/drain_power(atom/source, mob/living/carbon/human/ninja, obj/item/clothing/suit/space/ninja/suit, multiplier = 1, silent = FALSE)
	source.add_fingerprint(ninja)
	draining = TRUE
	to_chat(ninja, SPAN_INFO("Now charging battery..."))

	var/total_drained = 0
	var/ran_dry = FALSE
	while(suit.cell.charge < suit.cell.maxcharge)
		if(!do_after(ninja, 1 SECOND, source) || !interaction || GC_DESTROYED(suit) || GC_DESTROYED(source))
			break
		var/amount = min(round(rand(min_drain, max_drain) * multiplier), suit.cell.maxcharge - suit.cell.charge)
		var/drained = source.drain_ninja_charge(amount)
		if(drained <= 0)
			ran_dry = TRUE
			break
		suit.cell.charge = min(suit.cell.charge + drained, suit.cell.maxcharge)
		total_drained += drained
		make_sparks(5, FALSE, source.loc)
		if(!silent)
			playsound(source.loc, "sparks", 50, 1)

	draining = FALSE
	if(GC_DESTROYED(source))
		return
	if(ran_dry && !total_drained)
		to_chat(ninja, SPAN_WARNING("\The [source] has run dry of power. You must find another source."))
	else
		to_chat(ninja, SPAN_INFO("Gained <B>[total_drained]</B> energy from \the [source]."))

// Takes all of a cell's charge at once and ruins it.
/obj/item/clothing/gloves/ninja/proc/drain_cell(obj/item/cell/source, mob/living/carbon/human/ninja, obj/item/clothing/suit/space/ninja/suit)
	if(source.charge <= 0)
		to_chat(ninja, SPAN_WARNING("This cell is empty and of no use."))
		return

	draining = TRUE
	to_chat(ninja, SPAN_INFO("Now charging battery..."))
	var/finished = do_after(ninja, 3 SECONDS)
	draining = FALSE
	if(!finished || !interaction || GC_DESTROYED(suit) || GC_DESTROYED(source))
		to_chat(ninja, SPAN_WARNING("Procedure interrupted. Protocol terminated."))
		return

	to_chat(ninja, SPAN_INFO("Gained <B>[source.charge]</B> energy from the cell."))
	suit.cell.charge = min(suit.cell.charge + source.charge, suit.cell.maxcharge)
	source.charge = 0
	source.corrupt()
	source.updateicon()

//=======//RESEARCH//=======//

// Copies every tech level that's higher than what the suit already has, one at a time.
/obj/item/clothing/gloves/ninja/proc/download_research(atom/source, datum/research/files, mob/living/carbon/human/ninja, obj/item/clothing/suit/space/ninja/suit)
	source.add_fingerprint(ninja)
	draining = TRUE
	to_chat(ninja, SPAN_INFO("Hacking \the [source]..."))
	var/turf/location = GET_TURF(ninja)
	for_no_type_check(var/mob/living/silicon/ai/ai, GLOBL.ai_list)
		to_chat(ai.get_active_body(), SPAN_DANGER("Network Alert: Hacking attempt detected[isnotnull(location) ? " in [location]" : ". Unable to pinpoint location"]."))

	for_no_type_check(var/decl/tech/tech, GET_DECL_SUBTYPE_INSTANCES(/decl/tech))
		to_chat(ninja, SPAN_INFO("Checking \the [tech.name] database."))
		if(!do_after(ninja, suit.suit_action_delay, source) || !interaction || GC_DESTROYED(suit) || GC_DESTROYED(source))
			break
		if(files.tech_levels[tech.type] > suit.stored_research[tech.type])
			suit.stored_research[tech.type] = files.tech_levels[tech.type]
			to_chat(ninja, SPAN_INFO("Database: <b>UPDATED</b>."))

	draining = FALSE
	to_chat(ninja, SPAN_INFO("Data analysed. Process finished."))