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