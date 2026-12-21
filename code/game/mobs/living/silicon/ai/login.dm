/mob/living/silicon/ai/Login()	//ThisIsDumb(TM) TODO: tidy this up ¬_¬ ~Carn
	. = ..()

	for_no_type_check(var/obj/effect/rune/rune, GLOBL.rune_list)
		var/image/blood = image(loc = rune)
		blood.override = 1
		client.images.Add(blood)
	regenerate_icons()

	if(stat != DEAD)
		update_status_displays("ai_emotion", "Neutral")
	view_core()