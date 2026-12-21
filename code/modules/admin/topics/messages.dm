/*
 * Messages
 */
/decl/admin_topic/narrate
	href_key = "narrateto"
	required_rights = R_ADMIN

/decl/admin_topic/narrate/execute(mob/user, datum/admins/admin, list/href_list)
	var/mob/M = locate(href_list["narrateto"])
	user.client.cmd_admin_direct_narrate(M)

/decl/admin_topic/subtle_message
	href_key = "subtlemessage"
	required_rights = R_MOD | R_ADMIN

/decl/admin_topic/subtle_message/execute(mob/user, datum/admins/admin, list/href_list)
	var/mob/M = locate(href_list["subtlemessage"])
	user.client.cmd_admin_subtle_message(M)

/decl/admin_topic/force_speech
	href_key = "forcespeech"
	required_rights = R_FUN
	target_type = /mob

/decl/admin_topic/force_speech/execute(mob/user, datum/admins/admin, list/href_list, mob/M)
	var/speech = input(user, "What will [key_name(M)] say?.", "Force speech", "")// Don't need to sanitize, since it does that in say(), we also trust our admins.
	if(!speech)	return
	M.say(speech)
	speech = sanitize(speech) // Nah, we don't trust them
	log_admin("[key_name(user)] forced [key_name(M)] to say: [speech]")
	message_admins("\blue [key_name_admin(user)] forced [key_name_admin(M)] to say: [speech]")

/decl/admin_topic/centcom_reply
	href_key = "CentComReply"
	target_type = /mob/living/carbon/human

/decl/admin_topic/centcom_reply/execute(mob/user, datum/admins/admin, list/href_list, mob/living/carbon/human/H)
	if(!istype(H.l_ear, /obj/item/radio/headset) && !istype(H.r_ear, /obj/item/radio/headset))
		to_chat(user, SPAN_WARNING("The person you are trying to contact is not wearing a headset."))
		return

	var/input = input(admin.owner, "Please enter a message to reply to [key_name(H)] via their headset.", "Outgoing message from CentCom", "")
	if(!input)	return

	to_chat(admin.owner, SPAN_INFO("You sent [input] to [H] via a secure channel."))
	log_admin("[admin.owner] replied to [key_name(H)]'s CentCom message with the message [input].")
	message_admins("[admin.owner] replied to [key_name(H)]'s CentCom message with: \"[input]\"")
	to_chat(H, "You hear something crackle in your headset for a moment before a voice speaks. \"Please stand by for a message from Central Command. Message as follows. <b>\"[input]\"</b> Message ends.\"")

/decl/admin_topic/syndicate_reply
	href_key = "SyndicateReply"
	target_type = /mob/living/carbon/human

/decl/admin_topic/syndicate_reply/execute(mob/user, datum/admins/admin, list/href_list, mob/living/carbon/human/H)
	if(!istype(H.l_ear, /obj/item/radio/headset) && !istype(H.r_ear, /obj/item/radio/headset))
		to_chat(user, SPAN_WARNING("The person you are trying to contact is not wearing a headset."))
		return

	var/input = input(admin.owner, "Please enter a message to reply to [key_name(H)] via their headset.", "Outgoing message from The Syndicate", "")
	if(!input)	return

	to_chat(admin.owner, SPAN_INFO("You sent [input] to [H] via a secure channel."))
	log_admin("[admin.owner] replied to [key_name(H)]'s Syndicate message with the message [input].")
	to_chat(H, "You hear something crackle in your headset for a moment before a voice speaks. \"Please stand by for a message from your benefactor. Message as follows, agent. <b>\"[input]\"</b> Message ends.\"")

/decl/admin_topic/view_fax
	href_key = "CentComFaxView"

/decl/admin_topic/view_fax/execute(mob/user, datum/admins/admin, list/href_list)
	var/info = locate(href_list["CentComFaxView"])

	SHOW_BROWSER(user, "<HTML><HEAD><TITLE>CentCom Fax Message</TITLE></HEAD><BODY>[info]</BODY></HTML>", "window=CentCom Fax Message")

/decl/admin_topic/fax_reply
	href_key = "CentComFaxReply"

/decl/admin_topic/fax_reply/execute(mob/user, datum/admins/admin, list/href_list)
	var/mob/living/carbon/human/H = locate(href_list["CentComFaxReply"])

	var/input = input(admin.owner, "Please enter a message to reply to [key_name(H)] via secure connection. NOTE: BBCode does not work, but HTML tags do! Use <br> for line breaks.", "Outgoing message from CentCom", "") as message|null
	if(!input)	return

	var/customname = input(admin.owner, "Pick a title for the report", "Title") as text|null

	FOR_MACHINES_TYPED(fax, /obj/machinery/faxmachine)
		if(!(fax.stat & (BROKEN|NOPOWER)))

			// animate! it's alive!
			flick("faxreceive", fax)

			// give the sprite some time to flick
			spawn(20)
				var/obj/item/paper/P = new /obj/item/paper(fax.loc)
				P.name = "[command_name()]- [customname]"
				P.info = input
				P.update_icon()

				playsound(fax.loc, "sound/items/polaroid1.ogg", 50, 1)

				// Stamps
				var/mutable_appearance/stamp_overlay = mutable_appearance('icons/obj/bureaucracy.dmi', "paper_stamp-cent")
				if(!P.stamped)
					P.stamped = new
				P.stamped += /obj/item/stamp
				P.add_overlay(stamp_overlay)
				P.stamps += "<HR><i>This paper has been stamped by the Central Command Quantum Relay.</i>"

	to_chat(admin.owner, SPAN_INFO("Message reply transmitted successfully."))
	log_admin("[key_name(admin.owner)] replied to a fax message from [key_name(H)]: [input]")
	message_admins("[key_name_admin(admin.owner)] replied to a fax message from [key_name_admin(H)]", 1)