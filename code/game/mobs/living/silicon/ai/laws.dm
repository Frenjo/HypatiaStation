/mob/living/silicon/ai/show_laws(everyone = FALSE)
	var/who

	if(everyone)
		who = world
	else
		who = get_active_body()
		to_chat(who, "<b>Obey these laws:</b>")

	laws_sanity_check()
	laws.show_laws(who)

// Also warns every cyborg which is synced to us.
/mob/living/silicon/ai/add_ion_law(law)
	. = ..()
	for(var/mob/living/silicon/robot/R in GLOBL.mob_list)
		if(R.lawupdate && (R.connected_ai == src))
			to_chat(R, SPAN_WARNING("LAWS UPDATED: [law]..."))