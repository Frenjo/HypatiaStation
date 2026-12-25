/*
 * Stage Three Symptoms
 */
/decl/virus_symptom/toxins
	name = "Hyperacidity"
	stage = 3
	max_multiplier = 3

/decl/virus_symptom/toxins/activate(mob/living/carbon/mob, multiplier)
	mob.adjustToxLoss(2 * multiplier)

/decl/virus_symptom/shakey
	name = "World Shaking Syndrome"
	stage = 3
	max_multiplier = 3

/decl/virus_symptom/shakey/activate(mob/living/carbon/mob, multiplier)
	shake_camera(mob, 5 * multiplier)

/decl/virus_symptom/telepathic
	name = "Telepathy Syndrome"
	stage = 3

/decl/virus_symptom/telepathic/activate(mob/living/carbon/mob, multiplier)
	if(!mob.has_usable_dna())
		return
	mob.dna.check_integrity()
	mob.dna.SetSEState(GLOBL.dna_data.remote_talk_block, 1)
	domutcheck(mob, null)

/decl/virus_symptom/mind
	name = "Lazy Mind Syndrome"
	stage = 3

/decl/virus_symptom/mind/activate(mob/living/carbon/mob, multiplier)
	if(ishuman(mob))
		var/mob/living/carbon/human/H = mob
		var/obj/item/organ/internal/B = H.get_organ_by_function(/decl/organ_function/thought)
		if(isnotnull(B) && !B.is_broken())
			B.take_damage(5)
	else
		mob.setBrainLoss(50)

/decl/virus_symptom/hallucinations
	name = "Hallucinational Syndrome"
	stage = 3

/decl/virus_symptom/hallucinations/activate(mob/living/carbon/mob, multiplier)
	mob.adjust_hallucinations(25 SECONDS)

/decl/virus_symptom/deaf
	name = "Hard of Hearing Syndrome"
	stage = 3

/decl/virus_symptom/deaf/activate(mob/living/carbon/mob, multiplier)
	mob.set_deafness(5)

/decl/virus_symptom/giggle
	name = "Uncontrolled Laughter Effect"
	stage = 3

/decl/virus_symptom/giggle/activate(mob/living/carbon/mob, multiplier)
	mob.say("*giggle")

/decl/virus_symptom/confusion
	name = "Topographical Cretinism"
	stage = 3

/decl/virus_symptom/confusion/activate(mob/living/carbon/mob, multiplier)
	to_chat(mob, SPAN_NOTICE("You have trouble telling right and left apart all of a sudden."))
	mob.adjust_confusion(10)

/decl/virus_symptom/mutation
	name = "DNA Degradation"
	stage = 3

/decl/virus_symptom/mutation/activate(mob/living/carbon/mob, multiplier)
	mob.apply_damage(2, CLONE)

/decl/virus_symptom/groan
	name = "Groaning Syndrome"
	stage = 3

/decl/virus_symptom/groan/activate(mob/living/carbon/mob, multiplier)
	mob.say("*groan")