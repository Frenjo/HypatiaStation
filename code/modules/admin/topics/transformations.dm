/*
 * Transformations
 */
/decl/admin_topic/change_mob_type
	href_key = "simplemake"
	required_rights = R_SPAWN

	// The types of mob that can be made, indexed by their name in the player panel's links.
	var/static/list/mob_types = list(
		"observer" = /mob/dead/ghost,
		"larva" = /mob/living/carbon/alien/larva,
		"human" = /mob/living/carbon/human,
		"slime" = /mob/living/simple/slime,
		"adultslime" = /mob/living/simple/slime/adult,
		"monkey" = /mob/living/carbon/primitive/monkey,
		"robot" = /mob/living/silicon/robot,
		"cat" = /mob/living/simple/cat,
		"runtime" = /mob/living/simple/cat/Runtime,
		"corgi" = /mob/living/simple/corgi,
		"ian" = /mob/living/simple/corgi/Ian,
		"crab" = /mob/living/simple/crab,
		"coffee" = /mob/living/simple/crab/Coffee,
		"parrot" = /mob/living/simple/parrot,
		"polyparrot" = /mob/living/simple/parrot/Poly,
		"constructarmoured" = /mob/living/simple/construct/armoured,
		"constructbuilder" = /mob/living/simple/construct/builder,
		"constructwraith" = /mob/living/simple/construct/wraith,
		"shade" = /mob/living/simple/shade
	)

/decl/admin_topic/change_mob_type/execute(mob/user, datum/admins/admin, list/href_list)
	var/new_type = href_list[href_key]
	var/mob/M = locate(href_list["mob"])
	if(!ismob(M))
		to_chat(user, SPAN_WARNING("This can only be used on instances of type /mob."))
		return

	var/delmob = 0
	switch(alert(user, "Delete old mob?","Message","Yes","No","Cancel"))
		if("Cancel")	return
		if("Yes")		delmob = 1

	log_admin("[key_name(user)] has used rudimentary transformation on [key_name(M)]. Transforming to [new_type]; deletemob=[delmob]")
	message_admins("\blue [key_name_admin(user)] has used rudimentary transformation on [key_name_admin(M)]. Transforming to [new_type]; deletemob=[delmob]", 1)

	if(isnotnull(mob_types[new_type]))
		M.change_mob_type(mob_types[new_type], null, null, delmob)

/decl/admin_topic/monkeyise
	href_key = "monkeyone"
	required_rights = R_SPAWN
	target_type = /mob/living/carbon/human

/decl/admin_topic/monkeyise/execute(mob/user, datum/admins/admin, list/href_list, mob/living/carbon/human/H)
	log_admin("[key_name(user)] attempting to monkeyise [key_name(H)]")
	message_admins("\blue [key_name_admin(user)] attempting to monkeyise [key_name_admin(H)]", 1)
	H.monkeyise()

/decl/admin_topic/corgise
	href_key = "corgione"
	required_rights = R_SPAWN
	target_type = /mob/living/carbon/human

/decl/admin_topic/corgise/execute(mob/user, datum/admins/admin, list/href_list, mob/living/carbon/human/H)
	log_admin("[key_name(user)] attempting to corgize [key_name(H)]")
	message_admins("\blue [key_name_admin(user)] attempting to corgize [key_name_admin(H)]", 1)
	H.corgize()

/decl/admin_topic/make_ai
	href_key = "makeai"
	required_rights = R_SPAWN
	target_type = /mob/living/carbon/human

/decl/admin_topic/make_ai/execute(mob/user, datum/admins/admin, list/href_list, mob/living/carbon/human/H)
	message_admins("\red Admin [key_name_admin(user)] AIized [key_name_admin(H)]!", 1)
	log_admin("[key_name(user)] AIized [key_name(H)]")
	H.AIize()

/decl/admin_topic/make_alien
	href_key = "makealien"
	required_rights = R_SPAWN
	target_type = /mob/living/carbon/human

/decl/admin_topic/make_alien/execute(mob/user, datum/admins/admin, list/href_list, mob/living/carbon/human/H)
	user.client.cmd_admin_alienize(H)

/decl/admin_topic/make_slime
	href_key = "makeslime"
	required_rights = R_SPAWN
	target_type = /mob/living/carbon/human

/decl/admin_topic/make_slime/execute(mob/user, datum/admins/admin, list/href_list, mob/living/carbon/human/H)
	user.client.cmd_admin_slimeize(H)

/decl/admin_topic/make_robot
	href_key = "makerobot"
	required_rights = R_SPAWN
	target_type = /mob/living/carbon/human

/decl/admin_topic/make_robot/execute(mob/user, datum/admins/admin, list/href_list, mob/living/carbon/human/H)
	user.client.cmd_admin_robotize(H)

/decl/admin_topic/make_animal
	href_key = "makeanimal"
	required_rights = R_SPAWN

/decl/admin_topic/make_animal/execute(mob/user, datum/admins/admin, list/href_list)
	var/mob/M = locate(href_list["makeanimal"])
	if(isnewplayer(M))
		to_chat(user, SPAN_WARNING("This cannot be used on instances of type /mob/dead/new_player."))
		return

	user.client.cmd_admin_animalize(M)

/decl/admin_topic/toggle_mutation
	href_key = "togmutate"
	required_rights = R_SPAWN
	target_type = /mob/living/carbon/human

/decl/admin_topic/toggle_mutation/execute(mob/user, datum/admins/admin, list/href_list, mob/living/carbon/human/H)
	var/block=text2num(href_list["block"])
	//testing("togmutate([href_list["block"]] -> [block])")
	user.client.cmd_admin_toggle_block(H,block)
	admin.show_player_panel(H)
	//H.regenerate_icons()