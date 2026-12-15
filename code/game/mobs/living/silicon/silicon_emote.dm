/mob/living/silicon/get_emote_paths()
	return ..() + list(
		/decl/emote/synthetic/beep, /decl/emote/synthetic/buzz, /decl/emote/synthetic/buzz2,
		/decl/emote/synthetic/chime, /decl/emote/synthetic/honk, /decl/emote/synthetic/ping,
		/decl/emote/synthetic/sad, /decl/emote/synthetic/warn
	)
