/mob/living
	see_invisible = SEE_INVISIBLE_LIVING
	hud_type = /datum/hud/basic

	//Health and life related vars
	var/maxHealth = 100 //Maximum health that should be possible.
	var/health = 100 	//A mob's health

	var/stealth = 0 // Moved this here to make huds work.
	var/hud_updateflag = 0

	//Damage related vars, NOTE: THESE SHOULD ONLY BE MODIFIED BY PROCS
	var/bruteloss = 0.0	//Brutal damage caused by brute force (punching, being clubbed by a toolbox ect... this also accounts for pressure damage)
	var/oxyloss = 0.0	//Oxygen depravation damage (no air in lungs)
	var/toxloss = 0.0	//Toxic damage caused by being poisoned or radiated
	var/fireloss = 0.0	//Burn damage caused by being way too hot, too cold or burnt.
	var/cloneloss = 0	//Damage caused by being cloned or ejected from the cloner early. slimes also deal cloneloss damage to victims
	var/brainloss = 0	//'Retardation' damage caused by someone hitting you in the head with a bible or being infected with brainrot.

	var/list/atom/hallucinations = list() //A list of hallucinated people that try to attack the mob. See /obj/effect/fake_attacker in hallucinations.dm

	var/last_special = 0 //Used by the resist verb, likely used to prevent players from bypassing next_move by logging in/out.

	//Allows mobs to move through dense areas without restriction. For instance, in space or out of holder objects.
	var/incorporeal_move = 0 //0 is off, 1 is normal, 2 is for ninjas.

	var/now_pushing = null
	var/mob_bump_flag = 0
	var/mob_swap_flags = 0
	var/mob_push_flags = 0
	var/mob_always_swap = 0

	var/cameraFollow = null

	var/tod = null // Time of death
	var/update_slimes = 1
	var/death_message = "seizes up and falls limp..." // Use get_death_message() to read this, as humans use their species' message instead.
	var/emote_stat = CONSCIOUS // The worst stat that this mob can have and still use emotes.
	var/on_fire = 0 //The "Are we on fire?" var
	var/fire_stacks
	var/fire_burnout = 0.5 // How many of our fire stacks burn away every time Life() is called while we're on fire.

	// Putting these here for attack_animal().
	var/melee_damage_lower = 0
	var/melee_damage_upper = 0
	var/melee_damage_type = BRUTE
	var/attacktext = "attacks"
	var/attack_sound = null
	var/friendly = "nuzzles"
	var/wall_smash = 0

	/*
	 * All below were moved from /mob.
	 * These need to be sorted eventually.
	 */
	var/ear_damage = null	//Carbon
	var/blinded = null // Whether we can't see at the moment, this gets worked out again by every Life().

	var/job = null

	var/list/spell_list = list() // The spells that we can cast, admins can add these with the "Give Spell" verb.
	var/list/datum/action/actions = null // The actions that this mob has, see /datum/action.

	var/immune_to_ssd = FALSE

	var/losebreath = 0 //Carbon

	// Our diseases, and what we're immune to.
	var/list/datum/disease/viruses = list() // replaces var/datum/disease/virus
	var/datum/disease/virus = null
	var/list/resistances = list()

	// The state that our body is in.
	var/bodytemperature = 310.055	//98.7 F
	var/radiation = 0.0
	var/disabilities = 0

	var/datum/dna/dna = null // Only carbons have any.
	var/list/mutations = list() // Use has_mutation() to check these when we might not be a living mob.
	var/list/active_genes = list()
	var/status_flags = CANSTUN|CANWEAKEN|CANPARALYSE|CANPUSH	//bitflags defining which status effects can be inflicted (replaces canweaken, canstun, etc)
	var/unacidable = 0
	var/monkeyizing = null // Whether we're in the middle of turning into something else.
	var/suiciding = 0
	var/coughedtime = null
	var/current_size = RESIZE_DEFAULT_SIZE // Changed with update_transform(resize).

	// These decide whether we can stand up and move around, see update_canmove().
	var/canmove = TRUE
	var/lying = 0
	var/lying_prev = 0
	var/resting = 0
	var/can_rest = FALSE // Whether we can lie down when we want to, which also decides if simple creatures have a button for it.
	var/obj/structure/stool/bed/buckled = null
	var/has_limbs = 1 //Whether this mob have any limbs he can move with
	var/can_stand = 1 //Whether this mob have ability to stand
	var/captured = 0 //Functionally, should give the same effect as being buckled into a chair when true.
	var/list/grabbed_by = list()
	var/atom/movable/pulling = null // What we're dragging along behind us, see start_pulling().
	var/update_icon = 1 //Set to 1 to trigger update_icons() at the next life() call

	var/decl/move_intent/move_intent
	var/list/move_intents = list(
		/decl/move_intent/run,
		/decl/move_intent/walk
	)

	// Things which are stuck in us.
	var/list/pinned = list()			// List of things pinning this creature to walls (see living_defense.dm)
	var/list/embedded = list()			// Embedded items, since simple mobs don't have organs.

	// What we're wearing. Not everything can wear these, see get_inventory_slots().
	var/obj/item/back = null
	var/obj/item/clothing/mask/wear_mask = null

	var/obj/item/tank/internal = null // The tank that we're breathing from.

	var/voice_name = "unidentifiable voice"
	var/list/factions = list("neutral") //Used for checking whether hostile simple animals will attack you, possibly more stuff later
	var/lastattacker = null
	var/mob/living/carbon/LAssailant = null // The last mob/living/carbon to push/drag/grab this mob (mostly used by slimes friend recognition).