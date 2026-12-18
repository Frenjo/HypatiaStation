/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<SUIT PROCESSING>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
Power use, cooldowns and the self-destruct.
*/

//=======//PROCESS PROCS//=======//

/obj/item/clothing/suit/space/ninja/proc/ntick(mob/living/carbon/human/wearer = affecting)
	set background = BACKGROUND_ENABLED

	//Runs in the background while the suit is initialized.
	spawn while(is_suit_initialized) // When turned off the proc stops.

		//Let's check for some safeties.
		if(isnull(affecting))
			terminate()//Kills the suit and attached objects.
			return
		if(wearer.stat == DEAD) // Covers dying while the suit was still starting up.
			self_destruct()
			return

		if(AI?.stat == DEAD) //If there is an AI and it's ded. Shouldn't happen without purging, could happen.
			if(controller == NINJA_AI_CONTROL)
				ai_return_control() //Return control to ninja if the AI was previously in control.
			killai() //Delete AI.

		//Now let's do the normal processing.
		suit_cooldown = max(0, suit_cooldown - 1)

		var/total_drain = passive_energy_drain //s_cost is the default energy cost each ntick, usually 5.
		if(!kamikaze)
			if(blade_check(wearer))//If there is a blade held in hand.
				total_drain += active_energy_drain
			if(stealth_mode)//If stealth is active.
				total_drain += active_energy_drain
		else
			if(prob(suit_action_delay))//Suit delay is used as probability. May change later.
				wearer.adjustBruteLoss(kamikaze_passive_damage)//Default damage done, usually 1.
			total_drain = kamikaze_energy_drain//kamikaze cost.

		cell.charge -= total_drain
		if(cell.charge <= 0)
			if(kamikaze)
				wearer.say("I DIE TO LIVE AGAIN!")
				CLOSE_BROWSER(wearer, "window=spideros") // Just in case.
				wearer.death()
				return

			cell.charge = 0
			cancel_stealth()

		sleep(1 SECONDS)//Checks every second.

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