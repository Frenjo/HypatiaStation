/mob/living
	see_invisible = SEE_INVISIBLE_LIVING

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
	var/halloss = 0		//Hallucination damage. 'Fake' damage obtained through hallucinating or the holodeck. Sleeping should cause it to wear off.

	var/hallucination = 0 //Directly affects how long a mob will hallucinate for
	var/list/atom/hallucinations = list() //A list of hallucinated people that try to attack the mob. See /obj/effect/fake_attacker in hallucinations.dm

	var/last_special = 0 //Used by the resist verb, likely used to prevent players from bypassing next_move by logging in/out.

	//Allows mobs to move through dense areas without restriction. For instance, in space or out of holder objects.
	var/incorporeal_move = 0 //0 is off, 1 is normal, 2 is for ninjas.

	var/t_plasma = null
	var/t_oxygen = null
	var/t_sl_gas = null
	var/t_n2 = null

	var/now_pushing = null
	var/mob_bump_flag = 0
	var/mob_swap_flags = 0
	var/mob_push_flags = 0
	var/mob_always_swap = 0

	var/cameraFollow = null

	var/tod = null // Time of death
	var/update_slimes = 1
	var/silent = null 		//Can't talk. Value goes down every life proc.
	var/death_message = "seizes up and falls limp..." // Use get_death_message() to read this, as humans use their species' message instead.
	var/emote_stat = CONSCIOUS // The worst stat that this mob can have and still use emotes.
	var/on_fire = 0 //The "Are we on fire?" var
	var/fire_stacks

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
	var/eye_blind = null	//Carbon
	var/eye_blurry = null	//Carbon
	// ear_deaf would go here when moved.
	var/ear_damage = null	//Carbon

	var/is_dizzy = 0
	var/dizziness = 0	//Carbon
	var/is_jittery = 0
	var/jitteriness = 0	//Carbon

	var/job = null

	var/list/datum/action/actions = null // The actions that this mob has, see /datum/action.

	var/immune_to_ssd = FALSE

	var/drowsyness = 0 //Carbon

	var/losebreath = 0 //Carbon