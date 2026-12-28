/*	Note from Carnie:
		The way datum/mind stuff works has been changed a lot.
		Minds now represent IC characters rather than following a client around constantly.

	Guidelines for using minds properly:

	-	Never mind.transfer_to(ghost). The var/current and var/original of a mind must always be (or refer to) a mob/living!
		ghost.mind is however used as a reference to the ghost's corpse

	-	When creating a new mob for an existing IC character (e.g. cloning a dead guy or borging a brain of a human)
		the existing mind of the old mob should be transfered to the new mob like so:

			mind.transfer_to(new_mob)

	-	You must not assign key= or ckey= after transfer_to() since the transfer_to transfers the client for you.
		By setting key or ckey explicitly after transfering the mind with transfer_to you will cause bugs like DCing
		the player.

	-	IMPORTANT NOTE 2, if you want a player to become a ghost, use mob.ghostize() It does all the hard work for you.

	-	When creating a new mob which will be a new IC character (e.g. putting a shade in a construct or randomly selecting
		a ghost to become a xeno during an event). Simply assign the key or ckey like you've always done.

			new_mob.key = key

		The Login proc will handle making a new mob for that mobtype (including setting up stuff like mind.name). Simple!
		However if you want that mind to have any special properties like being a traitor etc you will have to do that
		yourself.

*/

/datum/mind
	var/key
	var/name				//replaces mob/var/original_name
	var/mob/living/current
	var/datum/weakref/original	// The body that we started out in. //TODO: remove.not used in any meaningful way ~Carn. First I'll need to tweak the way silicon-mobs handle minds.
	var/active = FALSE

	var/datum/job/assigned_job = null // If a mind doesn't have an assigned job, then it's an off-station antagonist.
	var/job_alt_title = null
	var/in_long_term_storage = FALSE // Whether they've left the round by using a cryopod.

	var/list/special_roles = list() // The typepaths of this mind's special roles. See mind_antagonist.dm.

	var/list/datum/objective/objectives = list()
	var/list/datum/objective/special_verbs = list()

	var/has_been_rev = 0//Tracks if this mind has been a rev or not

	var/datum/faction/faction 			//associated faction
	var/datum/changeling/changeling		//changeling holder

	COOLDOWN_DECLARE(rev_cooldown)

	// the world.time since the mob has been brigged, or -1 if not at all
	var/brigged_since = -1

	//put this here for easier tracking ingame
	var/datum/money_account/initial_account

/datum/mind/New(key)
	src.key = key
	. = ..()

/datum/mind/proc/transfer_to(mob/living/new_character)
	if(!istype(new_character))
		TO_WORLD_LOG("## DEBUG: transfer_to(): Some idiot has tried to transfer_to() a non mob/living mob. Please inform Carn")
	var/mob/living/old_body = current
	if(isnotnull(old_body))			// Remove ourself from our old body's mind variable.
		old_body.mind = null

	new_character.mind?.current = null // Remove any mind currently in our new body's mind variable.

	global.PCnanoui.user_transferred(current, new_character) // transfer active NanoUI instances to new user

	current = new_character		// Link ourself to our new body.
	new_character.mind = src	// And link our new body to ourself.

	for(var/role_path in special_roles)
		var/decl/special_role/role = GET_DECL_INSTANCE(role_path)
		role.on_body_transfer(src, old_body, new_character)

	if(active)
		new_character.key = key		// Now transfer the key to link the client to our new body.
/*
	proc/clear_memory(var/silent = 1)
		var/datum/game_mode/current_mode = ticker.mode

		// remove traitor uplinks
		var/list/L = current.get_contents()
		for (var/t in L)
			if (istype(t, /obj/item/pda))
				if (t:uplink) del(t:uplink)
				t:uplink = null
			else if(isradio(t))
				if (t:traitorradio) del(t:traitorradio)
				t:traitorradio = null
				t:traitor_frequency = 0.0
			else if (istype(t, /obj/item/SWF_uplink) || istype(t, /obj/item/syndicate_uplink))
				if (t:origradio)
					var/obj/item/radio/R = t:origradio
					R.forceMove(current.loc)
					R.traitorradio = null
					R.traitor_frequency = 0.0
				del(t)

		// remove wizards spells
		//If there are more special powers that need removal, they can be procced into here./N
		current.spellremove()

		// clear memory
		memory = ""
		special_role = null

*/