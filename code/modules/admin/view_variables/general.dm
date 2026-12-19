/*
 * General Actions
 */
/decl/vv_action/mark_object
	name = "Mark Object"
	section = VV_SECTION_GENERAL
	href_key = "mark_object"
	target_types = list(/datum)
	refreshes = TRUE

/decl/vv_action/mark_object/execute(client/user, datum/target, list/href_list)
	user.holder.marked_datum = target
	return TRUE

/decl/vv_action/player_panel
	name = "Show player panel"
	section = VV_SECTION_GENERAL
	href_key = "mob_player_panel"
	refreshes = TRUE

/decl/vv_action/player_panel/execute(client/user, mob/target, list/href_list)
	user.holder.show_player_panel(target)
	return TRUE

/*
 * Links
 *
 * These are in the window itself instead of the dropdown menu.
 */
/decl/vv_action/edit_variable
	href_key = "datumedit"
	required_rights = R_VAREDIT
	target_types = list(/client, /datum)

/decl/vv_action/edit_variable/execute(client/user, datum/target, list/href_list)
	user.modify_variables(target, href_list["varnameedit"], 1)
	return TRUE

/decl/vv_action/change_variable
	href_key = "datumchange"
	required_rights = R_VAREDIT
	target_types = list(/client, /datum)

/decl/vv_action/change_variable/execute(client/user, datum/target, list/href_list)
	user.modify_variables(target, href_list["varnamechange"], 0)
	return TRUE

/decl/vv_action/mass_edit_variable
	href_key = "datummass"
	required_rights = R_VAREDIT
	target_types = list(/atom)

/decl/vv_action/mass_edit_variable/execute(client/user, atom/target, list/href_list)
	user.cmd_mass_modify_object_variables(target, href_list["varnamemass"])
	return TRUE

//~CARN: for renaming mobs (updates their name, real_name, mind.name, their ID/PDA and datacore records).
/decl/vv_action/rename
	href_key = "rename"
	required_rights = R_VAREDIT
	refreshes = TRUE

/decl/vv_action/rename/execute(client/user, mob/target, list/href_list)
	var/new_name = copytext(sanitize(input(user, "What would you like to name this mob?", "Input a name", target.real_name) as text | null), 1, MAX_NAME_LEN)
	if(!new_name || GC_DESTROYED(target))
		return FALSE

	message_admins("Admin [key_name_admin(user)] renamed [key_name_admin(target)] to [new_name].")
	target.fully_replace_character_name(target.real_name, new_name)
	return TRUE

/decl/vv_action/rotate
	href_key = "rotatedatum"
	target_types = list(/atom)
	refreshes = TRUE

/decl/vv_action/rotate/execute(client/user, atom/target, list/href_list)
	switch(href_list["rotatedir"])
		if("right")
			target.set_dir(turn(target.dir, -45))
		if("left")
			target.set_dir(turn(target.dir, 45))
	return TRUE

/decl/vv_action/adjust_damage
	href_key = "mobToDamage"
	required_rights = R_DEBUG | R_ADMIN | R_FUN
	target_types = list(/mob/living)
	refreshes = TRUE

/decl/vv_action/adjust_damage/execute(client/user, mob/living/target, list/href_list)
	var/damage_type = href_list["adjustDamage"]
	var/amount = input(user, "Deal how much damage to mob? (Negative values here heal)", "Adjust [damage_type]loss", 0) as num

	if(GC_DESTROYED(target))
		to_chat(user, "Mob doesn't exist anymore.")
		return FALSE

	switch(damage_type)
		if("brute")
			target.adjustBruteLoss(amount)
		if("fire")
			target.adjustFireLoss(amount)
		if("toxin")
			target.adjustToxLoss(amount)
		if("oxygen")
			target.adjustOxyLoss(amount)
		if("brain")
			target.adjustBrainLoss(amount)
		if("clone")
			target.adjustCloneLoss(amount)
		else
			to_chat(user, "You caused an error. DEBUG: Text:[damage_type] Mob:[target]")
			return FALSE

	if(amount == 0)
		return FALSE
	log_admin("[key_name(user)] dealt [amount] amount of [damage_type] damage to [target] ")
	message_admins(SPAN_INFO("[key_name(user)] dealt [amount] amount of [damage_type] damage to [target] "))
	return TRUE