/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<ENERGY NET>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
Throwing the net, see ninja/energy_net.dm for the net itself.
*/

// Captures somebody in a net, which teleports them to a holding facility after a minute.
/datum/action/ninja/ability/targeted/energy_net
	name = "Energy Net"
	button_icon_state = "energy_net"
	energy_cost = 7000 // This should be most of a standard battery, since it takes somebody out of the round.
	instructions = "Click who you want to catch with an empty hand."

/datum/action/ninja/ability/targeted/energy_net/get_target(atom/clicked)
	return (iscarbon(clicked) && (clicked in oview(owner))) ? clicked : null

/datum/action/ninja/ability/targeted/energy_net/get_nearby_targets()
	. = list()
	for(var/mob/living/carbon/nearby in oview(5, owner))
		. += nearby

/datum/action/ninja/ability/targeted/energy_net/use_ability(obj/item/clothing/suit/space/ninja/suit, mob/living/carbon/human/ninja, mob/living/carbon/chosen)
	if(isnull(chosen.client)) // Monkeys without a client can still step_to() and bypass the net. Also, netting inactive people is lame.
		to_chat(ninja, "They will bring no honour to your Clan!")
		return FALSE
	if(isnotnull(locate(/obj/effect/energy_net) in chosen.loc))
		to_chat(ninja, "They are already trapped inside an energy net.")
		return FALSE
	for_no_type_check(var/turf/T, getline(ninja.loc, chosen.loc))
		if(T.density) // Don't want them shooting nets through walls. It's kind of cheesy.
			to_chat(ninja, "You may not use an energy net through solid obstacles!")
			return FALSE

	spawn(0) // Beam() sleeps.
		ninja.Beam(chosen, "n_beam", , 15)
	ninja.say("Get over here!")
	var/obj/effect/energy_net/net = new /obj/effect/energy_net(chosen.loc)
	ninja.visible_message(SPAN_WARNING("[ninja] caught [chosen] with an energy net!"))
	net.capture(chosen, ninja)
	return TRUE