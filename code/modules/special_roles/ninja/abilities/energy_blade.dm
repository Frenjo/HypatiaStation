/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<ENERGY BLADE>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
*/

//Summons a blade of energy in active hand.
/obj/item/clothing/suit/space/ninja/proc/ninjablade()
	set name = "Energy Blade (500E)"
	set desc = "Create a focused beam of energy in your active hand."
	set category = "Ninja Ability"
	set popup_menu = 0

	var/C = 50
	if(!ninjacost(C)) //Same spawn cost but higher upkeep cost
		var/mob/living/carbon/human/U = affecting
		if(!kamikaze)
			if(!U.get_active_hand() && !istype(U.get_inactive_hand(), /obj/item/melee/energy/blade))
				var/obj/item/melee/energy/blade/W = new()
				spark_system.start()
				playsound(U.loc, "sparks", 50, 1)
				U.put_in_hands(W)
				cell.use(C * 10)
			else
				to_chat(U, SPAN_WARNING("You can only summon one blade. Try dropping an item first."))
		else	//Else you can run around with TWO energy blades. I don't know why you'd want to but cool factor remains.
			if(!U.get_active_hand())
				var/obj/item/melee/energy/blade/W = new()
				U.put_in_hands(W)
			if(!U.get_inactive_hand())
				var/obj/item/melee/energy/blade/W = new()
				U.put_in_inactive_hand(W)
			spark_system.start()
			playsound(U.loc, "sparks", 50, 1)
			COOLDOWN_START(src, suit_cooldown, 1 SECOND)
	return

//=======//BLADE CHECK//=======//

/obj/item/clothing/suit/space/ninja/proc/blade_check(mob/living/carbon/U, X = 1)//Default to checking for blade energy.
	switch(X)
		if(1)
			if(istype(U.get_active_hand(), /obj/item/melee/energy/blade))
				if(cell.charge<=0)//If no charge left.
					U.drop_item()//Blade is dropped from active hand (and deleted).
				else	return 1
			else if(istype(U.get_inactive_hand(), /obj/item/melee/energy/blade))
				if(cell.charge<=0)
					U.swap_hand()//swap hand
					U.drop_item()//drop blade
				else	return 1
		if(2)
			if(istype(U.get_active_hand(), /obj/item/melee/energy/blade))
				U.drop_item()
			if(istype(U.get_inactive_hand(), /obj/item/melee/energy/blade))
				U.swap_hand()
				U.drop_item()
	return 0