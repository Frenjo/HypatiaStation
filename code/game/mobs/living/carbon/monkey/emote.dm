/mob/living/carbon/monkey/get_emote_paths()
	return list(
		/decl/emote/choke, /decl/emote/collapse, /decl/emote/dance,
		/decl/emote/drool, /decl/emote/gasp, /decl/emote/gnarl,
		/decl/emote/jump, /decl/emote/moan, /decl/emote/nod/head,
		/decl/emote/roll, /decl/emote/scratch, /decl/emote/scretch,
		/decl/emote/shake, /decl/emote/shiver, /decl/emote/sign,
		/decl/emote/sulk, /decl/emote/sway, /decl/emote/tail,
		/decl/emote/twitch, /decl/emote/whimper, /decl/emote/monkey/deathgasp,
		/decl/emote/monkey/paw, /decl/emote/monkey/roar, /decl/emote/monkey/sit
	)

/mob/living/carbon/monkey/diona/get_emote_paths()
	return ..() + list(/decl/emote/monkey/chirp)
