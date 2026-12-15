/mob/living/carbon/human/get_emote_paths()
	return list(
		/decl/emote/aflap, /decl/emote/blink, /decl/emote/bow,
		/decl/emote/clap, /decl/emote/collapse, /decl/emote/drool,
		/decl/emote/flap, /decl/emote/glare, /decl/emote/look,
		/decl/emote/moan, /decl/emote/nod, /decl/emote/salute,
		/decl/emote/shake, /decl/emote/shiver, /decl/emote/stare,
		/decl/emote/twitch, /decl/emote/twitch_s, /decl/emote/human/airguitar,
		/decl/emote/human/blink_r, /decl/emote/human/blush, /decl/emote/human/dap,
		/decl/emote/human/deathgasp, /decl/emote/human/eyebrow, /decl/emote/human/faint,
		/decl/emote/human/frown, /decl/emote/human/grin, /decl/emote/human/handshake,
		/decl/emote/human/hug, /decl/emote/human/johnny, /decl/emote/human/mumble,
		/decl/emote/human/pale, /decl/emote/human/raise, /decl/emote/human/shrug,
		/decl/emote/human/signal, /decl/emote/human/smile, /decl/emote/human/sniff,
		/decl/emote/human/tremble, /decl/emote/human/wave, /decl/emote/human/wink,
		/decl/emote/human/vocal/choke, /decl/emote/human/vocal/chuckle, /decl/emote/human/vocal/cough,
		/decl/emote/human/vocal/cry, /decl/emote/human/vocal/gasp, /decl/emote/human/vocal/giggle,
		/decl/emote/human/vocal/groan, /decl/emote/human/vocal/grumble, /decl/emote/human/vocal/laugh,
		/decl/emote/human/vocal/scream, /decl/emote/human/vocal/sigh, /decl/emote/human/vocal/sneeze,
		/decl/emote/human/vocal/snore, /decl/emote/human/vocal/whimper, /decl/emote/human/vocal/yawn,

		// These are only usable by machines.
		/decl/emote/synthetic/beep, /decl/emote/synthetic/buzz, /decl/emote/synthetic/buzz2,
		/decl/emote/synthetic/chime, /decl/emote/synthetic/honk, /decl/emote/synthetic/ping,
		/decl/emote/synthetic/sad, /decl/emote/synthetic/warn
	)

/mob/living/carbon/human/emote(act, message_type = EMOTE_VISIBLE, message = null)
	if(act == "custom" && !message && stat == CONSCIOUS)
		var/choice = input(src, "Is this a visible or hearable emote?", "Custom Emote") as null | anything in list("Visible", "Hearable")
		if(isnull(choice))
			return TRUE
		if(choice == "Hearable")
			if(miming)
				return TRUE
			message_type = EMOTE_AUDIBLE
	return ..()

// Some implants are activated by emotes.
/mob/living/carbon/human/on_emote(emote_key)
	for(var/obj/item/implant/I in src)
		if(I.implanted)
			I.trigger(emote_key, src)

/mob/living/carbon/human/verb/pose()
	set category = PANEL_IC
	set name = "Set Pose"
	set desc = "Sets a description which will be shown when someone examines you."

	pose =  copytext(sanitize(input(usr, "This is [src]. \He is...", "Pose", null)  as text), 1, MAX_MESSAGE_LEN)

/mob/living/carbon/human/verb/set_flavor()
	set category = PANEL_IC
	set name = "Set Flavour Text"
	set desc = "Sets an extended description of your character's features."

	flavor_text =  copytext(sanitize(input(usr, "Please enter your new flavour text.", "Flavour text", null)  as text), 1)
