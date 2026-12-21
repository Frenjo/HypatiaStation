/*
 * Admin Permissions
 */
/decl/admin_topic/edit_permissions
	href_key = "editrights"

/decl/admin_topic/edit_permissions/execute(mob/user, datum/admins/admin, list/href_list)
	if(!check_rights(R_PERMISSIONS))
		message_admins("[key_name_admin(user)] attempted to edit the admin permissions without sufficient rights.")
		log_admin("[key_name(user)] attempted to edit the admin permissions without sufficient rights.")
		return

	var/adm_ckey

	var/task = href_list["editrights"]
	if(task == "add")
		var/new_ckey = ckey(input(user,"New admin's ckey","Admin ckey", null) as text|null)
		if(!new_ckey)	return
		if(new_ckey in GLOBL.admin_datums)
			to_chat(user, SPAN_WARNING("ERROR: Topic 'editrights': [new_ckey] is already an admin."))
			return
		adm_ckey = new_ckey
		task = "rank"
	else if(task != "show")
		adm_ckey = ckey(href_list["ckey"])
		if(!adm_ckey)
			to_chat(user, SPAN_WARNING("ERROR: Topic 'editrights': No valid ckey."))
			return

	var/datum/admins/D = GLOBL.admin_datums[adm_ckey]

	if(task == "remove")
		if(alert(user, "Are you sure you want to remove [adm_ckey]?","Message","Yes","Cancel") == "Yes")
			if(!D)	return
			GLOBL.admin_datums -= adm_ckey
			D.disassociate()

			message_admins("[key_name_admin(user)] removed [adm_ckey] from the admins list")
			log_admin("[key_name(user)] removed [adm_ckey] from the admins list")
			admin.log_admin_rank_modification(adm_ckey, "Removed")

	else if(task == "rank")
		var/new_rank
		if(length(GLOBL.admin_ranks))
			new_rank = input(user, "Please select a rank", "New rank", null) as null|anything in (GLOBL.admin_ranks|"*New Rank*")
		else
			new_rank = input(user, "Please select a rank", "New rank", null) as null|anything in list("Game Master","Game Admin", "Trial Admin", "Admin Observer","*New Rank*")

		var/rights = 0
		if(D)
			rights = D.rights
		switch(new_rank)
			if(null,"") return
			if("*New Rank*")
				new_rank = input(user, "Please input a new rank", "New custom rank", null, null) as null|text
				if(CONFIG_GET(/decl/configuration_entry/admin_legacy_system))
					new_rank = ckeyEx(new_rank)
				if(!new_rank)
					to_chat(user, SPAN_WARNING("ERROR: Topic 'editrights': Invalid rank."))
					return
				if(CONFIG_GET(/decl/configuration_entry/admin_legacy_system))
					if(length(GLOBL.admin_ranks))
						if(new_rank in GLOBL.admin_ranks)
							rights = GLOBL.admin_ranks[new_rank]		//we typed a rank which already exists, use its rights
						else
							GLOBL.admin_ranks[new_rank] = 0			//add the new rank to admin_ranks
			else
				if(CONFIG_GET(/decl/configuration_entry/admin_legacy_system))
					new_rank = ckeyEx(new_rank)
					rights = GLOBL.admin_ranks[new_rank]				//we input an existing rank, use its rights

		if(D)
			D.disassociate()								//remove adminverbs and unlink from client
			D.rank = new_rank								//update the rank
			D.rights = rights								//update the rights based on admin_ranks (default: 0)
		else
			D = new /datum/admins(new_rank, rights, adm_ckey)

		var/client/C = GLOBL.directory[adm_ckey]				//find the client with the specified ckey (if they are logged in)
		D.associate(C)											//link up with the client and add verbs

		message_admins("[key_name_admin(user)] edited the admin rank of [adm_ckey] to [new_rank]")
		log_admin("[key_name(user)] edited the admin rank of [adm_ckey] to [new_rank]")
		admin.log_admin_rank_modification(adm_ckey, new_rank)

	else if(task == "permissions")
		if(!D)	return
		var/list/permissionlist = list()
		for(var/i=1, i<=R_MAXPERMISSION, i<<=1)		//that <<= is shorthand for i = i << 1. Which is a left bitshift
			permissionlist[rights2text(i)] = i
		var/new_permission = input(user, "Select a permission to turn on/off", "Permission toggle", null) as null|anything in permissionlist
		if(!new_permission)	return
		D.rights ^= permissionlist[new_permission]

		message_admins("[key_name_admin(user)] toggled the [new_permission] permission of [adm_ckey]")
		log_admin("[key_name(user)] toggled the [new_permission] permission of [adm_ckey]")
		admin.log_admin_permission_modification(adm_ckey, permissionlist[new_permission])

	admin.edit_admin_permissions()