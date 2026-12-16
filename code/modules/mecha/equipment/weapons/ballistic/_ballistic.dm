/obj/item/mecha_equipment/weapon/ballistic
	name = "general ballistic weapon"

	var/projectile_energy_cost
	var/can_rearm = TRUE // Whether the pilot can make more ammunition using the exosuit's power cell.

/obj/item/mecha_equipment/weapon/ballistic/get_ui_status()
	return "[projectiles]"

/obj/item/mecha_equipment/weapon/ballistic/get_ui_rows()
	. = ..()
	var/list/buttons = list()
	if(can_rearm)
		var/alist/rearm_button = get_ui_button("Rearm", alist("rearm" = 1))
		if(projectiles >= initial(projectiles))
			rearm_button["status"] = "disabled"
		buttons += list(rearm_button)
	. += get_ui_row("Ammunition", "[projectiles] / [initial(projectiles)]", buttons)

/obj/item/mecha_equipment/weapon/ballistic/proc/rearm()
	if(!can_rearm)
		return
	if(projectiles < initial(projectiles))
		var/projectiles_to_add = initial(projectiles) - projectiles
		while(chassis.get_charge() >= projectile_energy_cost && projectiles_to_add)
			projectiles++
			projectiles_to_add--
			chassis.use_power(projectile_energy_cost)
	log_message("Rearmed [name].")

/obj/item/mecha_equipment/weapon/ballistic/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(topic.has("rearm"))
		rearm()