// Emotes made with the mouth, which are silent when miming and muffled when muzzled.
/decl/emote/vocal
	message_type = EMOTE_AUDIBLE
	check_muzzle = TRUE
	message_muzzle = " makes a noise."
	check_miming = TRUE

/decl/emote/vocal/choke
	key = "choke"
	message = " chokes!"
	message_muzzle = " makes a strong noise."

/decl/emote/vocal/choke/get_output_message(mob/user, param)
	if(!is_miming(user))
		return ..()
	return "<B>\The [user]</B> clutches \his throat desperately!"

/decl/emote/vocal/chuckle
	key = "chuckle"
	message = " chuckles."
	message_miming = " appears to chuckle."

/decl/emote/vocal/cough
	key = "cough"
	message = " coughs!"
	message_miming = " appears to cough!"
	message_muzzle = " makes a strong noise."

/decl/emote/vocal/cry
	key = "cry"
	message = " cries."

/decl/emote/vocal/cry/get_output_message(mob/user, param)
	if(is_muzzled(user) && !is_miming(user))
		return "<B>\The [user]</B> makes a weak noise. \He frowns."
	return ..()

/decl/emote/vocal/gasp
	key = "gasp"
	message = " gasps!"
	message_miming = " appears to be gasping!"
	message_muzzle = " makes a weak noise."
	maximum_stat = UNCONSCIOUS

/decl/emote/vocal/giggle
	key = "giggle"
	message = " giggles."
	message_miming = " giggles silently!"

/decl/emote/vocal/groan
	key = "groan"
	message = " groans!"
	message_miming = " appears to groan!"
	message_muzzle = " makes a loud noise."

/decl/emote/vocal/grumble
	key = "grumble"
	message = " grumbles!"

/decl/emote/vocal/laugh
	key = "laugh"
	message = " laughs."
	message_miming = " acts out a laugh."

/decl/emote/vocal/scream
	key = "scream"
	message = " screams!"
	message_miming = " acts out a scream!"
	message_muzzle = " makes a very loud noise."

/decl/emote/vocal/sigh
	key = "sigh"
	message = " sighs."
	message_muzzle = " makes a weak noise."

/decl/emote/vocal/sneeze
	key = "sneeze"
	message = " sneezes."
	message_muzzle = " makes a strange noise."

/decl/emote/vocal/snore
	key = "snore"
	message = " snores."
	message_miming = " sleeps soundly."
	maximum_stat = UNCONSCIOUS

/decl/emote/vocal/whimper
	key = "whimper"
	message = " whimpers."
	message_miming = " appears hurt."
	message_muzzle = " makes a weak noise."

/decl/emote/vocal/yawn
	key = "yawn"
	message = " yawns."
	message_muzzle = "" // Muzzled mobs can't yawn.
