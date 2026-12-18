/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<EM BURST>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
*/

//Disables nearby tech equipment.
/obj/item/clothing/suit/space/ninja/proc/ninjapulse()
	set name = "EM Burst (2,000E)"
	set desc = "Disable any nearby technology with a electro-magnetic pulse."
	set category = "Ninja Ability"
	set popup_menu = 0

	var/C = 200
	if(!ninjacost(C)) // EMP's now cost 1,000Energy about 30%
		var/mob/living/carbon/human/U = affecting
		playsound(U.loc, 'sound/effects/EMPulse.ogg', 60, 2)
		empulse(U, 2, 3) //Procs sure are nice. Slightly weaker than wizard's disable tch.
		COOLDOWN_START(src, suit_cooldown, 2 SECONDS)
		cell.use(C * 10)
	return