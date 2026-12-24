// Only damage to our parts counts, which is always one of these.
/mob/living/silicon/robot/get_total_damage()
	return getBruteLoss() + getFireLoss()

// Returns the health that we have to be below to lose the use of our modules.
/mob/living/silicon/robot/proc/get_critical_health()
	return CONFIG_GET(/decl/configuration_entry/health_threshold_crit)

/mob/living/silicon/robot/getBruteLoss()
	. = 0
	for(var/V in components)
		var/datum/robot_component/C = components[V]
		if(C.installed != ROBOT_COMPONENT_UNINSTALLED)
			. += C.brute_damage

/mob/living/silicon/robot/getFireLoss()
	. = 0
	for(var/V in components)
		var/datum/robot_component/C = components[V]
		if(C.installed != ROBOT_COMPONENT_UNINSTALLED)
			. += C.electronics_damage

/mob/living/silicon/robot/adjustBruteLoss(amount)
	if(amount > 0)
		take_overall_damage(amount, 0)
	else
		heal_overall_damage(-amount, 0)

/mob/living/silicon/robot/adjustFireLoss(amount)
	if(amount > 0)
		take_overall_damage(0, amount)
	else
		heal_overall_damage(0, -amount)

/mob/living/silicon/robot/proc/get_damaged_components(brute, burn, destroyed = 0)
	RETURN_TYPE(/list/datum/robot_component)

	. = list()
	for(var/V in components)
		var/datum/robot_component/C = components[V]
		if(C.installed == ROBOT_COMPONENT_INSTALLED || (C.installed == ROBOT_COMPONENT_BROKEN && destroyed))
			if((brute && C.brute_damage) || (burn && C.electronics_damage) || (!C.toggled) || (!C.powered && C.toggled))
				. += C

/mob/living/silicon/robot/proc/get_damageable_components()
	RETURN_TYPE(/list/datum/robot_component)

	. = list()
	for(var/V in components)
		var/datum/robot_component/C = components[V]
		if(C.installed == ROBOT_COMPONENT_INSTALLED)
			. += C

/mob/living/silicon/robot/proc/get_armour()
	if(!length(components))
		return 0
	var/datum/robot_component/C = components[ROBOT_SLOT_ARMOUR]
	if(C.installed == ROBOT_COMPONENT_INSTALLED)
		return C
	return 0

/mob/living/silicon/robot/heal_organ_damage(brute, burn)
	var/list/datum/robot_component/parts = get_damaged_components(brute, burn)
	if(!length(parts))
		return
	var/datum/robot_component/picked = pick(parts)
	picked.heal_damage(brute, burn)
	updatehealth()

/mob/living/silicon/robot/take_organ_damage(brute = 0, burn = 0, sharp = FALSE, edge = FALSE)
	if(has_trait(/decl/trait/godmode))
		return
	var/list/datum/robot_component/parts = get_damageable_components()
	if(!length(parts))
		return

	var/damage_multiplier = absorb_with_shield(brute, burn)
	var/datum/robot_component/picked = get_armour() || pick(parts)
	picked.take_damage(brute * damage_multiplier, burn * damage_multiplier, sharp, edge)
	updatehealth()

/mob/living/silicon/robot/heal_overall_damage(brute, burn)
	var/list/datum/robot_component/parts = get_damaged_components(brute, burn)

	while(length(parts) && (brute > 0 || burn > 0))
		var/datum/robot_component/picked = pick(parts)

		var/brute_was = picked.brute_damage
		var/burn_was = picked.electronics_damage

		picked.heal_damage(brute,burn)

		brute -= (brute_was-picked.brute_damage)
		burn -= (burn_was-picked.electronics_damage)

		parts -= picked
	updatehealth()

/mob/living/silicon/robot/take_overall_damage(brute = 0, burn = 0, sharp = FALSE, edge = FALSE, used_weapon = null)
	if(has_trait(/decl/trait/godmode))
		return	//godmode
	var/list/datum/robot_component/parts = get_damageable_components()

	var/damage_multiplier = absorb_with_shield(brute, burn)
	brute *= damage_multiplier
	burn *= damage_multiplier

	var/datum/robot_component/armour/armour = get_armour()
	if(armour)
		armour.take_damage(brute, burn, sharp, edge)
		updatehealth()
		return

	while(length(parts) && (brute > 0 || burn > 0))
		var/datum/robot_component/picked = pick(parts)

		var/brute_was = picked.brute_damage
		var/burn_was = picked.electronics_damage

		picked.take_damage(brute, burn, sharp, edge)

		brute -= (picked.brute_damage - brute_was)
		burn -= (picked.electronics_damage - burn_was)

		parts -= picked
	updatehealth()

// Combat shielding absorbs some of the damage into our cell, depending on its power setting.
// Returns how much of the damage still gets through, from 0 to 1.
/mob/living/silicon/robot/proc/absorb_with_shield(brute, burn)
	var/obj/item/robot_module/combat_shield/shield = module_active
	if(!istype(shield) || isnull(cell))
		return 1

	cell.charge -= (brute + burn) * shield.shield_level * 100
	if(cell.charge <= 0)
		cell.charge = 0
		to_chat(src, SPAN_WARNING("Your shield has overloaded!"))
		return 1
	to_chat(src, SPAN_WARNING("Your shield absorbs some of the impact!"))
	return 1 - shield.shield_level