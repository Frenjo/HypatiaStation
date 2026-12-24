/mob/living/silicon/hivebot_mainframe/Life()
	. = ..()
	if(stat != DEAD)
		updatehealth()
		if(health <= get_death_health())
			death()
		else
			check_waking()
			check_for_attacks()
			handle_stuns()
			check_deployed_shell()
			check_viewed_thing()
			recharge_hivebots()
			handle_replacement_hivebot()
			hivebot_hive.update_systems()
			updateicon() // Our player might have left.
	hud_used?.update_elements()

/mob/living/silicon/hivebot_mainframe/death(gibbed)
	if(stat == DEAD)
		return
	move_to_hivebot()
	drop_half_materials(src)
	GET_COMPONENT(node, /datum/component/hivebot_node)
	node.demand = 0
	hivebot_hive.lose_mainframe()
	return ..()

/mob/living/silicon/hivebot_mainframe/proc/handle_stuns()
	blinded = paralysis > 0
	if(!paralysis && !stunned)
		set_stat(CONSCIOUS)
		return

	set_stat(UNCONSCIOUS)
	if(paralysis)
		AdjustParalysis(-1)
	if(stunned)
		AdjustStunned(-1)

/mob/living/silicon/hivebot_mainframe/updatehealth()
	if(has_trait(/decl/trait/godmode))
		health = maxHealth
		set_stat(CONSCIOUS)
		return
	health = maxHealth - getBruteLoss() - getFireLoss()

// We're destroyed as soon as our health runs out, the same as the rest of the hive's structures.
/mob/living/silicon/hivebot_mainframe/get_death_health()
	return 0

// We can't ever move or fall over.
/mob/living/silicon/hivebot_mainframe/update_canmove()
	canmove = FALSE
	return canmove