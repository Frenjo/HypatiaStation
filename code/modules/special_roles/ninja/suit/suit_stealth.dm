/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<SUIT STEALTH>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
The CLOAK-tech device.
*/

//=======//SUIT ACTION//=======//

/datum/action/ninja/stealth
	name = "Toggle Stealth"
	button_icon_state = "stealth"

/datum/action/ninja/stealth/is_active()
	var/obj/item/clothing/suit/space/ninja/suit = target
	return suit.stealth_mode

/datum/action/ninja/stealth/get_problem()
	var/obj/item/clothing/suit/space/ninja/suit = target
	if(suit.controller != NINJA_WEARER_CONTROL || suit.suit_busy)
		return "Stealth does not appear to work!"
	return null

/datum/action/ninja/stealth/trigger()
	. = ..()
	if(!.)
		return
	var/obj/item/clothing/suit/space/ninja/suit = target
	suit.toggle_stealth()

//=======//TOGGLING STEALTH//=======//

/obj/item/clothing/suit/space/ninja/proc/toggle_stealth()
	if(stealth_mode)
		cancel_stealth()
		return

	// This sleeps until the animation is over, so make sure that the suit can still cloak afterwards.
	anim(affecting.loc, affecting, 'icons/mob/mob.dmi', , "cloak", , affecting.dir)
	if(!is_suit_initialized || stealth_mode || kamikaze)
		return

	stealth_mode = TRUE
	update_worn_icon()
	affecting.visible_message(
		"[affecting.name] vanishes into thin air!",
		SPAN_INFO("You are now invisible to normal detection.")
	)
	affecting.invisibility = INVISIBILITY_OBSERVER
	update_actions()

// Returns TRUE if the suit was cloaked.
/obj/item/clothing/suit/space/ninja/proc/cancel_stealth()
	if(!stealth_mode)
		return FALSE

	stealth_mode = FALSE
	var/mob/living/carbon/human/wearer = affecting // In case that the suit is being deleted.
	spawn(0) // anim() sleeps.
		anim(wearer.loc, wearer, 'icons/mob/mob.dmi', , "uncloak", , wearer.dir)
	affecting.invisibility = 0
	update_worn_icon()
	affecting.visible_message(
		"[affecting.name] appears from thin air!",
		SPAN_INFO("You are now visible.")
	)
	update_actions()
	return TRUE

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