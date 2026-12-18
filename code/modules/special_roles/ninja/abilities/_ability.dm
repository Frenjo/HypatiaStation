/*
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
+++++++++++++++++++++++++++++++++//                     //+++++++++++++++++++++++++++++++++
===================================SPACE NINJA ABILITIES===================================
___________________________________________________________________________________________
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
The code that the abilities share. Each ability is in its own file in this folder.
*/

//=======//SAFETY CHECK//=======//

/*
X is optional, tells the proc to check for specific stuff. C is also optional.
All the procs here assume that the character is wearing the ninja suit if they are using the procs.
They should, as I have made every effort for that to be the case.
In the case that they are not, I imagine the game will run-time error like crazy.
suit_cooldownown ticks off each second based on the suit recharge proc, in seconds. Default of 1 seconds. Some abilities have no cool down.
*/
/obj/item/clothing/suit/space/ninja/proc/ninjacost(energy_cost = 0, additional_cost = 0)
	var/mob/living/carbon/human/U = affecting
	if((U.stat || U.incorporeal_move) && additional_cost != NINJA_COST_CHECK_ADRENALINE)	//Will not return if user is using an adrenaline booster since you can use them when stat==1.
		to_chat(U, SPAN_WARNING("You must be conscious and solid to do this."))	//It's not a problem of stat==2 since the ninja will explode anyway if they die, see self_destruct().
		return 1
	else if(energy_cost && cell.charge < energy_cost * 10)
		to_chat(U, SPAN_WARNING("Not enough energy."))
		return 1
	switch(additional_cost)
		if(NINJA_COST_CANCEL_STEALTH)
			cancel_stealth()	//Get rid of it.
		if(NINJA_COST_CHECK_SMOKES)
			if(smoke_bombs <= 0)
				to_chat(U, SPAN_WARNING("There are no more smoke bombs remaining."))
				return 1
		if(NINJA_COST_CHECK_ADRENALINE)
			if(adrenaline_boosts <= 0)
				to_chat(U, SPAN_WARNING("You do not have any more adrenaline boosters."))
				return 1
	return (suit_cooldown)	//Returns the value of the variable which counts down to zero.

//=======//TELEPORT GRAB CHECK//=======//

/obj/item/clothing/suit/space/ninja/proc/handle_teleport_grab(turf/T, mob/living/U)
	var/turf/destination = locate(T.x + rand(-1, 1), T.y + rand(-1, 1), T.z)
	if(istype(U.get_active_hand(), /obj/item/grab))//Handles grabbed persons.
		var/obj/item/grab/G = U.get_active_hand()
		G.affecting.forceMove(destination) //variation of position.
	if(istype(U.get_inactive_hand(), /obj/item/grab))
		var/obj/item/grab/G = U.get_inactive_hand()
		G.affecting.forceMove(destination) //variation of position.
	return

//=======//GENERIC VERB MODIFIERS//=======//

/obj/item/clothing/suit/space/ninja/proc/grant_ninja_verbs()
	verbs += /obj/item/clothing/suit/space/ninja/proc/ninjashift
	verbs += /obj/item/clothing/suit/space/ninja/proc/ninjasmoke
	verbs += /obj/item/clothing/suit/space/ninja/proc/ninjaboost
	verbs += /obj/item/clothing/suit/space/ninja/proc/ninjapulse
	verbs += /obj/item/clothing/suit/space/ninja/proc/ninjablade
	verbs += /obj/item/clothing/suit/space/ninja/proc/ninjastar
	verbs += /obj/item/clothing/suit/space/ninja/proc/ninjanet

	is_suit_initialized = TRUE
	slowdown = 0

/obj/item/clothing/suit/space/ninja/proc/remove_ninja_verbs()
	verbs -= /obj/item/clothing/suit/space/ninja/proc/ninjashift
	verbs -= /obj/item/clothing/suit/space/ninja/proc/ninjasmoke
	verbs -= /obj/item/clothing/suit/space/ninja/proc/ninjaboost
	verbs -= /obj/item/clothing/suit/space/ninja/proc/ninjapulse
	verbs -= /obj/item/clothing/suit/space/ninja/proc/ninjablade
	verbs -= /obj/item/clothing/suit/space/ninja/proc/ninjastar
	verbs -= /obj/item/clothing/suit/space/ninja/proc/ninjanet