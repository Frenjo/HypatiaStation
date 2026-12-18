/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<SUIT START-UP>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
Switching the suit on and off, and locking it onto the wearer.
*/

//=======//SUIT VERBS//=======//

//Verbs link to procs because verb-like procs have a bug which prevents their use if the arguments are not readily referenced.

/obj/item/clothing/suit/space/ninja/proc/init()
	set name = "Initialize Suit"
	set desc = "Initializes the suit for field operation."
	set category = "Ninja Equip"

	ninitialize()
	return

/obj/item/clothing/suit/space/ninja/proc/deinit()
	set name = "De-Initialize Suit"
	set desc = "Begins procedure to remove the suit."
	set category = "Ninja Equip"

	if(controller == NINJA_WEARER_CONTROL && !suit_busy)
		deinitialize()
	else
		to_chat(affecting, SPAN_WARNING("The function did not trigger!"))
	return

//=======//INITIALIZE//=======//

/obj/item/clothing/suit/space/ninja/proc/ninitialize(delay = suit_action_delay, mob/living/carbon/human/U = loc)
	if(U.mind?.has_special_role(SPECIAL_ROLE_NINJA) && !is_suit_initialized && !suit_busy) // Shouldn't be busy... but anything is possible I guess.
		suit_busy = TRUE
		for(var/i = 0, i < 7, i++)
			if(GC_DESTROYED(src))
				return
			switch(i)
				if(0)
					to_chat(U, SPAN_INFO("Now initializing..."))
				if(1)
					if(!lock_suit(U))//To lock the suit onto wearer.
						break
					to_chat(U, "\blue Securing external locking mechanism...<br>Neural-net established.")
				if(2)
					to_chat(U, "\blue Extending neural-net interface...<br>Now monitoring brain wave pattern...")
				if(3)
					if(U.stat==2||U.health<=0)
						to_chat(U, "\red <B>FĆAL �Rr�R</B>: 344--93#�&&21 BR��N |/|/aV� PATT$RN <B>RED</B><br>A-A-aB�rT�NG...")
						unlock_suit()
						break
					lock_suit(U,1)//Check for icons.
					U.regenerate_icons()
					to_chat(U, "\blue Linking neural-net interface...<br>Pattern \green <B>GREEN</B>\blue, continuing operation.")
				if(4)
					to_chat(U, "\blue VOID-shift device status: <B>ONLINE</B>.<br>CLOAK-tech device status: <B>ONLINE</B>.")
				if(5)
					to_chat(U, "\blue Primary system status: <B>ONLINE</B>.<br>Backup system status: <B>ONLINE</B>.<br>Current energy capacity: <B>[cell.charge]</B>.")
				if(6)
					to_chat(U, "\blue All systems operational. Welcome to <B>SpiderOS</B>, [U.real_name].")
					grant_ninja_verbs()
					grant_equip_verbs()
					ntick()
			sleep(delay)
		suit_busy = FALSE
	else
		if(!U.mind?.has_special_role()) // Your run of the mill persons shouldn't know what it is. Or how to turn it on.
			to_chat(U, "You do not understand how this suit functions. Where the heck did it even come from?")
		else if(is_suit_initialized)
			to_chat(U, "\red The suit is already functioning. \black <b>Please report this bug.</b>")
		else
			to_chat(U, "\red <B>ERROR</B>: \black You cannot use this function at this time.")
	return

//=======//DEINITIALIZE//=======//

/obj/item/clothing/suit/space/ninja/proc/deinitialize(delay = suit_action_delay)
	if(affecting == loc && !suit_busy)
		var/mob/living/carbon/human/U = affecting
		if(!is_suit_initialized)
			to_chat(U, "\red The suit is not initialized. \black <b>Please report this bug.</b>")
			return
		if(alert("Are you certain you wish to remove the suit? This will take time and remove all abilities.",,"Yes","No")=="No")
			return
		if(suit_busy || flush)
			to_chat(U, "\red <B>ERROR</B>: \black You cannot use this function at this time.")
			return
		suit_busy = TRUE
		for(var/i = 0, i < 7, i++)
			if(GC_DESTROYED(src))
				return
			switch(i)
				if(0)
					to_chat(U, SPAN_INFO("Now de-initializing..."))
					remove_kamikaze(U)//Shutdowns kamikaze.
					spideros = 0//Spideros resets.
				if(1)
					to_chat(U, "\blue Logging off, [U:real_name]. Shutting down <B>SpiderOS</B>.")
					remove_ninja_verbs()
				if(2)
					to_chat(U, "\blue Primary system status: <B>OFFLINE</B>.<br>Backup system status: <B>OFFLINE</B>.")
				if(3)
					to_chat(U, "\blue VOID-shift device status: <B>OFFLINE</B>.<br>CLOAK-tech device status: <B>OFFLINE</B>.")
					cancel_stealth()//Shutdowns stealth.
				if(4)
					to_chat(U, "\blue Disconnecting neural-net interface...\green<B>Success</B>\blue.")
				if(5)
					to_chat(U, "\blue Disengaging neural-net interface...\green<B>Success</B>\blue.")
				if(6)
					to_chat(U, "\blue Unsecuring external locking mechanism...<br>Neural-net abolished.<br>Operation status: <B>FINISHED</B>.")
					blade_check(U,2)
					remove_equip_verbs()
					unlock_suit()
					U.regenerate_icons()
			sleep(delay)
		suit_busy = FALSE
	return

//=======//HELPER PROCS//=======//

//Randomizes suit parameters.
/obj/item/clothing/suit/space/ninja/proc/randomize_param()
	passive_energy_drain = rand(1, 20)
	active_energy_drain = rand(20, 100)
	kamikaze_energy_drain = rand(100, 500)
	kamikaze_passive_damage = rand(1, 20)
	suit_action_delay = rand(10, 100)
	smoke_bombs = rand(5, 20)
	adrenaline_boosts = rand(1, 7)

//This proc prevents the suit from being taken off.
/obj/item/clothing/suit/space/ninja/proc/lock_suit(mob/living/carbon/human/H, X = 0)
	if(X)//If you want to check for icons.
		icon_state = H.gender == FEMALE ? "s-ninjanf" : "s-ninjan"
		H.gloves.icon_state = "s-ninjan"
		H.gloves.item_state = "s-ninjan"
	else
		if(!H.mind.has_special_role(SPECIAL_ROLE_NINJA))
			to_chat(H, SPAN_WARNING("<B>f�TaL ��RRoR</B>: 382200-*#00C�DE <B>RED</B><br>UNAU�HORIZED US� DET�C���eD<br>CoMM�NCING SUB-R0U�IN3 13...<br>T�RMInATING U-U-US�R..."))
			H.gib()
			return 0
		if(!istype(H.head, /obj/item/clothing/head/helmet/space/ninja))
			to_chat(H, SPAN_WARNING("<B>ERROR</B>: 100113 \black UNABLE TO LOCATE HEAD GEAR<br>ABORTING..."))
			return 0
		if(!istype(H.shoes, /obj/item/clothing/shoes/ninja))
			to_chat(H, SPAN_WARNING("<B>ERROR</B>: 122011 \black UNABLE TO LOCATE FOOT GEAR<br>ABORTING..."))
			return 0
		if(!istype(H.gloves, /obj/item/clothing/gloves/ninja))
			to_chat(H, SPAN_WARNING("<B>ERROR</B>: 110223 \black UNABLE TO LOCATE HAND GEAR<br>ABORTING..."))
			return 0

		affecting = H
		can_remove = FALSE
		slowdown = 0
		n_hood = H.head
		n_hood.can_remove = FALSE
		n_shoes = H.shoes
		n_shoes.can_remove = FALSE
		n_shoes.slowdown--
		n_gloves = H.gloves
		n_gloves.can_remove = FALSE

	return 1

//This proc allows the suit to be taken off.
/obj/item/clothing/suit/space/ninja/proc/unlock_suit()
	affecting = null
	can_remove = TRUE
	slowdown = 1
	icon_state = "s-ninja"
	if(n_hood)//Should be attached, might not be attached.
		n_hood.can_remove = TRUE
	if(n_shoes)
		n_shoes.can_remove = TRUE
		n_shoes.slowdown++
	if(n_gloves)
		n_gloves.icon_state = "s-ninja"
		n_gloves.item_state = "s-ninja"
		n_gloves.can_remove = TRUE
		n_gloves.candrain = 0
		n_gloves.draining = 0

//=======//GENERIC VERB MODIFIERS//=======//

/obj/item/clothing/suit/space/ninja/proc/grant_equip_verbs()
	verbs -= /obj/item/clothing/suit/space/ninja/proc/init
	verbs += /obj/item/clothing/suit/space/ninja/proc/deinit
	verbs += /obj/item/clothing/suit/space/ninja/proc/spideros
	verbs += /obj/item/clothing/suit/space/ninja/proc/stealth
	n_gloves.verbs += /obj/item/clothing/gloves/ninja/proc/toggled

	is_suit_initialized = TRUE

/obj/item/clothing/suit/space/ninja/proc/remove_equip_verbs()
	verbs += /obj/item/clothing/suit/space/ninja/proc/init
	verbs -= /obj/item/clothing/suit/space/ninja/proc/deinit
	verbs -= /obj/item/clothing/suit/space/ninja/proc/spideros
	verbs -= /obj/item/clothing/suit/space/ninja/proc/stealth
	if(n_gloves)
		n_gloves.verbs -= /obj/item/clothing/gloves/ninja/proc/toggled

	is_suit_initialized = FALSE