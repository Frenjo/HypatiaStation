//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:32

/mob/living/brain
	use_me = FALSE // Can't use the me verb, it's a freaking immobile brain
	icon = 'icons/obj/surgery.dmi'
	icon_state = "brain1"

	hud_type = /datum/hud/brain

	emote_stat = UNCONSCIOUS
	death_message = "beeps shrilly as the MMI flatlines!"

	var/obj/item/container = null
	var/brain_type = /obj/item/brain // The typepath of the brain that we came from.
	var/timeofhostdeath = 0
	var/emp_damage = 0 //Handles a type of MMI damage
	var/alert = null

/mob/living/brain/New()
	create_reagents(1000)
	. = ..()

/mob/living/brain/Destroy()
	if(key)				//If there is a mob connected to this thing. Have to check key twice to avoid false death reporting.
		if(stat != DEAD)	//If not dead.
			death(1)	//Brains can die again. AND THEY SHOULD AHA HA HA HA HA HA
		ghostize()		//Ghostize checks for key so nothing else is necessary.
	return ..()

/mob/living/brain/say_understands(mob/other) // Goddamn is this hackish, but this say code is so odd
	if(isAI(other))
		if(!(container && isMMI(container)))
			return FALSE
		else
			return TRUE
	if(istype(other, /mob/living/silicon/decoy))
		if(!(container && isMMI(container)))
			return FALSE
		else
			return TRUE
	if(ispAI(other))
		if(!(container && isMMI(container)))
			return FALSE
		else
			return TRUE
	if(isrobot(other))
		if(!(container && isMMI(container)))
			return FALSE
		else
			return TRUE
	if(ishuman(other) && !other.is_lesser_form())
		return TRUE
	if(isslime(other))
		return TRUE
	return ..()

/mob/living/brain/update_canmove()
	if(in_contents_of(/obj/mecha))
		canmove = TRUE
		use_me = TRUE // If it can move, let it emote
	else
		canmove = FALSE
	return canmove

/mob/living/brain/attack_animal(mob/living/attacker)
	return