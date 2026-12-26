/**
 * PDA Types
 * Ensure ordering retains parity with cartridge_types.dm.
 */

// Civilian
/obj/item/pda/clear
	icon_state = "pda-transp"
	desc = "A portable microcomputer by Thinktronic Systems, LTD. This is model is a special edition with a transparent case."
	note = "Congratulations, you have chosen the Thinktronic 5230 Personal Data Assistant Deluxe Special Max Turbo Limited Edition!"

/obj/item/pda/chaplain
	icon_state = "pda-holy"
	ttone = "holy"

/obj/item/pda/lawyer
	default_cartridge = /obj/item/cartridge/lawyer
	icon_state = "pda-lawyer"
	ttone = "..."

/obj/item/pda/botanist
	//default_cartridge = /obj/item/cartridge/botanist
	icon_state = "pda-hydro"

/obj/item/pda/librarian
	icon_state = "pda-libb"
	desc = "A portable microcomputer by Thinktronic Systems, LTD. This is model is a WGW-11 series e-reader."
	note = "Congratulations, your station has chosen the Thinktronic 5290 WGW-11 Series E-reader and Personal Data Assistant!"
	silent = TRUE //Quiet in the library!

/obj/item/pda/chef
	icon_state = "pda-chef"

/obj/item/pda/bar
	icon_state = "pda-bar"

/obj/item/pda/janitor
	default_cartridge = /obj/item/cartridge/janitor
	icon_state = "pda-j"
	ttone = "slip"

/obj/item/pda/clown
	default_cartridge = /obj/item/cartridge/clown
	icon_state = "pda-clown"
	desc = "A portable microcomputer by Thinktronic Systems, LTD. The surface is coated with polytetrafluoroethylene and banana drippings."
	ttone = "honk"

/obj/item/pda/clown/initialise()
	. = ..()
	add_component(/datum/component/slippery/clown_pda, 8, 5, "PDA")

/*
 * Clown PDA Slipping
 *
 * Humans can avoid slipping by walking, and the clown's cartridge gains a charge when somebody else slips.
 */
/datum/component/slippery/clown_pda/can_slip(mob/living/carbon/victim)
	if(ishuman(victim) && IS_WALKING(victim))
		return FALSE
	return ..()

/datum/component/slippery/clown_pda/slip(mob/living/carbon/victim)
	var/obj/item/pda/pda = parent_datum
	if(ishuman(victim) && victim.real_name != pda.owner && istype(pda.cartridge, /obj/item/cartridge/clown) && pda.cartridge.charges < 5)
		pda.cartridge.charges++
	return ..()

/obj/item/pda/mime
	default_cartridge = /obj/item/cartridge/mime
	icon_state = "pda-mime"
	silent = TRUE
	ttone = "silence"

// Medical
/obj/item/pda/medical
	default_cartridge = /obj/item/cartridge/medical
	icon_state = "pda-m"

/obj/item/pda/viro
	default_cartridge = /obj/item/cartridge/medical
	icon_state = "pda-v"

/obj/item/pda/chemist
	default_cartridge = /obj/item/cartridge/chemistry
	icon_state = "pda-chem"

/obj/item/pda/geneticist
	default_cartridge = /obj/item/cartridge/medical
	icon_state = "pda-gene"

// Science
/obj/item/pda/toxins
	default_cartridge = /obj/item/cartridge/signal/toxins
	icon_state = "pda-tox"
	ttone = "boom"

/obj/item/pda/roboticist
	icon_state = "pda-robot"

// Engineering
/obj/item/pda/engineering
	default_cartridge = /obj/item/cartridge/engineering
	icon_state = "pda-e"

/obj/item/pda/atmos
	default_cartridge = /obj/item/cartridge/atmos
	icon_state = "pda-atmo"

// Security
/obj/item/pda/security
	default_cartridge = /obj/item/cartridge/security
	icon_state = "pda-s"

/obj/item/pda/detective
	default_cartridge = /obj/item/cartridge/detective
	icon_state = "pda-det"

/obj/item/pda/warden
	default_cartridge = /obj/item/cartridge/security
	icon_state = "pda-warden"

// Cargo
/obj/item/pda/cargo
	default_cartridge = /obj/item/cartridge/quartermaster
	icon_state = "pda-cargo"

/obj/item/pda/cargo/quartermaster
	icon_state = "pda-q"

// Mailman gets his own special PDA. -Frenjo
/obj/item/pda/cargo/mailman
	icon_state = "pda-mail"

/obj/item/pda/shaftminer // This is deliberately not a subtype of /pda/cargo/.
	icon_state = "pda-miner"

// Heads
/obj/item/pda/heads
	default_cartridge = /obj/item/cartridge/head
	icon_state = "pda-h"

/obj/item/pda/captain
	default_cartridge = /obj/item/cartridge/captain
	icon_state = "pda-c"
	detonate = FALSE
	//toff = 1

/obj/item/pda/heads/hop
	default_cartridge = /obj/item/cartridge/hop
	icon_state = "pda-hop"

/obj/item/pda/heads/hos
	default_cartridge = /obj/item/cartridge/hos
	icon_state = "pda-hos"

/obj/item/pda/heads/ce
	default_cartridge = /obj/item/cartridge/ce
	icon_state = "pda-ce"

/obj/item/pda/heads/cmo
	default_cartridge = /obj/item/cartridge/cmo
	icon_state = "pda-cmo"

/obj/item/pda/heads/rd
	default_cartridge = /obj/item/cartridge/rd
	icon_state = "pda-rd"

// Syndicate
/obj/item/pda/syndicate
	default_cartridge = /obj/item/cartridge/syndicate
	icon_state = "pda-syn"
	name = "Military PDA"
	owner = "John Doe"
	hidden = TRUE

// Special AI/pAI PDAs that cannot explode.
/obj/item/pda/ai
	icon_state = "NONE"
	ttone = "data"
	detonate = FALSE

/obj/item/pda/ai/can_use()
	return TRUE

/obj/item/pda/ai/attack_self(mob/user)
	if(honkamt > 0 && prob(60))//For clown virus.
		honkamt--
		playsound(loc, 'sound/items/bikehorn.ogg', 30, 1)
	return

/obj/item/pda/ai/proc/set_name_and_job(newname as text, newjob as text)
	owner = newname
	ownjob = newjob
	name = newname + " (" + ownjob + ")"

// Asks the user who they want to send a message to.
/obj/item/pda/ai/proc/pick_message_target()
	if(usr.stat == DEAD)
		to_chat(usr, "You can't send PDA messages because you are dead!")
		return
	var/list/plist = available_pdas()
	if(plist)
		var/c = input(usr, "Please select a PDA") as null | anything in sortList(plist)
		if(!c) // if the user hasn't selected a PDA file we can't send a message
			return
		var/selected = plist[c]
		create_message(usr, selected)

/obj/item/pda/ai/proc/toggle_receiver()
	if(usr.stat == DEAD)
		to_chat(usr, "You can't do that because you are dead!")
		return
	toff = !toff
	to_chat(usr, SPAN_NOTICE("PDA sender/receiver toggled [(toff ? "Off" : "On")]!"))

/obj/item/pda/ai/proc/toggle_ringer()
	if(usr.stat == DEAD)
		to_chat(usr, "You can't do that because you are dead!")
		return
	silent = !silent
	to_chat(usr, SPAN_NOTICE("PDA ringer toggled [(silent ? "Off" : "On")]!"))

/obj/item/pda/ai/proc/show_message_log()
	if(usr.stat == DEAD)
		to_chat(usr, "You can't do that because you are dead!")
		return
	var/HTML = "<html><head><title>AI PDA Message Log</title></head><body>"
	for(var/index in tnote)
		if(index["sent"])
			HTML += addtext("<i><b>&rarr; To <a href='byond://?src=\ref[src];choice=Message;target=", index["src"], "'>", index["owner"], "</a>:</b></i><br>", index["message"], "<br>")
		else
			HTML += addtext("<i><b>&larr; From <a href='byond://?src=\ref[src];choice=Message;target=", index["target"], "'>", index["owner"], "</a>:</b></i><br>", index["message"], "<br>")
	HTML += "</body></html>"
	SHOW_BROWSER(usr, HTML, "window=log;size=400x444;border=1;can_resize=1;can_close=1;can_minimize=0")

// Robots have all of these in their panel, but AIs only have buttons for messages so they need verbs for the rest.
/obj/item/pda/ai/core/verb/cmd_toggle_pda_receiver()
	set category = PANEL_AI_IM
	set name = "Toggle Sender/Receiver"
	set src in usr

	toggle_receiver()

/obj/item/pda/ai/core/verb/cmd_toggle_pda_silent()
	set category = PANEL_AI_IM
	set name = "Toggle Ringer"
	set src in usr

	toggle_ringer()

// pAIs don't have either.
/obj/item/pda/ai/core/pai
	ttone = "assist"

/obj/item/pda/ai/core/pai/verb/cmd_send_pdamesg()
	set category = PANEL_AI_IM
	set name = "Send Message"
	set src in usr

	pick_message_target()

/obj/item/pda/ai/core/pai/verb/cmd_show_message_log()
	set category = PANEL_AI_IM
	set name = "Show Message Log"
	set src in usr

	show_message_log()