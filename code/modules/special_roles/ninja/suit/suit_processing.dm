/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<SUIT PROCESSING>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
Power use, cooldowns and the self-destruct.
*/

//=======//PROCESS PROCS//=======//

/obj/item/clothing/suit/space/ninja/process()
	if(!is_suit_initialized)
		return PROCESS_KILL
	if(isnull(affecting)) // Kills the suit and attached objects.
		terminate()
		return PROCESS_KILL
	if(affecting.stat == DEAD) // Covers dying while the suit was still starting up.
		self_destruct()
		return PROCESS_KILL

	if(AI?.stat == DEAD) // Shouldn't happen without purging, could happen.
		if(controller == NINJA_AI_CONTROL)
			ai_return_control()
		killai()
	if(isnotnull(hologram) && (isnull(AI) || get_dist(affecting, hologram.loc) > 3))
		clear_hologram()

	drain_power()

// Uses up power for everything that's active, all of the costs are per second.
/obj/item/clothing/suit/space/ninja/proc/drain_power()
	var/total_drain = passive_energy_drain
	if(kamikaze)
		total_drain = kamikaze_energy_drain
		if(prob(suit_action_delay)) // Suit delay is used as probability. May change later.
			affecting.adjustBruteLoss(kamikaze_passive_damage * NINJA_SUIT_PROCESS_SECONDS)
	else
		if(blade_check(affecting))
			total_drain += active_energy_drain
		if(stealth_mode)
			total_drain += active_energy_drain

	cell.charge = max(0, cell.charge - total_drain * NINJA_SUIT_PROCESS_SECONDS)
	if(cell.charge > 0)
		return

	if(kamikaze)
		affecting.say("I DIE TO LIVE AGAIN!")
		global.PCnanoui.close_user_uis(affecting, src) // Just in case.
		affecting.death()
		return
	cancel_stealth()

//=======//SELF-DESTRUCT//=======//

/*
 * self_destruct()
 *
 * Death before dishonour. Called when the wearer dies while the suit is on.
 * The explosion is the same size as the microbomb implant that tgstation's ninjas have.
 */
/obj/item/clothing/suit/space/ninja/proc/self_destruct(gibbed = FALSE)
	set waitfor = FALSE

	if(!is_suit_initialized || self_destructing)
		return
	self_destructing = TRUE
	cancel_stealth()

	var/mob/living/carbon/human/wearer = affecting
	var/turf/epicentre = GET_TURF(wearer)
	message_admins("[key_name_admin(wearer)] died and their ninja suit self-destructed.")
	log_game("[key_name(wearer)] died and their ninja suit self-destructed.")

	sleep(0) // Lets the wearer finish dying first.
	explosion(epicentre, 0, 0, 2, 2)
	terminate()
	if(!gibbed && !GC_DESTROYED(wearer))
		wearer.gib()