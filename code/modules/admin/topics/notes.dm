/*
 * Player Notes
 */
/decl/admin_topic/notes
	href_key = "notes"

/decl/admin_topic/notes/execute(mob/user, datum/admins/admin, list/href_list)
	var/ckey = href_list["ckey"]
	if(!ckey)
		var/mob/M = locate(href_list["mob"])
		if(ismob(M))
			ckey = M.ckey

	switch(href_list["notes"])
		if("show")
			admin.show_player_info(ckey)
		if("list")
			admin.PlayerNotesPage(text2num(href_list["index"]))

/decl/admin_topic/add_note
	href_key = "add_player_info"

/decl/admin_topic/add_note/execute(mob/user, datum/admins/admin, list/href_list)
	var/key = href_list["add_player_info"]
	var/add = input(user, "Add Player Info") as null|text
	if(!add) return

	notes_add(key,add,user)
	admin.show_player_info(key)

/decl/admin_topic/remove_note
	href_key = "remove_player_info"

/decl/admin_topic/remove_note/execute(mob/user, datum/admins/admin, list/href_list)
	var/key = href_list["remove_player_info"]
	var/index = text2num(href_list["remove_index"])

	notes_del(key, index)
	admin.show_player_info(key)

/*
	//Player Notes
	else if(href_list["notes"])
		var/ckey = href_list["ckey"]
		if(!ckey)
			var/mob/M = locate(href_list["mob"])
			if(ismob(M))
				ckey = M.ckey

		switch(href_list["notes"])
			if("show")
				notes_show(ckey)
			if("add")
				notes_add(ckey,href_list["text"])
				notes_show(ckey)
			if("remove")
				notes_remove(ckey,text2num(href_list["from"]),text2num(href_list["to"]))
				notes_show(ckey)
*/