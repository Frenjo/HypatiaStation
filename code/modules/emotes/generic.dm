// Emotes that aren't specific to any type of mob.
/decl/emote/aflap
	key = "aflap"
	message_type = EMOTE_AUDIBLE
	check_restrained = TRUE
	check_miming = TRUE

/decl/emote/aflap/get_output_message(mob/user, param)
	return "<B>\The [user]</B> flaps \his wings ANGRILY!"

/decl/emote/blink
	key = "blink"
	message = " blinks."

/decl/emote/bow
	key = "bow"
	message = " bows."
	accepts_target = TRUE
	target_preposition = "to"
	check_buckled = TRUE

/decl/emote/clap
	key = "clap"
	message = " claps."
	message_type = EMOTE_AUDIBLE
	check_restrained = TRUE
	check_miming = TRUE

/decl/emote/collapse
	key = "collapse"
	message = " collapses!"
	message_type = EMOTE_AUDIBLE
	maximum_stat = UNCONSCIOUS
	check_miming = TRUE

/decl/emote/collapse/do_emote(mob/user, param)
	. = ..()
	if(.)
		user.Paralyse(2)

/decl/emote/dance
	key = "dance"
	message = " dances around happily."
	check_restrained = TRUE

/decl/emote/deathgasp
	key = "deathgasp"
	maximum_stat = DEAD

/decl/emote/deathgasp/get_emote_message(mob/living/user, param)
	return " [user.get_death_message() || /mob/living::death_message]" // Most animals don't have their own.

/decl/emote/drool
	key = "drool"
	message = " drools."

/decl/emote/flap
	key = "flap"
	message_type = EMOTE_AUDIBLE
	check_restrained = TRUE
	check_miming = TRUE

/decl/emote/flap/get_output_message(mob/user, param)
	return "<B>\The [user]</B> flaps \his wings."

/decl/emote/glare
	key = "glare"
	message = " glares."
	accepts_target = TRUE

/decl/emote/gnarl
	key = "gnarl"
	message_type = EMOTE_AUDIBLE
	check_muzzle = TRUE

/decl/emote/gnarl/get_output_message(mob/user, param)
	if(is_muzzled(user))
		return null
	return "<B>\The [user]</B> gnarls and shows \his teeth.."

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
	check_miming = TRUE
	message_miming = " appears to moan!"

/decl/emote/nod
	key = "nod"
	message = " nods."

// For animals.
/decl/emote/nod/head/get_output_message(mob/user, param)
	return "<B>\The [user]</B> nods \his head."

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

/decl/emote/shake
	key = "shake"

/decl/emote/shake/get_output_message(mob/user, param)
	return "<B>\The [user]</B> shakes \his head."

/decl/emote/shiver
	key = "shiver"
	message = " shivers."
	message_type = EMOTE_AUDIBLE
	check_miming = TRUE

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

/decl/emote/sniff
	key = "sniff"
	message = " sniffs."
	message_type = EMOTE_AUDIBLE
	check_miming = TRUE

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

/decl/emote/tail
	key = "tail"

/decl/emote/tail/get_output_message(mob/user, param)
	return "<B>\The [user]</B> waves \his tail."

/decl/emote/twitch
	key = "twitch"
	message = " twitches violently."

/decl/emote/twitch_s
	key = "twitch_s"
	message = " twitches."
