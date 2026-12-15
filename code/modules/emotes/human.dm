// Emotes for humans.
/decl/emote/human/airguitar
	key = "airguitar"
	message = " is strumming the air and headbanging like a safari chimp."
	check_restrained = TRUE

/decl/emote/human/blink_r
	key = "blink_r"
	message = " blinks rapidly."

/decl/emote/human/blush
	key = "blush"
	message = " blushes."

/decl/emote/human/dap
	key = "dap"
	parameter_hint = "-(none)/mob"
	check_restrained = TRUE

/decl/emote/human/dap/get_output_message(mob/user, param)
	var/mob/target = get_target(user, param, 1)
	if(isnotnull(target))
		return "<B>\The [user]</B> gives daps to [target]."
	return "<B>\The [user]</B> sadly can't find anybody to give daps to, and daps \himself. Shameful."

/decl/emote/human/deathgasp
	key = "deathgasp"
	maximum_stat = DEAD

/decl/emote/human/deathgasp/get_emote_message(mob/living/carbon/human/user, param)
	return " [user.species.death_message]"

/decl/emote/human/eyebrow
	key = "eyebrow"
	message = " raises an eyebrow."

/decl/emote/human/faint
	key = "faint"
	message = " faints."

/decl/emote/human/faint/can_perform_emote(mob/living/carbon/human/user)
	return ..() && !user.sleeping // Can't faint while asleep.

/decl/emote/human/faint/do_emote(mob/living/carbon/human/user, param)
	. = ..()
	if(.)
		user.sleeping += 10 // Short-short nap.

/decl/emote/human/frown
	key = "frown"
	message = " frowns."

/decl/emote/human/grin
	key = "grin"
	message = " grins."

/decl/emote/human/handshake
	key = "handshake"
	parameter_hint = "-mob"
	check_restrained = TRUE

/decl/emote/human/handshake/get_output_message(mob/user, param)
	var/mob/target = get_target(user, param, 1)
	if(isnull(target) || target == user || isnotnull(user.r_hand))
		return null
	if(target.canmove && isnull(target.r_hand) && !target.restrained())
		return "<B>\The [user]</B> shakes hands with [target]."
	return "<B>\The [user]</B> holds out \his hand to [target]."

/decl/emote/human/hug
	key = "hug"
	parameter_hint = "-(none)/mob"
	check_restrained = TRUE

/decl/emote/human/hug/get_output_message(mob/user, param)
	var/mob/target = get_target(user, param, 1)
	if(isnotnull(target) && target != user)
		return "<B>\The [user]</B> hugs [target]."
	return "<B>\The [user]</B> hugs \himself."

/decl/emote/human/johnny
	key = "johnny"
	message_type = EMOTE_AUDIBLE
	parameter_hint = "-name"
	check_miming = TRUE

/decl/emote/human/johnny/get_emote_message(mob/user, param)
	if(!param)
		return null
	if(is_miming(user))
		return " takes a drag from a cigarette and blows \"[param]\" out in smoke."
	return " says, \"[param], please. He had a family.\" [user.name] takes a drag from a cigarette and blows his name out in smoke."

/decl/emote/human/mumble
	key = "mumble"
	message = " mumbles!"
	message_type = EMOTE_AUDIBLE
	check_miming = TRUE

/decl/emote/human/pale
	key = "pale"
	message = " goes pale for a second."

/decl/emote/human/raise
	key = "raise"
	message = " raises a hand."
	check_restrained = TRUE

/decl/emote/human/shrug
	key = "shrug"
	message = " shrugs."

/decl/emote/human/signal
	key = "signal"
	parameter_hint = "-#1-10"
	check_restrained = TRUE

/decl/emote/human/signal/get_emote_message(mob/user, param)
	var/free_hands = isnull(user.l_hand) + isnull(user.r_hand)
	var/fingers = round(text2num(param))
	if(fingers < 1 || fingers > free_hands * 5)
		return null
	return " raises [fingers] finger\s."

/decl/emote/human/smile
	key = "smile"
	message = " smiles."

/decl/emote/human/sniff
	key = "sniff"
	message = " sniffs."
	message_type = EMOTE_AUDIBLE
	check_miming = TRUE

/decl/emote/human/tremble
	key = "tremble"
	message = " trembles in fear!"

/decl/emote/human/wave
	key = "wave"
	message = " waves."

/decl/emote/human/wink
	key = "wink"
	message = " winks."

// Emotes made with the mouth, which are silent when miming and muffled when muzzled.
/decl/emote/human/vocal
	message_type = EMOTE_AUDIBLE
	check_muzzle = TRUE
	message_muzzle = " makes a noise."
	check_miming = TRUE

/decl/emote/human/vocal/choke
	key = "choke"
	message = " chokes!"
	message_muzzle = " makes a strong noise."

/decl/emote/human/vocal/choke/get_output_message(mob/user, param)
	if(!is_miming(user))
		return ..()
	return "<B>\The [user]</B> clutches \his throat desperately!"

/decl/emote/human/vocal/chuckle
	key = "chuckle"
	message = " chuckles."
	message_miming = " appears to chuckle."

/decl/emote/human/vocal/cough
	key = "cough"
	message = " coughs!"
	message_miming = " appears to cough!"
	message_muzzle = " makes a strong noise."

/decl/emote/human/vocal/cry
	key = "cry"
	message = " cries."

/decl/emote/human/vocal/cry/get_output_message(mob/user, param)
	if(is_muzzled(user) && !is_miming(user))
		return "<B>\The [user]</B> makes a weak noise. \He frowns."
	return ..()

/decl/emote/human/vocal/gasp
	key = "gasp"
	message = " gasps!"
	message_miming = " appears to be gasping!"
	message_muzzle = " makes a weak noise."

/decl/emote/human/vocal/giggle
	key = "giggle"
	message = " giggles."
	message_miming = " giggles silently!"

/decl/emote/human/vocal/groan
	key = "groan"
	message = " groans!"
	message_miming = " appears to groan!"
	message_muzzle = " makes a loud noise."

/decl/emote/human/vocal/grumble
	key = "grumble"
	message = " grumbles!"

/decl/emote/human/vocal/laugh
	key = "laugh"
	message = " laughs."
	message_miming = " acts out a laugh."

/decl/emote/human/vocal/scream
	key = "scream"
	message = " screams!"
	message_miming = " acts out a scream!"
	message_muzzle = " makes a very loud noise."

/decl/emote/human/vocal/sigh
	key = "sigh"
	message = " sighs."
	message_muzzle = " makes a weak noise."

/decl/emote/human/vocal/sneeze
	key = "sneeze"
	message = " sneezes."
	message_muzzle = " makes a strange noise."

/decl/emote/human/vocal/snore
	key = "snore"
	message = " snores."
	message_miming = " sleeps soundly."

/decl/emote/human/vocal/whimper
	key = "whimper"
	message = " whimpers."
	message_miming = " appears hurt."
	message_muzzle = " makes a weak noise."

/decl/emote/human/vocal/yawn
	key = "yawn"
	message = " yawns."
	message_muzzle = "" // Muzzled humans can't yawn.
