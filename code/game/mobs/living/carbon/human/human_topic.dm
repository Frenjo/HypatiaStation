/mob/living/carbon/human/show_inv(mob/user)
	user.set_machine(src)
	var/dat = {"
	<B><HR><FONT size=3>[name]</FONT></B>
	<BR><HR>
	[get_inv_row("Head(Mask)", SLOT_ID_WEAR_MASK)]
	[get_inv_row("Left Hand", SLOT_ID_L_HAND)]
	[get_inv_row("Right Hand", SLOT_ID_R_HAND)]
	[get_inv_row("Gloves", SLOT_ID_GLOVES)]
	[get_inv_row("Eyes", SLOT_ID_GLASSES)]
	[get_inv_row("Left Ear", SLOT_ID_L_EAR)]
	[get_inv_row("Right Ear", SLOT_ID_R_EAR)]
	[get_inv_row("Head", SLOT_ID_HEAD)]
	[get_inv_row("Shoes", SLOT_ID_SHOES)]
	[get_inv_row("Belt", SLOT_ID_BELT)]
	[get_inv_row("Uniform", SLOT_ID_WEAR_UNIFORM)]
	[get_inv_row("(Exo)Suit", SLOT_ID_WEAR_SUIT)]
	[get_inv_row("Back", SLOT_ID_BACK)] [(istype(wear_mask, /obj/item/clothing/mask) && istype(back, /obj/item/tank) && !internal) ? " <A href='byond://?src=\ref[src];strip_internals=1'>Set Internal</A>" : ""]
	[get_inv_row("ID", SLOT_ID_ID_STORE)]
	[get_inv_row("Suit Storage", SLOT_ID_SUIT_STORE)]
	<BR><A href='byond://?src=\ref[src];strip=[SLOT_ID_HANDCUFFED]'>[isnotnull(handcuffed) ? "Handcuffed" : "Not Handcuffed"]</A>
	<BR>[isnotnull(legcuffed) ? "<A href='byond://?src=\ref[src];strip=[SLOT_ID_LEGCUFFED]'>Legcuffed</A>" : ""]
	<BR>[isnotnull(internal) ? "<A href='byond://?src=\ref[src];strip_internals=1'>Remove Internal</A>" : ""]
	<BR><A href='byond://?src=\ref[src];strip_splints=1'>Remove Splints</A>
	<BR><A href='byond://?src=\ref[src];strip_pockets=1'>Empty Pockets</A>
	<BR><A href='byond://?src=\ref[user];refresh=1'>Refresh</A>
	<BR>"}
	SHOW_BROWSER(user, dat, "window=mob[name];size=340x480")
	onclose(user, "mob[name]")
	return

/mob/living/carbon/human/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(topic.has("criminal"))
		if(hasHUD(usr, "security"))
			var/modified = 0
			var/perpname = "wot"
			if(isnotnull(id_store))
				var/obj/item/card/id/I = id_store.get_id()
				perpname = isnotnull(I) ? I.registered_name : name
			else
				perpname = name
			if(perpname)
				for_no_type_check(var/datum/record/E, GLOBL.data_core.general)
					if(E.fields["name"] == perpname)
						for_no_type_check(var/datum/record/R, GLOBL.data_core.security)
							if(R.fields["id"] == E.fields["id"])
								var/setcriminal = input(user, "Specify a new criminal status for this person.", "Security HUD", R.fields["criminal"]) in list("None", "*Arrest*", "Incarcerated", "Parolled", "Released", "Cancel")
								if(hasHUD(user, "security"))
									if(setcriminal != "Cancel")
										R.fields["criminal"] = setcriminal
										modified = 1

										spawn()
											BITSET(hud_updateflag, WANTED_HUD)
											if(ishuman(user))
												var/mob/living/carbon/human/U = user
												U.handle_regular_hud_updates()
											if(isrobot(user))
												var/mob/living/silicon/robot/U = user
												U.handle_regular_hud_updates()

			if(!modified)
				to_chat(user, SPAN_WARNING("Unable to locate a data core entry for this person."))

	else if(topic.has("secrecord"))
		if(hasHUD(user, "security"))
			var/perpname = get_record_name()
			var/read = 0
			for_no_type_check(var/datum/record/E, GLOBL.data_core.general)
				if(E.fields["name"] == perpname)
					for_no_type_check(var/datum/record/R, GLOBL.data_core.security)
						if(R.fields["id"] == E.fields["id"])
							if(hasHUD(user, "security"))
								to_chat(user, "<b>Name:</b> [R.fields["name"]]	<b>Criminal Status:</b> [R.fields["criminal"]]")
								to_chat(user, "<b>Minor Crimes:</b> [R.fields["mi_crim"]]")
								to_chat(user, "<b>Details:</b> [R.fields["mi_crim_d"]]")
								to_chat(user, "<b>Major Crimes:</b> [R.fields["ma_crim"]]")
								to_chat(user, "<b>Details:</b> [R.fields["ma_crim_d"]]")
								to_chat(user, "<b>Notes:</b> [R.fields["notes"]]")
								to_chat(user, "<a href='byond://?src=\ref[src];secrecordComment=`'>\[View Comment Log\]</a>")
								read = 1

			if(!read)
				to_chat(user, SPAN_WARNING("Unable to locate a data core entry for this person."))

	else if(topic.has("secrecordComment"))
		if(hasHUD(user, "security"))
			var/perpname = get_record_name()
			var/read = 0
			for_no_type_check(var/datum/record/E, GLOBL.data_core.general)
				if(E.fields["name"] == perpname)
					for_no_type_check(var/datum/record/R, GLOBL.data_core.security)
						if(R.fields["id"] == E.fields["id"])
							if(hasHUD(user, "security"))
								read = 1
								var/counter = 1
								while(R.fields["com_[counter]"])
									to_chat(user, "[R.fields["com_[counter]"]]")
									counter++
								if(counter == 1)
									to_chat(user, "No comment found")
								to_chat(user, "<a href='byond://?src=\ref[src];secrecordadd=`'>\[Add comment\]</a>")

			if(!read)
				to_chat(user, SPAN_WARNING("Unable to locate a data core entry for this person."))

	else if(topic.has("secrecordadd"))
		if(hasHUD(user, "security"))
			var/perpname = get_record_name()
			for_no_type_check(var/datum/record/E, GLOBL.data_core.general)
				if(E.fields["name"] == perpname)
					for_no_type_check(var/datum/record/R, GLOBL.data_core.security)
						if(R.fields["id"] == E.fields["id"])
							if(hasHUD(user, "security"))
								var/t1 = copytext(sanitize(input(user, "Add Comment:", "Sec. records", null, null) as message), 1, MAX_MESSAGE_LEN)
								if(!t1 || user.stat || user.restrained() || !hasHUD(user, "security"))
									return
								var/counter = 1
								while(R.fields["com_[counter]"])
									counter++
								if(ishuman(user))
									var/mob/living/carbon/human/U = user
									R.fields["com_[counter]"] = "Made by [U.get_authentification_name()] ([U.get_assignment()]) on [time2text(world.realtime, "DDD MMM DD hh:mm:ss")], [GLOBL.game_year]<BR>[t1]"
								if(isrobot(user))
									var/mob/living/silicon/robot/U = user
									R.fields["com_[counter]"] = "Made by [U.name] ([U.model.display_name] [U.braintype]) on [time2text(world.realtime, "DDD MMM DD hh:mm:ss")], [GLOBL.game_year]<BR>[t1]"

	else if(topic.has("medical"))
		if(hasHUD(user, "medical"))
			var/perpname = get_record_name()
			var/modified = 0
			for_no_type_check(var/datum/record/E, GLOBL.data_core.general)
				if(E.fields["name"] == perpname)
					for_no_type_check(var/datum/record/R, GLOBL.data_core.general)
						if(R.fields["id"] == E.fields["id"])
							var/setmedical = input(user, "Specify a new medical status for this person.", "Medical HUD", R.fields["p_stat"]) in list("*SSD*", "*Deceased*", "Physically Unfit", "Active", "Disabled", "Cancel")
							if(hasHUD(user, "medical"))
								if(setmedical != "Cancel")
									R.fields["p_stat"] = setmedical
									modified = 1
									if(length(GLOBL.data_core.pda_manifest))
										GLOBL.data_core.pda_manifest.Cut()

									spawn()
										if(ishuman(user))
											var/mob/living/carbon/human/U = user
											U.handle_regular_hud_updates()
										if(isrobot(user))
											var/mob/living/silicon/robot/U = user
											U.handle_regular_hud_updates()

			if(!modified)
				to_chat(user, SPAN_WARNING("Unable to locate a data core entry for this person."))

	else if(topic.has("medrecord"))
		if(hasHUD(user, "medical"))
			var/perpname = get_record_name()
			var/read = 0
			for_no_type_check(var/datum/record/E, GLOBL.data_core.general)
				if(E.fields["name"] == perpname)
					for_no_type_check(var/datum/record/R, GLOBL.data_core.medical)
						if(R.fields["id"] == E.fields["id"])
							if(hasHUD(user, "medical"))
								to_chat(user, "<b>Name:</b> [R.fields["name"]]	<b>Blood Type:</b> [R.fields["b_type"]]")
								to_chat(user, "<b>DNA:</b> [R.fields["b_dna"]]")
								to_chat(user, "<b>Minor Disabilities:</b> [R.fields["mi_dis"]]")
								to_chat(user, "<b>Details:</b> [R.fields["mi_dis_d"]]")
								to_chat(user, "<b>Major Disabilities:</b> [R.fields["ma_dis"]]")
								to_chat(user, "<b>Details:</b> [R.fields["ma_dis_d"]]")
								to_chat(user, "<b>Notes:</b> [R.fields["notes"]]")
								to_chat(user, "<a href='byond://?src=\ref[src];medrecordComment=`'>\[View Comment Log\]</a>")
								read = 1

			if(!read)
				to_chat(user, SPAN_WARNING("Unable to locate a data core entry for this person."))

	else if(topic.has("medrecordComment"))
		if(hasHUD(user, "medical"))
			var/perpname = get_record_name()
			var/read = 0
			for_no_type_check(var/datum/record/E, GLOBL.data_core.general)
				if(E.fields["name"] == perpname)
					for_no_type_check(var/datum/record/R, GLOBL.data_core.medical)
						if(R.fields["id"] == E.fields["id"])
							if(hasHUD(user, "medical"))
								read = 1
								var/counter = 1
								while(R.fields["com_[counter]"])
									to_chat(user, "[R.fields["com_[counter]"]]")
									counter++
								if(counter == 1)
									to_chat(user, "No comment found")
								to_chat(user, "<a href='byond://?src=\ref[src];medrecordadd=`'>\[Add comment\]</a>")

			if(!read)
				to_chat(user, SPAN_WARNING("Unable to locate a data core entry for this person."))

	else if(topic.has("medrecordadd"))
		if(hasHUD(user, "medical"))
			var/perpname = get_record_name()
			for_no_type_check(var/datum/record/E, GLOBL.data_core.general)
				if(E.fields["name"] == perpname)
					for_no_type_check(var/datum/record/R, GLOBL.data_core.medical)
						if(R.fields["id"] == E.fields["id"])
							if(hasHUD(user, "medical"))
								var/t1 = copytext(sanitize(input(user, "Add Comment:", "Med. records", null, null)  as message), 1, MAX_MESSAGE_LEN)
								if(!t1 || user.stat || user.restrained() || !hasHUD(user, "medical"))
									return
								var/counter = 1
								while(R.fields["com_[counter]"])
									counter++
								if(ishuman(user))
									var/mob/living/carbon/human/U = user
									R.fields["com_[counter]"] = "Made by [U.get_authentification_name()] ([U.get_assignment()]) on [time2text(world.realtime, "DDD MMM DD hh:mm:ss")], [GLOBL.game_year]<BR>[t1]"
								if(isrobot(user))
									var/mob/living/silicon/robot/U = user
									R.fields["com_[counter]"] = "Made by [U.name] ([U.model.display_name] [U.braintype]) on [time2text(world.realtime, "DDD MMM DD hh:mm:ss")], [GLOBL.game_year]<BR>[t1]"

	else if(topic.has("lookitem"))
		var/obj/item/I = topic.get_obj("lookitem")
		I.examine(usr)

	else if(topic.has("lookmob"))
		var/mob/M = topic.get_mob("lookmob")
		M.examine(usr)