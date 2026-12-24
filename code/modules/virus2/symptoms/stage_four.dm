/*
 * Stage Four Symptoms
 */
/decl/virus_symptom/gibbingtons
	name = "Gibbingtons Syndrome"
	stage = 4
	badness = 2

/decl/virus_symptom/gibbingtons/activate(mob/living/carbon/mob, multiplier)
	mob.gib()

/decl/virus_symptom/radian
	name = "Radian's Syndrome"
	stage = 4
	max_multiplier = 3

/decl/virus_symptom/radian/activate(mob/living/carbon/mob, multiplier)
	mob.radiation += (2 * multiplier)

/decl/virus_symptom/dead_ear
	name = "Dead Ear Syndrome"
	stage = 4

/decl/virus_symptom/dead_ear/activate(mob/living/carbon/mob, multiplier)
	mob.ear_deaf = max(mob.ear_deaf, 20)

/decl/virus_symptom/monkey
	name = "Monkism Syndrome"
	stage = 4
	badness = 2

/decl/virus_symptom/monkey/activate(mob/living/carbon/mob, multiplier)
	if(!ishuman(mob))
		return
	var/mob/living/carbon/human/H = mob
	spawn(0) // The animation takes a while, so this can't hold up the rest of their life processing.
		H.monkeyise()

/decl/virus_symptom/suicide
	name = "Suicidal Syndrome"
	stage = 4
	badness = 2

/decl/virus_symptom/suicide/activate(mob/living/carbon/mob, multiplier)
	mob.suiciding = 1
	//instead of killing them instantly, just put them at -175 health and let 'em gasp for a while
	mob.visible_message(SPAN_DANGER("[mob.name] is holding \his breath. It looks like \he's trying to commit suicide."))
	mob.adjustOxyLoss(175 - mob.getToxLoss() - mob.getFireLoss() - mob.getBruteLoss() - mob.getOxyLoss())
	mob.updatehealth()
	spawn(200) //in case they get revived by cryo chamber or something stupid like that, let them suicide again in 20 seconds
		mob.suiciding = 0

/decl/virus_symptom/killertoxins
	name = "Toxification Syndrome"
	stage = 4
	badness = 2

/decl/virus_symptom/killertoxins/activate(mob/living/carbon/mob, multiplier)
	mob.adjustToxLoss(15 * multiplier)

/decl/virus_symptom/dna
	name = "Reverse Pattern Syndrome"
	stage = 4
	badness = 2

/decl/virus_symptom/dna/activate(mob/living/carbon/mob, multiplier)
	mob.bodytemperature = max(mob.bodytemperature, 350)
	scramble(0, mob, 10)
	mob.apply_damage(10, CLONE)

/decl/virus_symptom/organs
	name = "Shutdown Syndrome"
	stage = 4
	badness = 2

/decl/virus_symptom/organs/activate(mob/living/carbon/mob, multiplier)
	if(ishuman(mob))
		var/mob/living/carbon/human/H = mob
		var/organ = pick(list("r_arm", "l_arm", "r_leg", "l_leg"))
		var/obj/item/organ/external/E = H.organs_by_name[organ]
		if(!(E.status & ORGAN_DEAD))
			E.status |= ORGAN_DEAD
			to_chat(H, SPAN_NOTICE("You can't feel your [E.display_name] anymore..."))
			for(var/obj/item/organ/external/C in E.children)
				C.status |= ORGAN_DEAD
		H.update_body(1)
	mob.adjustToxLoss(15 * multiplier)

/decl/virus_symptom/organs/deactivate(mob/living/carbon/mob, multiplier)
	if(!ishuman(mob))
		return
	var/mob/living/carbon/human/H = mob
	for(var/obj/item/organ/external/E in H.organs)
		E.status &= ~ORGAN_DEAD
		for(var/obj/item/organ/external/C in E.children)
			C.status &= ~ORGAN_DEAD
	H.update_body(1)

/decl/virus_symptom/immortal
	name = "Longevity Syndrome"
	stage = 4

/decl/virus_symptom/immortal/activate(mob/living/carbon/mob, multiplier)
	if(ishuman(mob))
		var/mob/living/carbon/human/H = mob
		for(var/obj/item/organ/external/E in H.organs)
			if(E.status & ORGAN_BROKEN && prob(30))
				E.status ^= ORGAN_BROKEN
	var/heal_amt = -5 * multiplier
	mob.apply_damages(heal_amt, heal_amt, heal_amt, heal_amt)

/decl/virus_symptom/immortal/deactivate(mob/living/carbon/mob, multiplier)
	if(ishuman(mob))
		var/mob/living/carbon/human/H = mob
		to_chat(H, SPAN_NOTICE("You suddenly feel hurt and old..."))
		H.age += 8
	var/backlash_amt = 5 * multiplier
	mob.apply_damages(backlash_amt, backlash_amt, backlash_amt, backlash_amt)

/decl/virus_symptom/bones
	name = "Fragile Bones Syndrome"
	stage = 4

/decl/virus_symptom/bones/activate(mob/living/carbon/mob, multiplier)
	if(!ishuman(mob))
		return
	var/mob/living/carbon/human/H = mob
	for(var/obj/item/organ/external/E in H.organs)
		E.min_broken_damage = max(5, E.min_broken_damage - 30)

/decl/virus_symptom/bones/deactivate(mob/living/carbon/mob, multiplier)
	if(!ishuman(mob))
		return
	var/mob/living/carbon/human/H = mob
	for(var/obj/item/organ/external/E in H.organs)
		E.min_broken_damage = initial(E.min_broken_damage)