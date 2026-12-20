/*
 * Mainframe Materials
 */
/mob/living/silicon/hive_mainframe/proc/create_material_store()
	var/datum/component/material_container/container = add_component(/datum/component/material_container, hive.accepted_materials)
	container.set_max_capacity(30 MATERIAL_SHEETS)
	container.add_amount(/decl/material/steel, 20 MATERIAL_SHEETS) // Enough for a generator.
	container.add_amount(/decl/material/glass, 10 MATERIAL_SHEETS)

/mob/living/silicon/hive_mainframe/attack_by(obj/item/I, mob/user)
	if(stat != DEAD && user.a_intent != INTENT_HARM && hive.insert_materials(I, user, src))
		add_fingerprint(user)
		return TRUE
	return ..()

/mob/living/silicon/hive_mainframe/proc/show_materials()
	var/list/datum/component/material_container/containers = hive.get_material_containers()
	for_no_type_check(var/decl/material/material_type, hive.accepted_materials)
		stat(material_type::name, "[floor(hive.get_material_amount(material_type, containers) / material_type::per_unit)] sheets")

// TODO: Replace these two with the mainframe's window.
/mob/living/silicon/hive_mainframe/verb/make_kit()
	set category = PANEL_SILICON_COMMANDS
	set name = "Make Kit"
	set desc = "Make a kit for a hivebot to unpack."

	if(stat != CONSCIOUS)
		return
	var/list/choices = list()
	for(var/obj/machinery/hive/structure_type as anything in subtypesof(/obj/machinery/hive))
		var/list/costs = list()
		for_no_type_check_assoc(var/decl/material/material_type, amount, hive.get_kit_cost(structure_type))
			costs += get_material_text(material_type, amount)
		choices["[structure_type::name] ([english_list(costs)])"] = structure_type
	var/choice = input(src, "Which kit do you want to make?", "Make Kit") as null | anything in choices
	if(isnull(choice) || stat != CONSCIOUS)
		return

	var/obj/machinery/hive/structure_type = choices[choice]
	if(!hive.can_have_more(structure_type))
		to_chat(src, SPAN_WARNING("Your hive can't have any more of these."))
	else if(isnull(hive.make_kit(structure_type)))
		to_chat(src, SPAN_WARNING("You don't have enough materials."))

/mob/living/silicon/hive_mainframe/verb/drop_materials()
	set category = PANEL_SILICON_COMMANDS
	set name = "Drop Materials"
	set desc = "Drop some of your materials for somebody to pick up."

	if(stat != CONSCIOUS)
		return
	var/list/choices = list()
	for_no_type_check(var/decl/material/material_type, hive.accepted_materials)
		choices[material_type::name] = material_type
	var/choice = input(src, "What do you want to drop?", "Drop Materials") as null | anything in choices
	if(isnull(choice))
		return
	var/sheets = input(src, "How many sheets do you want to drop?", "Drop Materials", 10) as null | num
	if(isnull(sheets) || stat != CONSCIOUS)
		return
	var/dropped = hive.drop_materials(choices[choice], clamp(round(sheets), 0, /obj/item/stack/sheet::max_amount))
	to_chat(src, dropped ? SPAN_INFO("You drop [dropped] [lowertext(choice)].") : SPAN_WARNING("You don't have any [lowertext(choice)]."))