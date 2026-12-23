/*
 * Players
 */
/decl/admin_topic/player_panel
	href_key = "adminplayeropts"

/decl/admin_topic/player_panel/execute(mob/user, datum/admins/admin, list/href_list)
	var/mob/M = locate(href_list["adminplayeropts"])
	admin.show_player_panel(M)

// This is what the player panel replaced.
/***************** BEFORE**************

	if (href_list["l_players"])
		var/dat = "<B>Name/Real Name/Key/IP:</B><HR>"
		for_no_type_check(var/mob/M, GLOBL.mob_list)
			var/foo = ""
			if (ismob(M) && M.client)
				if(!M.client.authenticated && !M.client.authenticating)
					foo += text("\[ <A href='byond://?src=\ref[];adminauth=\ref[]'>Authorize</A> | ", src, M)
				else
					foo += text("\[ <B>Authorized</B> | ")
				if(M.start)
					if(!M.is_lesser_form())
						foo += text("<A href='byond://?src=\ref[];monkeyone=\ref[]'>Monkeyize</A> | ", src, M)
					else
						foo += text("<B>Monkeyized</B> | ")
					if(isAI(M))
						foo += text("<B>Is an AI</B> | ")
					else
						foo += text("<A href='byond://?src=\ref[];makeai=\ref[]'>Make AI</A> | ", src, M)
					if(M.z != 2)
						foo += text("<A href='byond://?src=\ref[];sendtoprison=\ref[]'>Prison</A> | ", src, M)
						foo += text("<A href='byond://?src=\ref[];sendtomaze=\ref[]'>Maze</A> | ", src, M)
					else
						foo += text("<B>On Z = 2</B> | ")
				else
					foo += text("<B>Hasn't Entered Game</B> | ")
				foo += text("<A href='byond://?src=\ref[];revive=\ref[]'>Heal/Revive</A> | ", src, M)

				foo += text("<A href='byond://?src=\ref[];forcespeech=\ref[]'>Say</A> \]", src, M)
			dat += text("N: [] R: [] (K: []) (IP: []) []<BR>", M.name, M.real_name, (M.client ? M.client : "No client"), M.lastKnownIP, foo)

		SHOW_BROWSER(usr, dat, "window=players;size=900x480")

*****************AFTER******************/

// Now isn't that much better? IT IS NOW A PROC, i.e. kinda like a big panel like unstable

/decl/admin_topic/more_info
	href_key = "adminmoreinfo"
	target_type = /mob

/decl/admin_topic/more_info/execute(mob/user, datum/admins/admin, list/href_list, mob/M)
	var/location_description = ""
	var/special_role_description = ""
	var/health_description = ""
	var/gender_description = ""
	var/turf/T = GET_TURF(M)

	//Location
	if(isturf(T))
		if(isarea(T.loc))
			location_description = "([M.loc == T ? "at coordinates " : "in [M.loc] at coordinates "] [T.x], [T.y], [T.z] in area <b>[T.loc]</b>)"
		else
			location_description = "([M.loc == T ? "at coordinates " : "in [M.loc] at coordinates "] [T.x], [T.y], [T.z])"

	//Job + antagonist
	if(M.mind)
		special_role_description = "Role: <b>[M.mind.assigned_job?.title]</b>; Antagonist: <font color='red'><b>[jointext(M.mind.get_special_role_names(), ", ")]</b></font>; Has been rev: [(M.mind.has_been_rev)?"Yes":"No"]"
	else
		special_role_description = "Role: <i>Mind datum missing</i> Antagonist: <i>Mind datum missing</i>; Has been rev: <i>Mind datum missing</i>;"

	//Health
	if(isliving(M))
		var/mob/living/L = M
		var/status
		switch (M.stat)
			if (0) status = "Alive"
			if (1) status = "<font color='orange'><b>Unconscious</b></font>"
			if (2) status = "<font color='red'><b>Dead</b></font>"
		health_description = "Status = [status]"
		health_description += "<BR>Oxy: [L.getOxyLoss()] - Tox: [L.getToxLoss()] - Fire: [L.getFireLoss()] - Brute: [L.getBruteLoss()] - Clone: [L.getCloneLoss()] - Brain: [L.getBrainLoss()]"
	else
		health_description = "This mob type has no health to speak of."

	//Gener
	switch(M.gender)
		if(MALE,FEMALE)	gender_description = "[M.gender]"
		else			gender_description = "<font color='red'><b>[M.gender]</b></font>"

	to_chat(admin.owner, "<b>Info about [M.name]:</b>")
	to_chat(admin.owner, "Mob type = [M.type]; Gender = [gender_description] Damage = [health_description]")
	to_chat(admin.owner, "Name = <b>[M.name]</b>; Real_name = [M.real_name]; Mind_name = [M.mind?"[M.mind.name]":""]; Key = <b>[M.key]</b>;")
	to_chat(admin.owner, "Location = [location_description];")
	to_chat(admin.owner, "[special_role_description]")
	to_chat(admin.owner, "(<a href='byond://?src=\ref[user];priv_msg=\ref[M]'>PM</a>) (<A href='byond://?src=\ref[admin];adminplayeropts=\ref[M]'>PP</A>) (<A href='byond://?_src_=vars;Vars=\ref[M]'>VV</A>) (<A href='byond://?src=\ref[admin];subtlemessage=\ref[M]'>SM</A>) (<A href='byond://?src=\ref[admin];adminplayerobservejump=\ref[M]'>JMP</A>) (<A href='byond://?src=\ref[admin];admin_secret=/decl/hierarchy/admin_secret/info/antagonists'>CA</A>)")

/decl/admin_topic/observe_mob
	href_key = "adminplayerobservejump"
	required_rights = R_MOD | R_ADMIN

/decl/admin_topic/observe_mob/execute(mob/user, datum/admins/admin, list/href_list)
	var/mob/M = locate(href_list["adminplayerobservejump"])

	var/client/C = user.client
	if(!isghost(user))	C.admin_ghost()
	sleep(2)
	C.jumptomob(M)

/decl/admin_topic/observe_coordinates
	href_key = "adminplayerobservecoodjump"
	required_rights = R_ADMIN

/decl/admin_topic/observe_coordinates/execute(mob/user, datum/admins/admin, list/href_list)
	var/x = text2num(href_list["X"])
	var/y = text2num(href_list["Y"])
	var/z = text2num(href_list["Z"])

	var/client/C = user.client
	if(!isghost(user))	C.admin_ghost()
	sleep(2)
	C.jumptocoord(x,y,z)

/decl/admin_topic/jump_to_mob
	href_key = "jumpto"
	required_rights = R_ADMIN

/decl/admin_topic/jump_to_mob/execute(mob/user, datum/admins/admin, list/href_list)
	var/mob/M = locate(href_list["jumpto"])
	user.client.jumptomob(M)

/decl/admin_topic/get_mob
	href_key = "getmob"
	required_rights = R_ADMIN

/decl/admin_topic/get_mob/execute(mob/user, datum/admins/admin, list/href_list)
	if(alert(user, "Confirm?", "Message", "Yes", "No") != "Yes")	return
	var/mob/M = locate(href_list["getmob"])
	user.client.Getmob(M)

/decl/admin_topic/send_mob
	href_key = "sendmob"
	required_rights = R_ADMIN

/decl/admin_topic/send_mob/execute(mob/user, datum/admins/admin, list/href_list)
	var/mob/M = locate(href_list["sendmob"])
	user.client.sendmob(M)

/decl/admin_topic/revive
	href_key = "revive"
	required_rights = R_REJUVENATE
	target_type = /mob/living

/decl/admin_topic/revive/execute(mob/user, datum/admins/admin, list/href_list, mob/living/L)
	if(CONFIG_GET(/decl/configuration_entry/allow_admin_rev))
		L.revive()
		message_admins("\red Admin [key_name_admin(user)] healed / revived [key_name_admin(L)]!", 1)
		log_admin("[key_name(user)] healed / Rrvived [key_name(L)]")
	else
		to_chat(user, SPAN_WARNING("Admin Rejuvenates have been disabled."))