/mob/dead
	density = FALSE
	anchored = TRUE // don't get pushed around

	canmove = FALSE
	stat = DEAD

	universal_speak = TRUE

// You can't damage it.
/mob/dead/get_innate_traits()
	var/static/list/innate_traits = list(/decl/trait/godmode)
	return innate_traits