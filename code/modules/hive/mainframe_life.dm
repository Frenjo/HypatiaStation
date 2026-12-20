/mob/living/silicon/hive_mainframe/Life()
	. = ..()
	if(stat != DEAD)
		updatehealth()
		if(health <= get_death_health())
			death()
		else
			check_for_attacks()
			handle_stuns()
			check_deployed_shell()
			check_viewed_thing()
			recharge_hivebots()
			handle_replacement_hivebot()
			hive.update_systems()
			updateicon() // Our player might have left.
	hud_used?.update_elements()

/mob/living/silicon/hive_mainframe/death(gibbed)
	if(stat == DEAD)
		return
	move_to_hivebot()
	drop_half_materials(src)
	GET_COMPONENT(node, /datum/component/hive_node)
	node.demand = 0
	hive.end_call_early()
	hive.mainframe = null
	return ..()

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