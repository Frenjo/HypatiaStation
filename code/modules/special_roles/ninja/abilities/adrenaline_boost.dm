/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<ADRENALINE BOOST>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
*/

/*
 * Wakes the ninja up so they are able to do their thing. Also injects a decent dose of radium.
 * This makes it technically possible to come back from crit, but Life() will knock them out again shortly afterwards.
 */
/datum/action/ninja/ability/adrenaline_boost
	name = "Adrenaline Boost"
	button_icon_state = "adrenaline_boost"
	cooldown = 3 SECONDS

/datum/action/ninja/ability/adrenaline_boost/get_button_name()
	var/obj/item/clothing/suit/space/ninja/suit = target
	return "[name] ([suit.adrenaline_boosts] left)"

// The parent isn't called because this can be used while unconscious.
/datum/action/ninja/ability/adrenaline_boost/get_problem()
	var/obj/item/clothing/suit/space/ninja/suit = target
	if(suit.adrenaline_boosts <= 0)
		return "You do not have any more adrenaline boosters."
	return null

/datum/action/ninja/ability/adrenaline_boost/use_ability(obj/item/clothing/suit/space/ninja/suit, mob/living/carbon/human/ninja, atom/chosen)
	ninja.SetParalysis(0)
	ninja.SetWeakened(0)
	ninja.stat = CONSCIOUS // Otherwise they'd be helpless until the next time that Life() is called.
	suit.adrenaline_boosts--
	show_after_effects(suit, ninja)
	return TRUE

/datum/action/ninja/ability/adrenaline_boost/proc/show_after_effects(obj/item/clothing/suit/space/ninja/suit, mob/living/carbon/human/ninja)
	set waitfor = FALSE

	sleep(3 SECONDS) // Slight delay so that the enemy doesn't immediately know that this was used.
	if(GC_DESTROYED(suit) || GC_DESTROYED(ninja))
		return
	ninja.say(pick("A CORNERED FOX IS MORE DANGEROUS THAN A JACKAL!", "HURT ME MOOORRREEE!", "IMPRESSIVE!"))

	sleep(4 SECONDS)
	if(GC_DESTROYED(suit) || GC_DESTROYED(ninja))
		return
	suit.reagents.reaction(ninja, 2)
	suit.reagents.trans_id_to(ninja, /datum/reagent/radium, suit.adrenaline_inject_volume)
	to_chat(ninja, SPAN_WARNING("You are beginning to feel the after-effect of the injection."))