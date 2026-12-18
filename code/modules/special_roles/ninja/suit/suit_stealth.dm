/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<SUIT STEALTH>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
The CLOAK-tech device.
*/

//=======//SUIT VERBS//=======//

/obj/item/clothing/suit/space/ninja/proc/stealth()
	set name = "Toggle Stealth"
	set desc = "Utilize the internal CLOAK-tech device to activate or deactivate stealth-camo."
	set category = "Ninja Equip"

	if(controller == NINJA_WEARER_CONTROL && !suit_busy)
		toggle_stealth()
	else
		to_chat(affecting, SPAN_WARNING("Stealth does not appear to work!"))
	return

//=======//TOGGLING STEALTH//=======//

/obj/item/clothing/suit/space/ninja/proc/toggle_stealth()
	var/mob/living/carbon/human/U = affecting
	if(stealth_mode)
		cancel_stealth()
	else
		anim(U.loc,U,'icons/mob/mob.dmi',,"cloak",,U.dir)
		stealth_mode = !stealth_mode
		icon_state = U.gender==FEMALE ? "s-ninjasf" : "s-ninjas"
		U.regenerate_icons()	//update their icons
		to_chat(U, SPAN_INFO("You are now invisible to normal detection."))
		for(var/mob/O in oviewers(U))
			O.show_message("[U.name] vanishes into thin air!",1)
		U.invisibility = INVISIBILITY_OBSERVER
	return

/obj/item/clothing/suit/space/ninja/proc/cancel_stealth()
	var/mob/living/carbon/human/U = affecting
	if(stealth_mode)
		spawn(0) // anim() sleeps.
			anim(U.loc,U,'icons/mob/mob.dmi',,"uncloak",,U.dir)
		stealth_mode =! stealth_mode
		to_chat(U, SPAN_INFO("You are now visible."))
		U.invisibility = 0
		for(var/mob/O in oviewers(U))
			O.show_message("[U.name] appears from thin air!",1)
		icon_state = U.gender==FEMALE ? "s-ninjanf" : "s-ninjan"
		U.regenerate_icons()	//update their icons
		return 1
	return 0

//=======//HELPER PROCS//=======//

//Allows the mob to grab a stealth icon.
/mob/proc/NinjaStealthActive(atom/A)//A is the atom which we are using as the overlay.
	invisibility = INVISIBILITY_LEVEL_TWO//Set ninja invis to 2.
	var/icon/opacity_icon = new(A.icon, A.icon_state)
	var/icon/alpha_mask = getIconMask(src)
	var/icon/alpha_mask_2 = new('icons/effects/effects.dmi', "at_shield1")
	alpha_mask.AddAlphaMask(alpha_mask_2)
	opacity_icon.AddAlphaMask(alpha_mask)
	for(var/i = 0, i < 5, i++)//And now we add it as overlays. It's faster than creating an icon and then merging it.
		var/image/I = image("icon" = opacity_icon, "icon_state" = A.icon_state, "layer" = layer + 0.8)//So it's above other stuff but below weapons and the like.
		switch(i)//Now to determine offset so the result is somewhat blurred.
			if(1)
				I.pixel_x -= 1
			if(2)
				I.pixel_x += 1
			if(3)
				I.pixel_y -= 1
			if(4)
				I.pixel_y += 1

		add_overlay(I) // And finally add the overlay.
	add_overlay(image(icon = 'icons/effects/effects.dmi', icon_state = "electricity", layer = layer + 0.9))

//When ninja steal malfunctions.
/mob/proc/NinjaStealthMalf()
	invisibility = 0//Set ninja invis to 0.
	add_overlay(image(icon = 'icons/effects/effects.dmi', icon_state = "electricity", layer = layer + 0.9))
	playsound(loc, 'sound/effects/stealthoff.ogg', 75, 1)