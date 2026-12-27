/datum/action/spell/targeted/inflict_handler
	name = "Inflict Handler"
	desc = "This spell blinds and/or destroys/damages/heals and/or weakens/stuns the target."

	var/amt_weakened = 0
	var/amt_paralysis = 0
	var/amt_stunned = 0

	//set to negatives for healing
	var/amt_dam_fire = 0
	var/amt_dam_brute = 0
	var/amt_dam_oxy = 0
	var/amt_dam_tox = 0

	var/amt_eye_blind = 0
	var/amt_eye_blurry = 0

	var/destroys = "none" //can be "none", "gib" or "disintegrate"

/datum/action/spell/targeted/inflict_handler/cast(list/targets, mob/living/user)
	for(var/mob/living/victim in targets)
		switch(destroys)
			if("gib")
				victim.gib()
			if("gib_brain")
				if(ishuman(victim) || isprimitive(victim))
					var/mob/living/carbon/C = victim
					var/obj/item/organ/internal/brain/B = C.take_brain(C.loc)
					B?.finish_removal(C) // Their brain could already be taken out.
				victim.gib()
			if("disintegrate")
				victim.dust()

		if(GC_DESTROYED(victim))
			continue
		//damage
		if(amt_dam_brute > 0 || amt_dam_fire > 0)
			victim.take_overall_damage(max(amt_dam_brute, 0), max(amt_dam_fire, 0))
		if(amt_dam_brute < 0 || amt_dam_fire < 0)
			victim.heal_overall_damage(max(-amt_dam_brute, 0), max(-amt_dam_fire, 0))
		victim.adjustToxLoss(amt_dam_tox)
		victim.adjustOxyLoss(amt_dam_oxy)
		//disabling
		victim.Weaken(amt_weakened)
		victim.Paralyse(amt_paralysis)
		victim.Stun(amt_stunned)

		victim.adjust_blindness(amt_eye_blind)
		victim.adjust_blurriness(amt_eye_blurry)