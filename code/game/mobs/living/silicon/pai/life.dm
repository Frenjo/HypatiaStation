/mob/living/silicon/pai/handle_regular_status_updates()
	if(stat == DEAD)
		return

	if(isnotnull(cable))
		if(get_dist(src, cable) > 1)
			visible_message(
				SPAN_NOTICE("\The [cable] rapidly retracts back into its spool."),
				SPAN_NOTICE("Your [cable] rapidly retracts back into its spool."),
				SPAN_INFO("You hear a click and the sound of wire spooling rapidly.")
			)
			qdel(cable)

	if(silence_time)
		if(world.timeofday >= silence_time)
			silence_time = null
			to_chat(src, SPAN_ALIUM("Communication circuit reinitialized. Speech and messaging functionality restored."))

	if(health <= 0)
		death()

/mob/living/silicon/pai/handle_regular_hud_updates()
	if(stat == DEAD)
		return

	regular_hud_updates()

	if(secHUD)
		process_sec_hud(src, 1)

	if(medHUD)
		process_med_hud(src, 1)

/mob/living/silicon/pai/updatehealth()
	if(has_trait(/decl/trait/godmode))
		health = maxHealth
		set_stat(CONSCIOUS)
	else
		health = maxHealth - getBruteLoss() - getFireLoss()