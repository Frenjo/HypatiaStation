/*
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
+++++++++++++++++++++++++++++++++//                     //+++++++++++++++++++++++++++++++++
======================================SPACE NINJA SUIT=====================================
___________________________________________________________________________________________
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
The suit itself. The rest of its code is in the other files in this folder.
*/

/obj/item/clothing/suit/space/ninja
	name = "ninja suit"
	desc = "A unique, vaccum-proof suit of nano-enhanced armor designed specifically for Spider Clan assassins."
	icon_state = "s-ninja"

	inv_flags = INV_FLAG_HIDE_JUMPSUIT | INV_FLAG_HIDE_TAIL
	item_state = "s-ninja_suit"

	slowdown = 0
	armor = list(melee = 60, bullet = 50, laser = 30, energy = 15, bomb = 30, bio = 30, rad = 30)
	siemens_coefficient = 0.2
	species_restricted = null //Workaround for spawning alien ninja without internals.

	can_store = list(
		/obj/item/gun, /obj/item/ammo_magazine, /obj/item/ammo_casing,
		/obj/item/melee/baton, /obj/item/handcuffs, /obj/item/tank,
		/obj/item/cell, /obj/item/suit_cooling_unit
	)

		//Important parts of the suit.
	var/mob/living/carbon/affecting = null 				//The wearer.
	var/obj/item/cell/cell						//Starts out with a high-capacity cell using New().
	var/datum/effect/system/spark_spread/spark_system	//To create sparks.
	var/list/reagent_list = list(							//The reagent types which are added to the suit at New().
		/datum/reagent/tricordrazine, /datum/reagent/dexalinp, /datum/reagent/spaceacillin,
		/datum/reagent/dylovene, /datum/reagent/nutriment, /datum/reagent/radium, /datum/reagent/hyronalin
	)

	var/alist/stored_research = alist()			// For stealing station research. /decl/tech/* = level
	var/obj/item/disk/tech/t_disk 	//To copy design onto disk.

		//Other articles of ninja gear worn together, used to easily reference them after initializing.
	var/obj/item/clothing/head/helmet/space/ninja/n_hood
	var/obj/item/clothing/shoes/ninja/n_shoes
	var/obj/item/clothing/gloves/ninja/n_gloves

		//Main function variables.
	/// Is the suit on or off, simple
	var/is_suit_initialized = FALSE
	/// If the suit is on cooldown (tracked in number of ticks).
	/// Can be used to attach different cooldowns to abilities.
	/// Ticks down every second based on suit ntick().
	var/suit_cooldown = 0
	/// Base energy cost each ntick.
	var/passive_energy_drain = 5.0
	/// Additional cost for additional powers active.
	var/active_energy_drain = 25.0
	/// Kamikaze energy cost each ntick.
	var/kamikaze_energy_drain = 200.0
	/// Brute damage potentially done by Kamikaze each ntick.
	var/kamikaze_passive_damage = 1.0
	/// How fast the suit does certain things, lower is faster.
	/// Can be overridden in specific procs. Also determines adverse probability.
	var/suit_action_delay = 40.0
	/// How much reagent is transferred when injecting.
	var/adrenaline_inject_volume = 20.0
	/// How much reagent in total there is.
	var/adrenaline_max_volume = 80.00

		//Support function variables.
	/// Mode of SpiderOS.
	/// This can change so I won't bother listing the modes here (0 is hub).
	/// Check suit_ui.dm for how it all works.
	var/spideros = 0
	/// If stealth mode is on or off
	var/stealth_mode = FALSE
	/// Is the suit busy with a process? Like AI hacking. Used for safety functions.
	var/suit_busy = FALSE
	/// Kamikaze on or off.
	var/kamikaze = FALSE
	/// Some value that increments until it hits [NINJA_KAMIKAZE_UNLOCK] and then allows the user to use Kamikaze.
	var/kamikaze_unlock_tracker = 0
	/// Set once the wearer has died and the suit is about to explode.
	var/self_destructing = FALSE

		//Ability function variables.
	/// Number of starting ninja smoke bombs.
	var/smoke_bombs = 10.0
	/// Number of adrenaline boosters.
	var/adrenaline_boosts = 3.0

		//Onboard AI related variables.
	var/mob/living/silicon/ai/AI	//If there is an AI inside the suit.
	var/obj/item/paicard/pai	//A slot for a pAI device
	var/obj/effect/overlay/hologram	//Is the AI hologram on or off? Visible only to the wearer of the suit. This works by attaching an image to a blank overlay.
	var/flush = 0					//If an AI purge is in progress.
	/// Tracks who is in control of the suit
	var/controller = NINJA_WEARER_CONTROL
	/// The abilities that an AI in control of the suit can trigger. Name on the menu = proc.
	var/static/alist/ai_abilities = alist(
		"Phase Shift (400E)" = /obj/item/clothing/suit/space/ninja/proc/ninjashift,
		"Energy Blade (500E)" = /obj/item/clothing/suit/space/ninja/proc/ninjablade,
		"Energy Star (800E)" = /obj/item/clothing/suit/space/ninja/proc/ninjastar,
		"Energy Net (7,000E)" = /obj/item/clothing/suit/space/ninja/proc/ninjanet,
		"EM Burst (2,000E)" = /obj/item/clothing/suit/space/ninja/proc/ninjapulse,
		"Smoke Bomb" = /obj/item/clothing/suit/space/ninja/proc/ninjasmoke,
		"Adrenaline Boost" = /obj/item/clothing/suit/space/ninja/proc/ninjaboost
	)

//=======//NEW AND DEL//=======//

/obj/item/clothing/suit/space/ninja/New()
	..()
	verbs += /obj/item/clothing/suit/space/ninja/proc/init//suit initialize verb
	verbs += /obj/item/clothing/suit/space/ninja/proc/ai_instruction//for AIs
	verbs += /obj/item/clothing/suit/space/ninja/proc/ai_holo
	//verbs += /obj/item/clothing/suit/space/ninja/proc/display_verb_procs//DEBUG. Doesn't work.
	spark_system = new()//spark initialize
	spark_system.set_up(5, 0, src)
	spark_system.attach(src)

	for_no_type_check(var/decl/tech/T, GET_DECL_SUBTYPE_INSTANCES(/decl/tech)) // Store up on research.
		stored_research[T.type] = T.starting_level

	var/reagent_amount //reagent initialize
	for(var/reagent_id in reagent_list)
		reagent_amount += reagent_id == /datum/reagent/radium ? adrenaline_max_volume + (adrenaline_boosts * adrenaline_inject_volume) : adrenaline_max_volume // AI can inject radium directly.
	reagents = new(reagent_amount)
	reagents.my_atom = src
	for(var/reagent_id in reagent_list)
		reagent_id == /datum/reagent/radium ? reagents.add_reagent(reagent_id, adrenaline_max_volume+(adrenaline_boosts*adrenaline_inject_volume)) : reagents.add_reagent(reagent_id, adrenaline_max_volume)//It will take into account radium used for adrenaline boosting.
	cell = new/obj/item/cell/high//The suit should *always* have a battery because so many things rely on it.
	cell.charge = 9000//Starting charge should not be higher than maximum charge. It leads to problems with recharging.

/obj/item/clothing/suit/space/ninja/Destroy()
	if(isnotnull(affecting))
		CLOSE_BROWSER(affecting, "window=spideros")
		cancel_stealth()
		remove_kamikaze(affecting)
	is_suit_initialized = FALSE // Stops ntick().
	killai() // If there are AIs present when the ninja kicks the bucket.
	clear_hologram()
	QDEL_NULL(spark_system)
	QDEL_NULL(cell)
	QDEL_NULL(t_disk)
	QDEL_NULL(pai)
	affecting = null
	n_hood = null
	n_gloves = null
	n_shoes = null
	return ..()

//Simply deletes all the attachments and self, killing all related procs.
/obj/item/clothing/suit/space/ninja/proc/terminate()
	qdel(n_hood)
	qdel(n_gloves)
	qdel(n_shoes)
	qdel(src)

//=======//GENERAL SUIT PROCS//=======//

/obj/item/clothing/suit/space/ninja/get_examine_text()
	. = ..()
	if(!is_suit_initialized)
		return
	if(controller == NINJA_WEARER_CONTROL)
		. += SPAN_INFO("All systems operational. Current energy capacity: <em>[cell.charge]</em>.")
		if(!kamikaze)
			. += SPAN_INFO("The CLOAK-tech device is <em>[stealth_mode ? "active" : "inactive"]</em>.")
		else
			. += SPAN_DANGER("KAMIKAZE MODE ENGAGED!")
		. += SPAN_INFO("There are <em>[smoke_bombs]</em> smoke bombs remaining.")
		. += SPAN_INFO("There are <em>[adrenaline_boosts]</em> adrenaline boosters remaining.")
	else
		. += SPAN_WARNING("�rr�R �a��a�� No-�-� f��N� 3RR�r")