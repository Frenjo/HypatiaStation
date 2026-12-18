/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<SMOKE BOMB>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
*/

// Creates harmful smoke around the ninja.
// Not sure why this would be useful (it's not) but whatever. Ninjas need their smoke bombs.
/datum/action/ninja/ability/smoke_bomb
	name = "Smoke Bomb"
	button_icon_state = "smoke_bomb"
	cooldown = 1 SECOND

/datum/action/ninja/ability/smoke_bomb/get_button_name()
	var/obj/item/clothing/suit/space/ninja/suit = target
	return "[name] ([suit.smoke_bombs] left)"

/datum/action/ninja/ability/smoke_bomb/get_problem()
	. = ..()
	var/obj/item/clothing/suit/space/ninja/suit = target
	if(isnull(.) && suit.smoke_bombs <= 0)
		return "There are no more smoke bombs remaining."

/datum/action/ninja/ability/smoke_bomb/use_ability(obj/item/clothing/suit/space/ninja/suit, mob/living/carbon/human/ninja, atom/chosen)
	suit.smoke_bombs--
	to_chat(ninja, SPAN_INFO("There are <B>[suit.smoke_bombs]</B> smoke bombs remaining."))
	make_bad_smoke(10, FALSE, ninja.loc)
	playsound(ninja.loc, 'sound/effects/bamf.ogg', 50, 2)
	return TRUE