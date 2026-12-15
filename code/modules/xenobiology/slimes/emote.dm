/mob/living/simple/slime/get_emote_paths()
	return ..() + list(
		/decl/emote/shiver, /decl/emote/sway, /decl/emote/moan/slime,
		/decl/emote/slime/bounce, /decl/emote/slime/jiggle, /decl/emote/slime/light,
		/decl/emote/slime/vibrate, /decl/emote/twitch/slime
	)
