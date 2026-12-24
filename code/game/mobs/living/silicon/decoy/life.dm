/mob/living/silicon/decoy/handle_regular_status_updates()
	if(health <= CONFIG_GET(/decl/configuration_entry/health_threshold_dead) && stat != DEAD)
		death()