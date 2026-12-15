// Emotes that aren't specific to any type of mob.
/decl/emote/aflap
	key = "aflap"
	message = " flaps his wings ANGRILY!"
	message_type = EMOTE_AUDIBLE
	check_restrained = TRUE

/decl/emote/blink
	key = "blink"
	message = " blinks."
	maximum_stat = UNCONSCIOUS

/decl/emote/bow
	key = "bow"
	message = " bows."
	accepts_target = TRUE
	target_preposition = "to"
	check_buckled = TRUE

/decl/emote/choke
	key = "choke"
	message = " chokes."
	message_type = EMOTE_AUDIBLE

/decl/emote/clap
	key = "clap"
	message = " claps."
	message_type = EMOTE_AUDIBLE
	check_restrained = TRUE

/decl/emote/collapse
	key = "collapse"
	message = " collapses!"
	message_type = EMOTE_AUDIBLE
	maximum_stat = UNCONSCIOUS

/decl/emote/collapse/do_emote(mob/user, param)
	. = ..()
	if(.)
		user.Paralyse(2)

/decl/emote/dance
	key = "dance"
	message = " dances around happily."
	check_restrained = TRUE

/decl/emote/drool
	key = "drool"
	message = " drools."

/decl/emote/flap
	key = "flap"
	message = " flaps his wings."
	message_type = EMOTE_AUDIBLE
	check_restrained = TRUE

/decl/emote/gasp
	key = "gasp"
	message = " gasps."
	message_type = EMOTE_AUDIBLE

/decl/emote/glare
	key = "glare"
	message = " glares."
	accepts_target = TRUE

/decl/emote/jump
	key = "jump"
	message = " jumps!"

/decl/emote/look
	key = "look"
	message = " looks."
	accepts_target = TRUE

/decl/emote/moan
	key = "moan"
	message = " moans!"
	message_type = EMOTE_AUDIBLE

/decl/emote/nod
	key = "nod"
	message = " nods."

/decl/emote/roll
	key = "roll"
	message = " rolls."
	check_restrained = TRUE

/decl/emote/salute
	key = "salute"
	message = " salutes."
	accepts_target = TRUE
	target_preposition = "to"
	check_buckled = TRUE

/decl/emote/scratch
	key = "scratch"
	message = " scratches."
	check_restrained = TRUE

/decl/emote/scretch
	key = "scretch"
	message = " scretches."
	message_type = EMOTE_AUDIBLE
	check_muzzle = TRUE

/decl/emote/shiver
	key = "shiver"
	message = " shivers."
	message_type = EMOTE_AUDIBLE

/decl/emote/sign
	key = "sign"
	message = " signs."
	parameter_hint = "-#"
	check_restrained = TRUE

/decl/emote/sign/get_emote_message(mob/user, param)
	var/number = text2num(param)
	if(number)
		return " signs the number [number]."
	return ..()

/decl/emote/stare
	key = "stare"
	message = " stares."
	accepts_target = TRUE

/decl/emote/sulk
	key = "sulk"
	message = " sulks down sadly."

/decl/emote/sway
	key = "sway"
	message = " sways around dizzily."

/decl/emote/twitch
	key = "twitch"
	message = " twitches violently."

/decl/emote/twitch_s
	key = "twitch_s"
	message = " twitches."

/decl/emote/whimper
	key = "whimper"
	message = " whimpers."
	message_type = EMOTE_AUDIBLE
	check_muzzle = TRUE
