/mob/living/silicon/robot/get_emote_paths()
	return ..() + list(
		/decl/emote/aflap, /decl/emote/bow, /decl/emote/clap,
		/decl/emote/flap, /decl/emote/glare, /decl/emote/look,
		/decl/emote/nod, /decl/emote/salute, /decl/emote/stare,
		/decl/emote/twitch, /decl/emote/twitch_s,
		/decl/emote/synthetic/deathgasp, /decl/emote/synthetic/halt, /decl/emote/synthetic/law
	)
