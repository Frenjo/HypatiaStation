// Emotes for monkeys and diona nymphs.
/decl/emote/monkey/chirp
	key = "chirp"
	message = " chirps!"
	message_type = EMOTE_AUDIBLE

	sound_path = 'sound/misc/nymphchirp.ogg'
	sound_volume = 50

/decl/emote/monkey/deathgasp
	key = "deathgasp"
	message = " lets out a faint chimper as it collapses and stops moving..."

/decl/emote/monkey/paw
	key = "paw"
	check_restrained = TRUE

/decl/emote/monkey/paw/get_output_message(mob/user, param)
	return "<B>\The [user]</B> flails \his paw."

/decl/emote/monkey/roar
	key = "roar"
	message = " roars."
	message_type = EMOTE_AUDIBLE
	check_muzzle = TRUE

/decl/emote/monkey/sit
	key = "sit"
	message = " sits down."
