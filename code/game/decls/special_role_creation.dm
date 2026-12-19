/*
 * Antagonist Creation
 *
 * Every special role with a create_order has a button in the window that admins use to create antagonists.
 */
/decl/special_role
	var/create_order = null // Where the button goes in the window, from lowest to highest.
	var/create_label = null
	var/create_log_name = null // What the admin log says has been spawned.

	var/create_amount = 3 // The most people who can be given this special role at once.
	var/create_prompt = null // What ghosts are asked before they're given this special role, or null if it goes to the crew instead.

// Returns TRUE if this special role is given to ghosts instead of the crew.
/decl/special_role/proc/is_created_from_ghosts()
	return isnotnull(create_prompt)

// Gives this special role to some random candidates. Returns FALSE if nobody got it.
/decl/special_role/proc/create_antagonists()
	. = FALSE
	var/list/mob/candidates = get_creation_candidates()
	for(var/i in 1 to min(length(candidates), create_amount))
		if(create_antagonist(pick_n_take(candidates)))
			. = TRUE

// Gives this special role to the provided candidate, with a new body if they're a ghost.
/decl/special_role/proc/create_antagonist(mob/candidate)
	if(isghost(candidate))
		candidate = create_random_body(candidate)
	return isnotnull(candidate) && setup_by_admin(candidate)

/decl/special_role/proc/get_creation_candidates()
	RETURN_TYPE(/list/mob)

	if(is_created_from_ghosts())
		return poll_ghosts()

	. = list()
	for(var/mob/living/carbon/human/applicant in GLOBL.player_list)
		if(is_creation_candidate(applicant))
			. += applicant

// Returns TRUE if the provided member of the crew is able and willing to be given this special role.
/decl/special_role/proc/is_creation_candidate(mob/living/carbon/human/applicant)
	if(!(applicant.client?.prefs.be_special & role_flag))
		return FALSE
	if(applicant.stat || isnull(applicant.mind))
		return FALSE
	if(applicant.mind.has_special_role(type) || has_restricted_job(applicant.mind))
		return FALSE
	return !is_banned(applicant)

/decl/special_role/proc/is_banned(mob/applicant)
	return jobban_isbanned(applicant, role_type) || jobban_isbanned(applicant, "Syndicate")

// Asks every ghost whether they want this special role, then returns everybody who said yes within 30 seconds.
/decl/special_role/proc/poll_ghosts()
	RETURN_TYPE(/list/mob/dead/ghost)

	var/list/mob/dead/ghost/volunteers = list()
	var/end_time = world.time + 30 SECONDS
	for(var/mob/dead/ghost/ghost in GLOBL.player_list)
		if(is_banned(ghost))
			continue
		spawn(0)
			if(alert(ghost, create_prompt, "Please answer in 30 seconds!", "Yes", "No") == "Yes" && world.time <= end_time)
				volunteers |= ghost
	sleep(30 SECONDS)

	. = list()
	for(var/mob/dead/ghost/ghost in volunteers)
		if(isnotnull(ghost.client)) // They might have left since they answered.
			. += ghost

// Gives the provided ghost a new body with a random appearance.
/decl/special_role/proc/create_random_body(mob/dead/ghost/ghost) // Uses stripped down and bastardized code from respawn character
	RETURN_TYPE(/mob/living/carbon/human)

	if(isnull(ghost?.key))
		return null

	var/mob/living/carbon/human/new_character = new /mob/living/carbon/human(pick(GLOBL.latejoin))
	new_character.gender = pick(MALE, FEMALE)

	var/datum/preferences/appearance = new /datum/preferences()
	appearance.randomize_appearance_for(new_character)
	if(new_character.gender == MALE)
		new_character.real_name = "[pick(GLOBL.first_names_male)] [pick(GLOBL.last_names)]"
	else
		new_character.real_name = "[pick(GLOBL.first_names_female)] [pick(GLOBL.last_names)]"
	new_character.name = new_character.real_name
	new_character.age = rand(17, 45)

	new_character.dna.ready_dna(new_character)
	new_character.key = ghost.key
	return new_character