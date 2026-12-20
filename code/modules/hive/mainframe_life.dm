/mob/living/silicon/hive_mainframe/Life()
	. = ..()
	if(stat != DEAD)
		updatehealth()
		if(health <= get_death_health())
			death()
		else
			handle_stuns()
			updateicon() // Our player might have left.
	hud_used?.update_elements()

/mob/living/silicon/hive_mainframe/proc/handle_stuns()
	blinded = paralysis > 0
	if(!paralysis && !stunned)
		stat = CONSCIOUS
		return

	stat = UNCONSCIOUS
	if(paralysis)
		AdjustParalysis(-1)
	if(stunned)
		AdjustStunned(-1)

/mob/living/silicon/hive_mainframe/updatehealth()
	if(status_flags & GODMODE)
		health = maxHealth
		stat = CONSCIOUS
		return
	health = maxHealth - getBruteLoss() - getFireLoss()

// We're destroyed as soon as our health runs out, the same as the rest of the hive's structures.
/mob/living/silicon/hive_mainframe/get_death_health()
	return 0

// We can't ever move or fall over.
/mob/living/silicon/hive_mainframe/update_canmove()
	canmove = FALSE
	return canmove