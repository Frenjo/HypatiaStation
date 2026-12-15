/mob/living/carbon/monkey/get_emote_paths()
	return ..() + list(
		/decl/emote/blink, /decl/emote/dance, /decl/emote/gnarl,
		/decl/emote/jump, /decl/emote/nod/head, /decl/emote/roll,
		/decl/emote/scratch, /decl/emote/scretch, /decl/emote/sign,
		/decl/emote/sniff, /decl/emote/stare, /decl/emote/sulk,
		/decl/emote/sway, /decl/emote/tail, /decl/emote/monkey/paw,
		/decl/emote/monkey/roar, /decl/emote/monkey/sit, /decl/emote/vocal/cough,
		/decl/emote/vocal/giggle, /decl/emote/vocal/laugh, /decl/emote/vocal/scream,
		/decl/emote/vocal/sneeze, /decl/emote/vocal/snore, /decl/emote/vocal/yawn
	)

/mob/living/carbon/monkey/diona/get_emote_paths()
	return ..() + list(/decl/emote/monkey/chirp)
