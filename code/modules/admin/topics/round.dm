/*
 * Round Control
 */
/decl/admin_topic/call_shuttle
	href_key = "call_shuttle"
	required_rights = R_ADMIN

/decl/admin_topic/call_shuttle/execute(mob/user, datum/admins/admin, list/href_list)
	if(global.PCticker.mode.name == "blob")
		alert(user, "You can't call the shuttle during blob!")
		return

	switch(href_list["call_shuttle"])
		if("1")
			if(!global.PCticker || !global.PCemergency.location())
				return
			global.PCemergency.call_evac()
			log_admin("[key_name(user)] called the Emergency Shuttle")
			message_admins("\blue [key_name_admin(user)] called the Emergency Shuttle to the station", 1)

		if("2")
			if(!global.PCticker || !global.PCemergency.location())
				return
			if(global.PCemergency.can_call())
				global.PCemergency.call_evac()
				log_admin("[key_name(user)] called the Emergency Shuttle")
				message_admins("\blue [key_name_admin(user)] called the Emergency Shuttle to the station", 1)
			else
				global.PCemergency.recall()
				log_admin("[key_name(user)] sent the Emergency Shuttle back")
				message_admins("\blue [key_name_admin(user)] sent the Emergency Shuttle back", 1)

/decl/admin_topic/edit_shuttle_time
	href_key = "edit_shuttle_time"
	required_rights = R_SERVER

/decl/admin_topic/edit_shuttle_time/execute(mob/user, datum/admins/admin, list/href_list)
	//emergency_shuttle.settimeleft( input("Enter new shuttle duration (seconds):","Edit Shuttle Timeleft", emergency_shuttle.timeleft() ) as num )
	/*emergency_shuttle.settimeleft( input("Enter new shuttle duration (seconds):","Edit Shuttle Timeleft", emergency_shuttle.estimate_arrival_time() ) as num ) // Updated to reflect 'shuttles' port. -Frenjo
	log_admin("[key_name(user)] edited the Emergency Shuttle's timeleft to [emergency_shuttle.timeleft()]")
	priority_announce(
		"The emergency shuttle will reach its destination in [round(emergency_shuttle.timeleft() / 60)] minutes.",
		null, null, ANNOUNCEMENT_TYPE_PRIORITY
	)
	message_admins("\blue [key_name_admin(user)] edited the Emergency Shuttle's timeleft to [emergency_shuttle.timeleft()]", 1)
	href_list["secretsadmin"] = "check_antagonist"*/

/decl/admin_topic/delay_round_end
	href_key = "delay_round_end"
	required_rights = R_SERVER

/decl/admin_topic/delay_round_end/execute(mob/user, datum/admins/admin, list/href_list)
	global.PCticker.delay_end = !global.PCticker.delay_end
	log_admin("[key_name(user)] [global.PCticker.delay_end ? "delayed the round end" : "has made the round end normally"].")
	message_admins("\blue [key_name(user)] [global.PCticker.delay_end ? "delayed the round end" : "has made the round end normally"].", 1)

/decl/admin_topic/game_mode_menu
	href_key = "c_mode"
	required_rights = R_ADMIN

/decl/admin_topic/game_mode_menu/execute(mob/user, datum/admins/admin, list/href_list)
	if(global.PCticker?.mode)
		return alert(user, "The game has already started.", null, null, null, null)
	var/dat = {"<B>What mode do you wish to play?</B><HR>"}
	for(var/mode in global.CTconfiguration.modes)
		dat += {"<A href='byond://?src=\ref[admin];c_mode2=[mode]'>[global.CTconfiguration.mode_names[mode]]</A><br>"}
	dat += {"<A href='byond://?src=\ref[admin];c_mode2=secret'>Secret</A><br>"}
	dat += {"<A href='byond://?src=\ref[admin];c_mode2=random'>Random</A><br>"}
	dat += {"Now: [global.PCticker.master_mode]"}
	SHOW_BROWSER(user, dat, "window=c_mode")

/decl/admin_topic/set_game_mode
	href_key = "c_mode2"
	required_rights = R_ADMIN | R_SERVER

/decl/admin_topic/set_game_mode/execute(mob/user, datum/admins/admin, list/href_list)
	if(global.PCticker?.mode)
		return alert(user, "The game has already started.", null, null, null, null)
	global.PCticker.master_mode = href_list["c_mode2"]
	log_admin("[key_name(user)] set the mode as [global.PCticker.master_mode].")
	message_admins("\blue [key_name_admin(user)] set the mode as [global.PCticker.master_mode].", 1)
	to_world("\blue <b>The mode is now: [global.PCticker.master_mode]</b>")
	admin.game_panel() // updates the main game menu
	world.save_mode(global.PCticker.master_mode)
	admin.Topic("", list("c_mode"=1))

/decl/admin_topic/secret_mode_menu
	href_key = "f_secret"
	required_rights = R_ADMIN

/decl/admin_topic/secret_mode_menu/execute(mob/user, datum/admins/admin, list/href_list)
	if(global.PCticker?.mode)
		return alert(user, "The game has already started.", null, null, null, null)
	if(global.PCticker.master_mode != "secret")
		return alert(user, "The game mode has to be secret!", null, null, null, null)
	var/dat = {"<B>What game mode do you want to force secret to be? Use this if you want to change the game mode, but want the players to believe it's secret. This will only work if the current game mode is secret.</B><HR>"}
	for(var/mode in global.CTconfiguration.modes)
		dat += {"<A href='byond://?src=\ref[admin];f_secret2=[mode]'>[global.CTconfiguration.mode_names[mode]]</A><br>"}
	dat += {"<A href='byond://?src=\ref[admin];f_secret2=secret'>Random (default)</A><br>"}
	dat += {"Now: [global.PCticker.secret_force_mode]"}
	SHOW_BROWSER(user, dat, "window=f_secret")

/decl/admin_topic/set_secret_mode
	href_key = "f_secret2"
	required_rights = R_ADMIN | R_SERVER

/decl/admin_topic/set_secret_mode/execute(mob/user, datum/admins/admin, list/href_list)
	if(global.PCticker?.mode)
		return alert(user, "The game has already started.", null, null, null, null)
	if(global.PCticker.master_mode != "secret")
		return alert(user, "The game mode has to be secret!", null, null, null, null)
	global.PCticker.secret_force_mode = href_list["f_secret2"]
	log_admin("[key_name(user)] set the forced secret mode as [global.PCticker.secret_force_mode].")
	message_admins("\blue [key_name_admin(user)] set the forced secret mode as [global.PCticker.secret_force_mode].", 1)
	admin.game_panel() // updates the main game menu
	admin.Topic("", list("f_secret"=1))