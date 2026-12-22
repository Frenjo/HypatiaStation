/mob/dead
	density = FALSE
	anchored = TRUE // don't get pushed around

	canmove = FALSE
	stat = DEAD

	universal_speak = TRUE

// You can't damage it, and it can read.
/mob/dead/get_innate_traits()
	var/static/list/innate_traits = list(/decl/trait/godmode, /decl/trait/literate)
	return innate_traits