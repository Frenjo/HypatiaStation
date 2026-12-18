/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<SUIT START-UP>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
Switching the suit on and off, and locking it onto the wearer.
*/

//=======//SUIT VERBS//=======//

// Verbs link to procs because verb-like procs have a bug which prevents their use if the arguments are not readily referenced.

/obj/item/clothing/suit/space/ninja/proc/init()
	set name = "Initialize Suit"
	set desc = "Initializes the suit for field operation."
	set category = "Ninja Equip"

	ninitialize()

/obj/item/clothing/suit/space/ninja/proc/deinit()
	set name = "De-Initialize Suit"
	set desc = "Begins procedure to remove the suit."
	set category = "Ninja Equip"

	if(controller != NINJA_WEARER_CONTROL || suit_busy)
		to_chat(affecting, SPAN_WARNING("The function did not trigger!"))
		return
	deinitialize()

//=======//INITIALIZE//=======//

/*
 * ninitialize()
 *
 * Switches the suit on, if the wearer is a ninja who has all of the gear on.
 * The delay is the time between each message.
 */
/obj/item/clothing/suit/space/ninja/proc/ninitialize(delay = suit_action_delay, mob/living/carbon/human/wearer = loc)
	if(!wearer.mind?.has_special_role()) // Your run of the mill persons shouldn't know what it is. Or how to turn it on.
		to_chat(wearer, "You do not understand how this suit functions. Where the heck did it even come from?")
		return
	if(is_suit_initialized)
		to_chat(wearer, SPAN_WARNING("The suit is already functioning. <b>Please report this bug.</b>"))
		return
	if(suit_busy || !wearer.mind.has_special_role(SPECIAL_ROLE_NINJA))
		to_chat(wearer, SPAN_WARNING("<B>ERROR</B>: You cannot use this function at this time."))
		return

	suit_busy = TRUE
	startup_sequence(delay, wearer)
	suit_busy = FALSE

/obj/item/clothing/suit/space/ninja/proc/startup_sequence(delay, mob/living/carbon/human/wearer)
	if(!show_messages(wearer, delay, list(SPAN_INFO("Now initializing..."))))
		return
	if(!lock_suit(wearer))
		return

	if(!show_messages(wearer, delay, list(
		SPAN_INFO("Securing external locking mechanism...<br>Neural-net established."),
		SPAN_INFO("Extending neural-net interface...<br>Now monitoring brain wave pattern...")
	)))
		return
	if(wearer.stat == DEAD || wearer.health <= 0)
		to_chat(wearer, SPAN_WARNING("<B>FĆAL �Rr�R</B>: 344--93#�&&21 BR��N |/|/aV� PATT$RN <B>RED</B><br>A-A-aB�rT�NG..."))
		unlock_suit()
		return

	update_worn_icon()
	if(!show_messages(wearer, delay, list(
		SPAN_INFO("Linking neural-net interface...<br>Pattern <font color='green'><B>GREEN</B></font>, continuing operation."),
		SPAN_INFO("VOID-shift device status: <B>ONLINE</B>.<br>CLOAK-tech device status: <B>ONLINE</B>."),
		SPAN_INFO("Primary system status: <B>ONLINE</B>.<br>Backup system status: <B>ONLINE</B>.<br>Current energy capacity: <B>[cell.charge]</B>.")
	)))
		return
	to_chat(wearer, SPAN_INFO("All systems operational. Welcome to <B>SpiderOS</B>, [wearer.real_name]."))
	turn_on()

//=======//DEINITIALIZE//=======//

/*
 * deinitialize()
 *
 * Switches the suit off and lets the wearer take it off.
 * The delay is the time between each message.
 */
/obj/item/clothing/suit/space/ninja/proc/deinitialize(delay = suit_action_delay)
	if(affecting != loc || suit_busy)
		return
	if(!is_suit_initialized)
		to_chat(affecting, SPAN_WARNING("The suit is not initialized. <b>Please report this bug.</b>"))
		return
	if(alert("Are you certain you wish to remove the suit? This will take time and remove all abilities.", , "Yes", "No") == "No")
		return
	if(!is_suit_initialized || suit_busy || flush)
		to_chat(affecting, SPAN_WARNING("<B>ERROR</B>: You cannot use this function at this time."))
		return

	suit_busy = TRUE
	shutdown_sequence(delay, affecting)
	suit_busy = FALSE

/obj/item/clothing/suit/space/ninja/proc/shutdown_sequence(delay, mob/living/carbon/human/wearer)
	remove_kamikaze(wearer)
	spideros = 0
	if(!show_messages(wearer, delay, list(SPAN_INFO("Now de-initializing..."))))
		return

	remove_ninja_verbs()
	if(!show_messages(wearer, delay, list(
		SPAN_INFO("Logging off, [wearer.real_name]. Shutting down <B>SpiderOS</B>."),
		SPAN_INFO("Primary system status: <B>OFFLINE</B>.<br>Backup system status: <B>OFFLINE</B>.")
	)))
		return

	cancel_stealth()
	if(!show_messages(wearer, delay, list(
		SPAN_INFO("VOID-shift device status: <B>OFFLINE</B>.<br>CLOAK-tech device status: <B>OFFLINE</B>."),
		SPAN_INFO("Disconnecting neural-net interface...<font color='green'><B>Success</B></font>."),
		SPAN_INFO("Disengaging neural-net interface...<font color='green'><B>Success</B></font>.")
	)))
		return
	to_chat(wearer, SPAN_INFO("Unsecuring external locking mechanism...<br>Neural-net abolished.<br>Operation status: <B>FINISHED</B>."))
	turn_off()

//=======//HELPER PROCS//=======//

// Shows the wearer each of the messages, waiting after every one.
// Returns FALSE if the suit or its wearer were destroyed in the meantime.
/obj/item/clothing/suit/space/ninja/proc/show_messages(mob/living/carbon/human/wearer, delay, list/messages)
	for(var/message in messages)
		to_chat(wearer, message)
		sleep(delay)
		if(GC_DESTROYED(src) || GC_DESTROYED(wearer))
			return FALSE
	return TRUE

// Gives the wearer their abilities and starts using power.
/obj/item/clothing/suit/space/ninja/proc/turn_on()
	is_suit_initialized = TRUE
	grant_ninja_verbs()
	grant_equip_verbs()
	START_PROCESSING(PCobj, src)

// Takes the wearer's abilities away and lets them take the suit off.
/obj/item/clothing/suit/space/ninja/proc/turn_off()
	is_suit_initialized = FALSE
	STOP_PROCESSING(PCobj, src)
	clear_hologram()
	blade_check(affecting, 2)
	remove_ninja_verbs()
	remove_equip_verbs()
	unlock_suit()

// Randomizes suit parameters.
/obj/item/clothing/suit/space/ninja/proc/randomize_param()
	passive_energy_drain = rand(1, 20)
	active_energy_drain = rand(20, 100)
	kamikaze_energy_drain = rand(100, 500)
	kamikaze_passive_damage = rand(1, 20)
	suit_action_delay = rand(10, 100)
	smoke_bombs = rand(5, 20)
	adrenaline_boosts = rand(1, 7)

// Prevents the suit and the rest of the gear from being taken off.
// Returns FALSE if something is missing.
/obj/item/clothing/suit/space/ninja/proc/lock_suit(mob/living/carbon/human/wearer)
	if(!wearer.mind.has_special_role(SPECIAL_ROLE_NINJA))
		to_chat(wearer, SPAN_WARNING("<B>f�TaL ��RRoR</B>: 382200-*#00C�DE <B>RED</B><br>UNAU�HORIZED US� DET�C���eD<br>CoMM�NCING SUB-R0U�IN3 13...<br>T�RMInATING U-U-US�R..."))
		wearer.gib()
		return FALSE
	if(wearer.wear_suit != src)
		to_chat(wearer, SPAN_WARNING("<B>ERROR</B>: 100221 UNABLE TO LOCATE BODY<br>ABORTING..."))
		return FALSE
	if(!istype(wearer.head, /obj/item/clothing/head/helmet/space/ninja))
		to_chat(wearer, SPAN_WARNING("<B>ERROR</B>: 100113 UNABLE TO LOCATE HEAD GEAR<br>ABORTING..."))
		return FALSE
	if(!istype(wearer.shoes, /obj/item/clothing/shoes/ninja))
		to_chat(wearer, SPAN_WARNING("<B>ERROR</B>: 122011 UNABLE TO LOCATE FOOT GEAR<br>ABORTING..."))
		return FALSE
	if(!istype(wearer.gloves, /obj/item/clothing/gloves/ninja))
		to_chat(wearer, SPAN_WARNING("<B>ERROR</B>: 110223 UNABLE TO LOCATE HAND GEAR<br>ABORTING..."))
		return FALSE

	affecting = wearer
	can_remove = FALSE
	slowdown = 0
	n_hood = wearer.head
	n_hood.can_remove = FALSE
	n_shoes = wearer.shoes
	n_shoes.can_remove = FALSE
	n_shoes.slowdown--
	n_gloves = wearer.gloves
	n_gloves.can_remove = FALSE
	return TRUE

// Allows the suit and the rest of the gear to be taken off.
/obj/item/clothing/suit/space/ninja/proc/unlock_suit()
	can_remove = TRUE
	slowdown = 1
	icon_state = "s-ninja"
	if(isnotnull(n_hood)) // Should be attached, might not be attached.
		n_hood.can_remove = TRUE
		n_hood = null
	if(isnotnull(n_shoes))
		n_shoes.can_remove = TRUE
		n_shoes.slowdown++
		n_shoes = null
	if(isnotnull(n_gloves))
		n_gloves.icon_state = "s-ninja"
		n_gloves.item_state = "s-ninja"
		n_gloves.can_remove = TRUE
		n_gloves.candrain = FALSE
		n_gloves.draining = FALSE
		n_gloves = null
	affecting?.regenerate_icons()
	affecting = null

// Updates how the suit and gloves look on the wearer, depending on the suit's mode.
/obj/item/clothing/suit/space/ninja/proc/update_worn_icon()
	var/mode = "n"
	if(kamikaze)
		mode = "k"
	else if(stealth_mode)
		mode = "s"
	icon_state = "s-ninja[mode][affecting.gender == FEMALE ? "f" : ""]"
	if(isnotnull(n_gloves))
		n_gloves.icon_state = "s-ninja[kamikaze ? "k" : "n"]"
		n_gloves.item_state = n_gloves.icon_state
	affecting.regenerate_icons()

//=======//GENERIC VERB MODIFIERS//=======//

/obj/item/clothing/suit/space/ninja/proc/grant_equip_verbs()
	verbs -= /obj/item/clothing/suit/space/ninja/proc/init
	verbs += /obj/item/clothing/suit/space/ninja/proc/deinit
	verbs += /obj/item/clothing/suit/space/ninja/proc/spideros
	verbs += /obj/item/clothing/suit/space/ninja/proc/stealth
	n_gloves.verbs += /obj/item/clothing/gloves/ninja/proc/toggled

/obj/item/clothing/suit/space/ninja/proc/remove_equip_verbs()
	verbs += /obj/item/clothing/suit/space/ninja/proc/init
	verbs -= /obj/item/clothing/suit/space/ninja/proc/deinit
	verbs -= /obj/item/clothing/suit/space/ninja/proc/spideros
	verbs -= /obj/item/clothing/suit/space/ninja/proc/stealth
	n_gloves?.verbs -= /obj/item/clothing/gloves/ninja/proc/toggled