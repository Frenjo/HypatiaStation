/*
 * Dangerous Actions
 */
/decl/vv_action/gib
	name = "Gib"
	section = VV_SECTION_DANGEROUS
	href_key = "gib"

/decl/vv_action/gib/execute(client/user, mob/target, list/href_list)
	user.cmd_admin_gib(target)
	return TRUE

/decl/vv_action/delete_all
	name = "Delete all of type"
	section = VV_SECTION_DANGEROUS
	href_key = "delall"
	required_rights = R_DEBUG | R_SERVER
	target_types = list(/obj)

/decl/vv_action/delete_all/execute(client/user, obj/target, list/href_list)
	var/deleted_type = target.type
	var/action_type = alert(user, "Strict type ([deleted_type]) or type and all subtypes?", null, "Strict type", "Type and subtypes", "Cancel")
	if(action_type == "Cancel" || !action_type)
		return FALSE
	if(alert(user, "Are you really sure you want to delete all objects of type [deleted_type]?", null, "Yes", "No") != "Yes")
		return FALSE
	if(alert(user, "Second confirmation required. Delete?", null, "Yes", "No") != "Yes")
		return FALSE

	var/is_strict = action_type == "Strict type"
	var/deleted_count = 0
	for(var/obj/O in GLOBL.movable_atom_list)
		if(is_strict ? O.type == deleted_type : istype(O, deleted_type))
			deleted_count++
			qdel(O)
	if(!deleted_count)
		to_chat(user, "No objects of this type exist.")
		return FALSE

	var/message = "[key_name(user)] deleted all objects of [is_strict ? "type" : "type or subtype of"] [deleted_type] ([deleted_count] objects deleted) "
	log_admin(message)
	message_admins(SPAN_INFO(message))
	return TRUE

/decl/vv_action/explode
	name = "Trigger explosion"
	section = VV_SECTION_DANGEROUS
	href_key = "explode"
	required_rights = R_DEBUG | R_FUN
	target_types = list(/obj, /mob, /turf)
	refreshes = TRUE

/decl/vv_action/explode/execute(client/user, atom/target, list/href_list)
	user.cmd_admin_explosion(target)
	return TRUE

/decl/vv_action/emp
	name = "Trigger EM pulse"
	section = VV_SECTION_DANGEROUS
	href_key = "emp"
	required_rights = R_DEBUG | R_FUN
	target_types = list(/obj, /mob, /turf)
	refreshes = TRUE

/decl/vv_action/emp/execute(client/user, atom/target, list/href_list)
	user.cmd_admin_emp(target)
	return TRUE