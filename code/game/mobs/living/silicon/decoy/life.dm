/mob/living/silicon/decoy/handle_regular_status_updates()
	if(health <= CONFIG_GET(/decl/configuration_entry/health_threshold_dead) && stat != DEAD)
		death()

/mob/living/silicon/decoy/updatehealth()
	if(has_trait(/decl/trait/godmode))
		health = maxHealth
		set_stat(CONSCIOUS)
	else
		health = maxHealth - getOxyLoss() - getToxLoss() - getFireLoss() - getBruteLoss()