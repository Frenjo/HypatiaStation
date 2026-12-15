// Emotes for brains inside MMIs.
/decl/emote/brain/alarm
	key = "alarm"
	message = " sounds an alarm."
	message_type = EMOTE_AUDIBLE
	message_self = "You sound an alarm."

/decl/emote/brain/alert
	key = "alert"
	message = " lets out a distressed noise."
	message_type = EMOTE_AUDIBLE
	message_self = "You let out a distressed noise."

/decl/emote/brain/beep
	key = "beep"
	message = " beeps."
	message_type = EMOTE_AUDIBLE
	message_self = "You beep."

/decl/emote/brain/boop
	key = "boop"
	message = " boops."
	message_type = EMOTE_AUDIBLE
	message_self = "You boop."

/decl/emote/brain/flash
	key = "flash"

/decl/emote/brain/flash/get_output_message(mob/user, param)
	return "The lights on <B>\the [user]</B> flash quickly."

/decl/emote/brain/notice
	key = "notice"
	message = " plays a loud tone."
	message_type = EMOTE_AUDIBLE
	message_self = "You play a loud tone."

/decl/emote/brain/whistle
	key = "whistle"
	message = " whistles."
	message_type = EMOTE_AUDIBLE
	message_self = "You whistle."
