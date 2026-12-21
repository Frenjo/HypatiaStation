/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<ENERGY BLADE>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
*/

// Creates a blade of energy in the ninja's active hand.
/datum/action/ninja/ability/energy_blade
	name = "Energy Blade"
	button_icon_state = "energy_blade"
	energy_cost = 500

/datum/action/ninja/ability/energy_blade/use_ability(obj/item/clothing/suit/space/ninja/suit, mob/living/carbon/human/ninja, atom/chosen)
	if(isnotnull(ninja.get_active_hand()) || istype(ninja.get_inactive_hand(), /obj/item/melee/energy/blade))
		to_chat(ninja, SPAN_WARNING("You can only summon one blade. Try dropping an item first."))
		return FALSE

	ninja.put_in_hands(new /obj/item/melee/energy/blade())
	suit.spark_system.start()
	playsound(ninja.loc, "sparks", 50, 1)
	return TRUE

// In kamikaze mode you can run around with TWO energy blades. I don't know why you'd want to but cool factor remains.
/datum/action/ninja/ability/energy_blade/kamikaze
	cooldown = 1 SECOND

/datum/action/ninja/ability/energy_blade/kamikaze/use_ability(obj/item/clothing/suit/space/ninja/suit, mob/living/carbon/human/ninja, atom/chosen)
	if(isnull(ninja.get_active_hand()))
		ninja.put_in_active_hand(new /obj/item/melee/energy/blade())
	if(isnull(ninja.get_inactive_hand()))
		ninja.put_in_inactive_hand(new /obj/item/melee/energy/blade())
	suit.spark_system.start()
	playsound(ninja.loc, "sparks", 50, 1)
	return TRUE

// These need the energy to be there but they don't use it.
/datum/action/ninja/ability/energy_blade/kamikaze/pay_costs(obj/item/clothing/suit/space/ninja/suit)
	COOLDOWN_START(suit, suit_cooldown, cooldown)

//=======//BLADE CHECK//=======//

/obj/item/clothing/suit/space/ninja/proc/blade_check(mob/living/carbon/U, X = 1)//Default to checking for blade energy.
	switch(X)
		if(1)
			if(istype(U.get_active_hand(), /obj/item/melee/energy/blade))
				if(cell.charge<=0)//If no charge left.
					U.drop_item()//Blade is dropped from active hand (and deleted).
				else	return TRUE
			else if(istype(U.get_inactive_hand(), /obj/item/melee/energy/blade))
				if(cell.charge<=0)
					U.swap_hand()//swap hand
					U.drop_item()//drop blade
				else	return TRUE
		if(2)
			if(istype(U.get_active_hand(), /obj/item/melee/energy/blade))
				U.drop_item()
			if(istype(U.get_inactive_hand(), /obj/item/melee/energy/blade))
				U.swap_hand()
				U.drop_item()
	return FALSE