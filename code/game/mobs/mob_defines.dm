/mob
	density = TRUE
	layer = MOB_LAYER
	animate_movement = SLIDE_STEPS
//	flags = NOREACT
	mouse_drag_pointer = MOUSE_ACTIVE_POINTER

	// The mind attached to this mob.
	var/datum/mind/mind = null

	// Whether this mob is conscious, unconscious or dead.
	var/stat = CONSCIOUS // TODO: Move this to living - Nodrak

	/*A bunch of this stuff really needs to go under their own defines instead of being globally attached to mob.
	A variable should only be globally attached to turfs/objects/whatever, when it is in fact needed as such.
	The current method unnecessarily clusters up the variable list, especially for humans (although rearranging won't really clean it up a lot but the difference will be noticable for other mobs).
	I'll make some notes on where certain variable defines should probably go.
	Changing this around would probably require a good look-over the pre-existing code.
	*/
	var/use_me = TRUE //Allows all mobs to use the me verb by default, will have to manually specify they cannot

	var/computer_id = null
	var/attack_log = list()

	var/obj/machinery/machine = null
	var/other_mobs = null
	var/memory = ""

	var/atom/movable/pulling = null
	var/next_move = null

	var/hand = null

	var/real_name = null
	var/flavor_text = ""

	var/blinded = null

	var/lying = 0
	var/canmove = TRUE
	var/list/languages = list()			// For speaking/listening.
	var/list/speak_emote = list("says")	// Verbs used when speaking. Defaults to 'say' if speak_emote is null.
	var/emote_type = 1		// Define emote default type, 1 for seen emotes, 2 for heard emotes

	var/name_archive //For admin things like possession

	var/timeofdeath = 0.0//Living

	var/shakecamera = 0
	var/a_intent = "help"	//Living

	var/lastKnownIP = null
	var/obj/structure/stool/bed/buckled = null	//Living
	var/datum/storage/s_active = null	//Carbon

	// The typepath of the HUD used by the mob.
	// Must be a subtype of /datum/hud.
	var/hud_type = null

	/*
	 * Equipment Slots
	 */
	var/obj/item/l_hand = null // Living
	var/obj/item/r_hand = null // Living
	var/obj/item/back = null // Human/Monkey
	var/obj/item/clothing/mask/wear_mask = null // Carbon

	var/datum/hud/hud_used = null

	// How many things are being done to us that we could stop by resisting, see do_mob().
	var/times_handled = 0
	// How many times we've stopped them.
	var/times_resisted = 0

	var/list/mapobjs = list()

	var/in_throw_mode = 0

	var/inertia_dir = 0

	var/datum/dna/dna = null	//Carbon

	var/list/mutations = list() //Carbon -- Doohl
	//see: setup.dm for list of mutations

//Wizard mode, but can be used in other modes thanks to the brand new "Give Spell" badmin button
	var/list/spell_list = list()

//Changlings, but can be used in other modes
//	var/obj/effect/proc_holder/changpower/list/power_list = list()

	var/area/lastarea = null

	var/obj/control_object //Used by admins to possess objects. All mobs should have this var

	//Whether or not mobs can understand other mobtypes. These stay in /mob so that ghosts can hear everything.
	var/universal_speak = 0 // Set to 1 to enable the mob to speak to everyone -- TLE
	var/universal_understand = 0 // Set to 1 to enable the mob to understand everyone, not necessarily speak

	var/turf/listed_turf = null  //the current turf being examined in the stat panel