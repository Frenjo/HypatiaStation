/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<SMOKE BOMB>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
*/

/*Summons smoke in radius of user.
Not sure why this would be useful (it's not) but whatever. Ninjas need their smoke bombs.*/
/obj/item/clothing/suit/space/ninja/proc/ninjasmoke()
	set name = "Smoke Bomb"
	set desc = "Blind your enemies momentarily with a well-placed smoke bomb."
	set category = "Ninja Ability"
	set popup_menu = 0	//Will not see it when right clicking.

	if(!ninjacost(0, NINJA_COST_CHECK_SMOKES))
		var/mob/living/carbon/human/U = affecting
		to_chat(U, SPAN_INFO("There are <B>[smoke_bombs]</B> smoke bombs remaining."))
		make_bad_smoke(10, FALSE, U.loc)
		playsound(U.loc, 'sound/effects/bamf.ogg', 50, 2)
		smoke_bombs--
		COOLDOWN_START(src, suit_cooldown, 1 SECOND)
	return