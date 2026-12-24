/*
 * Hivebot Silo
 *
 * Stores most of a hive's materials, and smelts its ore. Anybody can put sheets in, or take them out by hand.
 * Without any power it only holds sheets.
 */
/decl/hivebot_blueprint/silo
	structure_type = /obj/machinery/hivebot/silo
	description = "Smelts our ore and stores our materials. We can build from them while this has power."

	kit_cost = alist(/decl/material/steel = 15 MATERIAL_SHEETS, /decl/material/glass = 5 MATERIAL_SHEETS)

/obj/machinery/hivebot/silo
	name = "hivebot silo"
	desc = "A large tank full of neatly stacked sheets of metal."
	icon_state = "hivebot_silo"

	part_types = list(/obj/item/stock_part/matter_bin, /obj/item/stock_part/micro_laser)

	var/ore_yield = 1 // How many sheets we get from each piece of ore.

/obj/machinery/hivebot/silo/setup()
	. = ..()
	add_component(/datum/component/material_container, /datum/hivebot_hive::accepted_materials)

/obj/machinery/hivebot/silo/refresh_parts()
	. = ..()
	ore_yield = 0.9 + get_part_rating(/obj/item/stock_part/micro_laser) * 0.1
	GET_COMPONENT(container, /datum/component/material_container)
	container.set_max_capacity(100 * get_part_rating(/obj/item/stock_part/matter_bin) MATERIAL_SHEETS)
	container.eject_excess()

/obj/machinery/hivebot/silo/update_icon()
	icon_state = is_working() ? "hivebot_silo" : "hivebot_silo-off"

/obj/machinery/hivebot/silo/get_examine_text(mob/user)
	. = ..()
	GET_COMPONENT(container, /datum/component/material_container)
	var/list/descriptions = list()
	for_no_type_check_assoc(var/decl/material/material_type, amount, container.get_all_materials())
		if(amount)
			descriptions += get_material_text(material_type, amount)
	. += SPAN_INFO("It contains [english_list(descriptions, "nothing")].")

/obj/machinery/hivebot/silo/get_ui_data(mob/living/silicon/hivebot_mainframe/mainframe)
	. = ..()
	.["holds_materials"] = TRUE

/obj/machinery/hivebot/silo/get_part_effect(part_type, rating)
	switch(part_type)
		if(/obj/item/stock_part/matter_bin)
			return "Holds [100 * rating] of each material"
		if(/obj/item/stock_part/micro_laser)
			return rating > 1 ? "Ore gives [round((ore_yield - 1) * 100, 1)]% more" : "Ore gives the usual amount"

/obj/machinery/hivebot/silo/attack_by(obj/item/I, mob/user)
	if(user.a_intent != INTENT_HARM && hivebot_hive?.insert_materials(I, user, src, is_working(), ore_yield))
		add_fingerprint(user)
		return TRUE
	return ..()

/obj/machinery/hivebot/silo/attack_hand(mob/user)
	. = ..()
	if(.)
		return
	take_sheets(user)

// Lets anybody next to us take some sheets out.
/obj/machinery/hivebot/silo/proc/take_sheets(mob/user)
	if(!can_operate_by_hand(user))
		to_chat(user, SPAN_WARNING("You need to be next to \the [src] to take anything out."))
		return

	GET_COMPONENT(container, /datum/component/material_container)
	var/list/choices = list()
	for_no_type_check_assoc(var/decl/material/material_type, amount, container.get_all_materials())
		var/sheets = floor(amount / material_type::per_unit)
		if(sheets)
			choices["[material_type::name] ([sheets])"] = material_type
	if(!length(choices))
		to_chat(user, SPAN_WARNING("\The [src] is empty."))
		return

	var/choice = input(user, "What do you want to take out?", name) as null | anything in choices
	if(isnull(choice))
		return
	var/sheets = input(user, "How many sheets do you want to take out?", name, 10) as null | num
	if(isnull(sheets) || GC_DESTROYED(src) || !can_operate_by_hand(user))
		return
	var/decl/material/material_type = choices[choice]
	var/taken = container.eject_sheets(material_type, clamp(round(sheets), 0, /obj/item/stack/sheet::max_amount))
	if(!taken)
		return

	var/description = "[taken] [lowertext(material_type::name)]"
	user.visible_message(
		SPAN_INFO("[user] takes some materials out of \the [src]."),
		SPAN_INFO("You take [description] out of \the [src].")
	)
	hivebot_hive?.report_outsider(user, SPAN_WARNING("[user] has taken [description] out of your [name]."))

/obj/machinery/hivebot/silo/on_destroyed()
	. = ..()
	drop_half_materials(src)

/obj/machinery/hivebot/silo/pack_up()
	GET_COMPONENT(container, /datum/component/material_container)
	container.eject_all_sheets()
	. = ..()