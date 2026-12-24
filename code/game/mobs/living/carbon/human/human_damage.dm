//Updates the mob's health from organs and mob damage variables
/mob/living/carbon/human/updatehealth()
	if(has_trait(/decl/trait/godmode))
		health = species.total_health
		set_stat(CONSCIOUS)
		return
	var/total_burn	= 0
	var/total_brute	= 0
	for(var/obj/item/organ/external/O in organs)	//hardcoded to streamline things a bit
		total_brute	+= O.brute_dam
		total_burn	+= O.burn_dam

	var/oxy_l = (HAS_SPECIES_FLAGS(species, SPECIES_FLAG_NO_BREATHE) ? 0 : getOxyLoss())
	var/tox_l = (HAS_SPECIES_FLAGS(species, SPECIES_FLAG_NO_POISON) ? 0 : getToxLoss())
	var/clone_l = getCloneLoss()

	health = species.total_health - oxy_l - tox_l - clone_l - total_burn - total_brute
	//TODO: fix husking
	if(((species.total_health - total_burn) < CONFIG_GET(/decl/configuration_entry/health_threshold_dead)) && stat == DEAD)
		ChangeToHusk()
	return

/mob/living/carbon/human/getBrainLoss()
	var/res = brainloss
	var/obj/item/organ/internal/sponge = get_organ_by_function(/decl/organ_function/thought)
	if(sponge?.is_bruised())
		res += 20
	if(sponge?.is_broken())
		res += 50
	res = min(res,maxHealth*2)
	return res

//These procs fetch a cumulative total damage from all organs
/mob/living/carbon/human/getBruteLoss()
	var/amount = 0
	for(var/obj/item/organ/external/O in organs)
		amount += O.brute_dam
	return amount

/mob/living/carbon/human/getFireLoss()
	var/amount = 0
	for(var/obj/item/organ/external/O in organs)
		amount += O.burn_dam
	return amount

// Returns TRUE if our limbs apply our species' damage modifiers by themselves, so that nothing else applies them too.
/mob/living/carbon/human/proc/limbs_modify_damage()
	return isnotnull(species) && HAS_SPECIES_FLAGS(species, SPECIES_FLAG_IS_SYNTHETIC)

// These both return the provided amount of damage, or healing if it's negative, after our species has changed it.
/mob/living/carbon/human/proc/modify_brute(amount)
	if(amount > 0 && limbs_modify_damage())
		return amount
	return amount * (species?.brute_mod || 1)

/mob/living/carbon/human/proc/modify_burn(amount)
	if(amount > 0 && limbs_modify_damage())
		return amount
	return amount * (species?.burn_mod || 1)

/mob/living/carbon/human/adjustBruteLoss(amount)
	amount = modify_brute(amount)

	if(amount > 0)
		take_overall_damage(amount, 0)
	else
		heal_overall_damage(-amount, 0)

	BITSET(hud_updateflag, HEALTH_HUD)

/mob/living/carbon/human/adjustFireLoss(amount)
	amount = modify_burn(amount)

	if(amount > 0)
		take_overall_damage(0, amount)
	else
		heal_overall_damage(0, -amount)

	BITSET(hud_updateflag, HEALTH_HUD)

/mob/living/carbon/human/proc/adjustBruteLossByPart(amount, organ_name, obj/damage_source = null)
	amount = modify_brute(amount)

	if(organ_name in organs_by_name)
		var/obj/item/organ/external/O = get_organ(organ_name)

		if(amount > 0)
			O.take_damage(amount, 0, sharp = is_sharp(damage_source), edge = has_edge(damage_source), used_weapon = damage_source)
		else
			//if you don't want to heal robot organs, they you will have to check that yourself before using this proc.
			O.heal_damage(-amount, 0, internal = 0, robo_repair = (O.status & ORGAN_ROBOT))

	BITSET(hud_updateflag, HEALTH_HUD)

/mob/living/carbon/human/proc/adjustFireLossByPart(amount, organ_name, obj/damage_source = null)
	amount = modify_burn(amount)

	if (organ_name in organs_by_name)
		var/obj/item/organ/external/O = get_organ(organ_name)

		if(amount > 0)
			O.take_damage(0, amount, sharp=is_sharp(damage_source), edge = has_edge(damage_source), used_weapon = damage_source)
		else
			//if you don't want to heal robot organs, they you will have to check that yourself before using this proc.
			O.heal_damage(0, -amount, internal = 0, robo_repair = (O.status & ORGAN_ROBOT))

	BITSET(hud_updateflag, HEALTH_HUD)

// Hulks can't be stopped by anything except for falling asleep.
/mob/living/carbon/human/is_immune_to_status_effect(effect_type)
	if((MUTATION_HULK in mutations) && ispath(effect_type, /datum/status_effect/incapacitating) && !ispath(effect_type, /datum/status_effect/incapacitating/sleeping))
		return TRUE
	return ..()

// We don't wake up while our player is disconnected.
/mob/living/carbon/human/stays_asleep()
	return !((mind?.active && isnotnull(client)) || immune_to_ssd || !species.sleeps_without_player)

// Species whose DNA can't be scanned can't have genetic damage either.
/mob/living/carbon/human/getCloneLoss()
	if(HAS_SPECIES_FLAGS(species, SPECIES_FLAG_NO_SCAN))
		return 0
	return ..()

/mob/living/carbon/human/adjustCloneLoss(amount)
	if(HAS_SPECIES_FLAGS(species, SPECIES_FLAG_NO_SCAN))
		return
	..()

	var/heal_prob = max(0, 80 - getCloneLoss())
	var/mut_prob = min(80, getCloneLoss() + 10)
	if(amount > 0)
		if(prob(mut_prob))
			var/list/obj/item/organ/external/candidates = list()
			for(var/obj/item/organ/external/O in organs)
				if(!(O.status & ORGAN_MUTATED))
					candidates |= O
			if(length(candidates))
				var/obj/item/organ/external/O = pick(candidates)
				O.mutate()
				to_chat(src, SPAN_NOTICE("Something is not right with your [O.display_name]..."))
				return
	else
		if(prob(heal_prob))
			for(var/obj/item/organ/external/O in organs)
				if(O.status & ORGAN_MUTATED)
					O.unmutate()
					to_chat(src, SPAN_NOTICE("Your [O.display_name] is shaped normally again."))
					return

	if(getCloneLoss() < 1)
		for(var/obj/item/organ/external/O in organs)
			if(O.status & ORGAN_MUTATED)
				O.unmutate()
				to_chat(src, SPAN_NOTICE("Your [O.display_name] is shaped normally again."))

	BITSET(hud_updateflag, HEALTH_HUD)

////////////////////////////////////////////

//Returns a list of damaged organs
/mob/living/carbon/human/proc/get_damaged_organs(brute, burn)
	var/list/obj/item/organ/external/parts = list()
	for(var/obj/item/organ/external/O in organs)
		if((brute && O.brute_dam) || (burn && O.burn_dam))
			parts += O
	return parts

//Returns a list of damageable organs
/mob/living/carbon/human/proc/get_damageable_organs()
	var/list/obj/item/organ/external/parts = list()
	for(var/obj/item/organ/external/O in organs)
		if(O.brute_dam + O.burn_dam < O.max_damage)
			parts += O
	return parts

//Heals ONE external organ, organ gets randomly selected from damaged ones.
//It automatically updates damage overlays if necesary
//It automatically updates health status
/mob/living/carbon/human/heal_organ_damage(brute, burn)
	var/list/obj/item/organ/external/parts = get_damaged_organs(brute, burn)
	if(!length(parts))
		return
	var/obj/item/organ/external/picked = pick(parts)
	if(picked.heal_damage(brute,burn))
		UpdateDamageIcon()
		BITSET(hud_updateflag, HEALTH_HUD)
	updatehealth()

//Damages ONE external organ, organ gets randomly selected from damagable ones.
//It automatically updates damage overlays if necesary
//It automatically updates health status
/mob/living/carbon/human/take_organ_damage(brute, burn, sharp = 0, edge = 0)
	var/list/obj/item/organ/external/parts = get_damageable_organs()
	if(!length(parts))
		return

	var/obj/item/organ/external/picked = pick(parts)
	if(picked.take_damage(brute, burn, sharp, edge))
		UpdateDamageIcon()
		BITSET(hud_updateflag, HEALTH_HUD)
	updatehealth()
	speech_problem_flag = 1

//Heal MANY external organs, in random order
/mob/living/carbon/human/heal_overall_damage(brute, burn)
	var/list/obj/item/organ/external/parts = get_damaged_organs(brute, burn)

	var/update = 0
	while(length(parts) && (brute > 0 || burn > 0))
		var/obj/item/organ/external/picked = pick(parts)

		var/brute_was = picked.brute_dam
		var/burn_was = picked.burn_dam

		update |= picked.heal_damage(brute,burn)

		brute -= (brute_was-picked.brute_dam)
		burn -= (burn_was-picked.burn_dam)

		parts -= picked
	updatehealth()
	BITSET(hud_updateflag, HEALTH_HUD)
	speech_problem_flag = 1
	if(update)
		UpdateDamageIcon()

// damage MANY external organs, in random order
/mob/living/carbon/human/take_overall_damage(brute, burn, sharp = 0, edge = 0, used_weapon = null)
	if(has_trait(/decl/trait/godmode))
		return	//godmode
	var/list/obj/item/organ/external/parts = get_damageable_organs()
	var/update = 0
	// Damage that a limb stops still counts as used up, otherwise all of it would end up going through on the other limbs.
	var/brute_mod = limbs_modify_damage() ? (species.brute_mod || 1) : 1
	var/burn_mod = limbs_modify_damage() ? (species.burn_mod || 1) : 1
	while(length(parts) && (brute > 0 || burn > 0))
		var/obj/item/organ/external/picked = pick(parts)

		var/brute_was = picked.brute_dam
		var/burn_was = picked.burn_dam

		update |= picked.take_damage(brute, burn, sharp, edge, used_weapon)
		brute	-= (picked.brute_dam - brute_was) / brute_mod
		burn	-= (picked.burn_dam - burn_was) / burn_mod

		parts -= picked
	updatehealth()
	BITSET(hud_updateflag, HEALTH_HUD)
	if(update)
		UpdateDamageIcon()


////////////////////////////////////////////

/*
This function restores the subjects blood to max.
*/
/mob/living/carbon/human/proc/restore_blood()
	if(!HAS_SPECIES_FLAGS(species, SPECIES_FLAG_NO_BLOOD))
		var/blood_volume = vessel.get_reagent_amount(/datum/reagent/blood)
		vessel.add_reagent(/datum/reagent/blood, 560.0 - blood_volume)
		fixblood()


/*
This function restores all organs.
*/
/mob/living/carbon/human/restore_all_organs()
	for(var/obj/item/organ/external/current_organ in organs)
		current_organ.rejuvenate()

/mob/living/carbon/human/proc/HealDamage(zone, brute, burn)
	var/obj/item/organ/external/E = get_organ(zone)
	if(isorgan(E))
		if(E.heal_damage(brute, burn))
			UpdateDamageIcon()
			BITSET(hud_updateflag, HEALTH_HUD)
	else
		return FALSE
	return

/mob/living/carbon/human/proc/get_organ(zone)
	if(!zone)
		zone = "chest"
	if(zone in list("eyes", "mouth"))
		zone = "head"
	return organs_by_name[zone]

/mob/living/carbon/human/apply_damage(damage = 0, damagetype = BRUTE, def_zone = null, blocked = 0, sharp = 0, edge = 0, obj/used_weapon = null)
	handle_suit_punctures(damagetype, damage)

	//visible_message("Hit debug. [damage] | [damagetype] | [def_zone] | [blocked] | [sharp] | [used_weapon]")
	if((damagetype != BRUTE) && (damagetype != BURN))
		..(damage, damagetype, def_zone, blocked)
		return TRUE

	if(blocked >= 2)
		return FALSE

	var/obj/item/organ/external/organ = null
	if(isorgan(def_zone))
		organ = def_zone
	else
		if(!def_zone)
			def_zone = ran_zone(def_zone)
		organ = get_organ(check_zone(def_zone))
	if(!organ)
		return FALSE

	if(blocked)
		damage = (damage / (blocked + 1))

	switch(damagetype)
		if(BRUTE)
			damageoverlaytemp = 20
			damage = modify_brute(damage)
			if(organ.take_damage(damage, 0, sharp, edge, used_weapon))
				UpdateDamageIcon()
		if(BURN)
			damageoverlaytemp = 20
			damage = modify_burn(damage)
			if(organ.take_damage(0, damage, sharp, edge, used_weapon))
				UpdateDamageIcon()

	// Will set our damageoverlay icon to the next level, which will then be set back to the normal level the next mob.Life().
	updatehealth()
	BITSET(hud_updateflag, HEALTH_HUD)

	//Embedded projectile code.
	if(!organ)
		return
	if(isitem(used_weapon))
		var/obj/item/W = used_weapon  //Sharp objects will always embed if they do enough damage.
		/*if( (damage > (10*W.w_class)) && ( (sharp && !ismob(W.loc)) || prob(damage/W.w_class) ) )
			organ.implants += W
			visible_message("<span class='danger'>\The [W] sticks in the wound!</span>")
			embedded_flag = 1
			src.verbs += /mob/proc/yank_out_object
			W.add_blood(src)
			if(ismob(W.loc))
				var/mob/living/H = W.loc
				H.drop_item()
			W.forceMove(src)
		*/
		var/does_enough_damage = damage > (4 * W.w_class)
		var/will_stick = FALSE
		if(ismob(W.loc))
			will_stick = prob(damage / W.w_class) || (does_enough_damage && prob((damage * 1.5) / W.w_class))
		else if(sharp) // Blunt things like floor tiles shouldn't stick in people when they're thrown.
			will_stick = does_enough_damage || prob(damage / W.w_class)
		if(will_stick)
			embed_weapon(W, organ)
	return TRUE

// Gets the provided weapon stuck in one of our limbs, taking it from whoever is holding it.
/mob/living/carbon/human/proc/embed_weapon(obj/item/weapon, obj/item/organ/external/limb)
	if(limb.owner != src || limb.status & ORGAN_DESTROYED) // It's just been cut off.
		return
	if(ismob(weapon.loc))
		var/mob/holder = weapon.loc
		holder.drop_item()
		if(weapon.loc == holder || GC_DESTROYED(weapon)) // Some weapons can't be dropped, such as anything that a cyborg uses.
			return

	limb.implants += weapon
	visible_message(SPAN_DANGER("\The [weapon] sticks in the wound!"))
	embedded_flag = 1
	verbs |= /mob/proc/yank_out_object
	weapon.add_blood(src)
	weapon.forceMove(src)

/mob/living/carbon/human/pull_damage()
	if(!lying || health > CONFIG_GET(/decl/configuration_entry/health_threshold_softcrit))
		return FALSE
	if(getBruteLoss() + getFireLoss() < 100)
		return FALSE

	for(var/obj/item/organ/external/limb in organs)
		if(((limb.status & ORGAN_BROKEN) && !(limb.status & ORGAN_SPLINTED)) || (limb.status & ORGAN_BLEEDING))
			return TRUE
	return FALSE

/mob/living/carbon/human/burn_skin(burn_amount)
	if((MUTATION_SHOCK_PROOF in mutations) || (MUTATION_COLD_RESISTANCE in mutations))
		return FALSE

	// Divides the damage among all of our limbs, which works better than randomly picking one.
	var/divided_damage = burn_amount / length(organs)
	for(var/obj/item/organ/external/limb in organs)
		if(limb.take_damage(0, divided_damage))
			UpdateDamageIcon()
	updatehealth()
	return TRUE

/mob/living/carbon/human/take_stomach_damage(amount)
	var/obj/item/organ/external/chest = get_organ("chest")
	if(chest?.take_damage(amount, 0))
		UpdateDamageIcon()
	updatehealth()

/mob/living/carbon/human/rejuvenate()
	restore_blood()
	return ..()
