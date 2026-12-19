/*
 * Fullscreen Overlays
 */
/atom/movable/screen/fullscreen
	icon = 'icons/hud/screen1_full.dmi'
	screen_loc = "WEST,SOUTH"

// Covers the screen when blinded.
/atom/movable/screen/fullscreen/blind
	name = " "
	icon_state = "blackimageoverlay"
	invisibility = INVISIBILITY_MAXIMUM // Changed blind.layer to blind.invisibility to become compatible with not-2014 BYOND. -Frenjo

/atom/movable/screen/fullscreen/blind/update_status(mob/living/owner)
	invisibility = owner.blinded ? 0 : INVISIBILITY_MAXIMUM

/atom/movable/screen/fullscreen/blind/click_through
	mouse_opacity = FALSE

// This icon is only the size of a tile, so it's repeated to cover the screen.
/atom/movable/screen/fullscreen/blind/ai
	icon = 'icons/hud/screen1.dmi'
	icon_state = "black"
	screen_loc = "1,1 to 15,15"

// Closes in on the screen as the owner gets hurt.
/atom/movable/screen/fullscreen/damage_overlay
	name = "dmg"
	icon_state = "oxydamageoverlay0"
	mouse_opacity = FALSE
	layer = 18.1 // The black screen overlay sets layer to 18 to display it, this one has to be just on top.
	updates_when_dead = TRUE

/atom/movable/screen/fullscreen/damage_overlay/update_status(mob/living/carbon/human/owner)
	cut_overlays()

	if(owner.stat == UNCONSCIOUS)
		// Critical damage passage overlay.
		switch(owner.health)
			if(-20 to -10)
				show_damage("passage1")
			if(-30 to -20)
				show_damage("passage2")
			if(-40 to -30)
				show_damage("passage3")
			if(-50 to -40)
				show_damage("passage4")
			if(-60 to -50)
				show_damage("passage5")
			if(-70 to -60)
				show_damage("passage6")
			if(-80 to -70)
				show_damage("passage7")
			if(-90 to -80)
				show_damage("passage8")
			if(-95 to -90)
				show_damage("passage9")
			if(-INFINITY to -95)
				show_damage("passage10")
		return

	// Oxygen damage overlay.
	switch(owner.oxyloss)
		if(10 to 20)
			show_damage("oxydamageoverlay1")
		if(20 to 25)
			show_damage("oxydamageoverlay2")
		if(25 to 30)
			show_damage("oxydamageoverlay3")
		if(30 to 35)
			show_damage("oxydamageoverlay4")
		if(35 to 40)
			show_damage("oxydamageoverlay5")
		if(40 to 45)
			show_damage("oxydamageoverlay6")
		if(45 to INFINITY)
			show_damage("oxydamageoverlay7")

	// Fire and brute damage overlay. (BSSR)
	var/hurtdamage = owner.getBruteLoss() + owner.getFireLoss() + owner.damageoverlaytemp
	owner.damageoverlaytemp = 0 // We do this so we can detect if someone hits us or not.
	switch(hurtdamage)
		if(10 to 25)
			show_damage("brutedamageoverlay1")
		if(25 to 40)
			show_damage("brutedamageoverlay2")
		if(40 to 55)
			show_damage("brutedamageoverlay3")
		if(55 to 70)
			show_damage("brutedamageoverlay4")
		if(70 to 85)
			show_damage("brutedamageoverlay5")
		if(85 to INFINITY)
			show_damage("brutedamageoverlay6")

/atom/movable/screen/fullscreen/damage_overlay/proc/show_damage(state)
	add_overlay(image(icon, state))

/atom/movable/screen/fullscreen/flash
	name = "flash"
	icon_state = "blank"
	screen_loc = "WEST,SOUTH to EAST,NORTH"
	plane = FULLSCREEN_PLANE

/atom/movable/screen/fullscreen/flash/click_through
	mouse_opacity = FALSE

/atom/movable/screen/fullscreen/flash/ai
	icon = 'icons/hud/screen1.dmi'
	screen_loc = "1,1 to 15,15"
	plane = HUD_PLANE
	layer = 17

/atom/movable/screen/fullscreen/pain
	icon = 'icons/hud/screen1.dmi'
	screen_loc = null