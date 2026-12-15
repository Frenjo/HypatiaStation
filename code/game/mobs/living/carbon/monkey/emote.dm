/mob/living/carbon/monkey/get_emote_paths()
	return list(
		/decl/emote/choke, /decl/emote/collapse, /decl/emote/dance,
		/decl/emote/drool, /decl/emote/gasp, /decl/emote/jump,
		/decl/emote/moan, /decl/emote/roll, /decl/emote/scratch,
		/decl/emote/scretch, /decl/emote/shiver, /decl/emote/sign,
		/decl/emote/sulk, /decl/emote/sway, /decl/emote/twitch,
		/decl/emote/whimper, /decl/emote/nod/monkey, /decl/emote/monkey/deathgasp,
		/decl/emote/monkey/gnarl, /decl/emote/monkey/paw, /decl/emote/monkey/roar,
		/decl/emote/monkey/shake, /decl/emote/monkey/sit, /decl/emote/monkey/tail
	)

/mob/living/carbon/monkey/diona/get_emote_paths()
	return ..() + list(/decl/emote/monkey/chirp)
