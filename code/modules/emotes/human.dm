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

/decl/emote/human/eyebrow
	key = "eyebrow"
	message = " raises an eyebrow."

/decl/emote/human/faint
	key = "faint"
	message = " faints."

/decl/emote/human/faint/can_perform_emote(mob/living/carbon/human/user)
	return ..() && !user.is_sleeping() // Can't faint while asleep.

/decl/emote/human/faint/do_emote(mob/living/carbon/human/user, param)
	. = ..()
	if(.)
		user.AdjustSleeping(10) // Short-short nap.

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

/decl/emote/human/tremble
	key = "tremble"
	message = " trembles in fear!"

/decl/emote/human/wave
	key = "wave"
	message = " waves."

/decl/emote/human/wink
	key = "wink"
	message = " winks."
