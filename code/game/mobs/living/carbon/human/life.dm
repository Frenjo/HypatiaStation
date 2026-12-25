//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:32

/mob/living/carbon/human
	var/co2_alert = 0
	var/in_stasis = 0

/mob/living/carbon/human/begin_life()
	. = ..()
	if(!.)
		return

	fire_alert = 0 //Reset this here, because both breathe() and handle_environment() have a chance to set it.

	//TODO: seperate this out
	// update the current life tick, can be used to e.g. only do something every 4 ticks
	life_tick++
	if(life_tick % 30 == 15)
		hud_updateflag = HUD_UPDATE_ALL

	var/obj/structure/closet/body_bag/cryo/stasis_bag = loc
	in_stasis = istype(stasis_bag) && !stasis_bag.opened
	if(in_stasis)
		stasis_bag.used++

	voice = GetVoice()

/mob/living/carbon/human/handle_living_steps()
	. = ..()
	//stuff in the stomach
	handle_stomach()

	handle_shock()

	handle_pain()

	handle_medical_side_effects()

/mob/living/carbon/human/finish_life()
	pulse = handle_pulse()

	. = ..()
	if(isnull(client) && stat == CONSCIOUS)
		species.handle_idle(src)

/mob/living/carbon/human/is_in_stasis()
	return in_stasis

/mob/living/carbon/human/is_long_dead()
	//We are long dead, or we're junk mobs spawned like the clowns on the clown shuttle
	//We go ahead and process them 5 times for HUD images and other stuff though.
	return life_tick > 5 && timeofdeath && (timeofdeath < 5 || world.time - timeofdeath > 6000)

/mob/living/carbon/human/handle_mutations_and_radiation()
	if(HAS_SPECIES_FLAGS(species, SPECIES_FLAG_IS_SYNTHETIC)) //Robots don't suffer from mutations or radloss.
		return
	if(in_stasis)
		return

	if(getFireLoss())
		if((MUTATION_COLD_RESISTANCE in mutations) || prob(1))
			heal_organ_damage(0, 1)

	// DNA2 - Gene processing.
	// The MUTATION_HULK stuff that was here is now in the hulk gene.
	for_no_type_check(var/decl/gene/gene, GET_DECL_SUBTYPE_INSTANCES(/decl/gene))
		if(!gene.block)
			continue
		if(gene.is_active(src))
			speech_problem_flag = 1
			gene.OnMobLife(src)

	if(radiation)
		if(isnotnull(get_working_organ(/decl/organ_function/radiation_absorption)))
			var/decl/organ_function/radiation_absorption/absorption = GET_DECL_INSTANCE(/decl/organ_function/radiation_absorption)
			absorption.absorb_radiation(src)
			return

		if(radiation > 100)
			radiation = 100
			Weaken(10)
			to_chat(src, SPAN_WARNING("You feel weak."))
			emote("collapse")

		if(radiation < 0)
			radiation = 0

		else
			if(HAS_SPECIES_FLAGS(species, SPECIES_FLAG_RAD_ABSORB))
				var/rads = radiation / 25
				radiation -= rads
				nutrition += rads
				adjustBruteLoss(-rads)
				adjustOxyLoss(-rads)
				adjustToxLoss(-rads)
				updatehealth()
				return

			var/damage = 0
			switch(radiation)
				if(1 to 49)
					radiation--
					if(prob(25))
						adjustToxLoss(1)
						damage = 1
						updatehealth()

				if(50 to 74)
					radiation -= 2
					damage = 1
					adjustToxLoss(1)
					if(prob(5))
						radiation -= 5
						Weaken(3)
						to_chat(src, SPAN_WARNING("You feel weak."))
						emote("collapse")
					updatehealth()

				if(75 to 100)
					radiation -= 3
					adjustToxLoss(3)
					damage = 1
					if(prob(1) && randmutb(src))
						to_chat(src, SPAN_WARNING("You mutate!"))
						domutcheck(src, null)
						emote("gasp")
					updatehealth()

			if(damage && length(organs))
				var/obj/item/organ/external/O = pick(organs)
				if(istype(O))
					O.add_autopsy_data("Radiation Poisoning", damage)

/mob/living/carbon/human/handle_disabilities()
	if(disabilities & EPILEPSY)
		if(prob(1) && !is_paralysed())
			visible_message(
				SPAN_DANGER("[src] starts having a seizure!"),
				SPAN_WARNING("You have a seizure!")
			)
			Paralyse(10)
			adjust_jitteriness(1000)
	if(disabilities & COUGHING)
		if(prob(5) && !is_paralysed())
			drop_item()
			spawn(0)
				emote("cough")
				return
	if(disabilities & TOURETTES)
		speech_problem_flag = 1
		if(prob(10) && !is_paralysed())
			Stun(10)
			spawn(0)
				switch(rand(1, 3))
					if(1)
						emote("twitch")
					if(2 to 3)
						say("[prob(50) ? ";" : ""][pick("SHIT", "PISS", "FUCK", "CUNT", "COCKSUCKER", "MOTHERFUCKER", "TITS")]")
				var/old_x = pixel_x
				var/old_y = pixel_y
				pixel_x += rand(-2, 2)
				pixel_y += rand(-1, 1)
				sleep(2)
				pixel_x = old_x
				pixel_y = old_y
				return
	if(disabilities & NERVOUS)
		speech_problem_flag = 1
		if(prob(10))
			make_stutter(10)
	// No. -- cib
	/*if (getBrainLoss() >= 60 && stat != 2)
		if (prob(3))
			switch(pick(1,2,3))
				if(1)
					say(pick("IM A PONY NEEEEEEIIIIIIIIIGH", "without oxigen blob don't evoluate?", "CAPTAINS A COMDOM", "[pick("", "that meatball traitor")] [pick("joerge", "george", "gorge", "gdoruge")] [pick("mellens", "melons", "mwrlins")] is grifing me HAL;P!!!", "can u give me [pick("telikesis","halk","eppilapse")]?", "THe saiyans screwed", "Bi is THE BEST OF BOTH WORLDS>", "I WANNA PET TEH monkeyS", "stop grifing me!!!!", "SOTP IT#"))
				if(2)
					say(pick("FUS RO DAH","fucking 4rries!", "stat me", ">my face", "roll it easy!", "waaaaaagh!!!", "red wonz go fasta", "FOR TEH EMPRAH", "lol2cat", "dem dwarfs man, dem dwarfs", "SPESS MAHREENS", "hwee did eet fhor khayosss", "lifelike texture ;_;", "luv can bloooom", "PACKETS!!!"))
				if(3)
					emote("drool")
	*/

	if(stat != DEAD)
		var/rn = rand(0, 200)
		if(getBrainLoss() >= 5)
			if(0 <= rn && rn <= 3)
				custom_pain("Your head feels numb and painful.")
		if(getBrainLoss() >= 15)
			if(4 <= rn && rn <= 6)
				if(!has_blurry_eyes())
					to_chat(src, SPAN_WARNING("It becomes hard to see for some reason."))
					set_blurriness(10)
		if(getBrainLoss() >= 35)
			if(7 <= rn && rn <= 9)
				if(hand && get_active_hand())
					to_chat(src, "Your hand won't respond properly, you drop what you're holding.")
					drop_item()
		if(getBrainLoss() >= 50)
			if(10 <= rn && rn <= 12)
				if(!lying)
					to_chat(src, SPAN_WARNING("Your legs won't respond properly, you fall down."))
					resting = 1

// Handle side effects from stasis bag
/mob/living/carbon/human/handle_stasis()
	// First off, there's no oxygen supply, so the mob will slowly take brain damage
	adjustBrainLoss(0.1)

	// Next, the method to induce stasis has some adverse side-effects, manifesting
	// as cloneloss
	adjustCloneLoss(0.1)

/mob/living/carbon/human/handle_chemicals_in_body()
	if(isnotnull(reagents) && !HAS_SPECIES_FLAGS(species, SPECIES_FLAG_IS_SYNTHETIC)) //Synths don't process reagents.
		reagents.metabolize(src, species.reagent_tag) //Not the best way to handle it, but neater than checking this for every single reagent proc.

	if(!species.contamination_immune)
		var/total_plasmaloss = 0
		for(var/obj/item/I in src)
			if(I.contaminated)
				total_plasmaloss += global.vsc.plc.CONTAMINATION_LOSS
		if(has_trait(/decl/trait/godmode))
			return FALSE	//godmode
		adjustToxLoss(total_plasmaloss)

/*	//The fucking FAT mutation is the dumbest shit ever. It makes the code so difficult to work with
	if(MUTATION_FAT in mutations)
		if(overeatduration < 100)
			to_chat(src, SPAN_INFO("You feel fit again!"))
			mutations.Remove(MUTATION_FAT)
			update_mutantrace(0)
			update_mutations(0)
			update_inv_wear_uniform(0)
			update_inv_wear_suit()
	else
		if(overeatduration > 500)
			to_chat(src, SPAN_WARNING("You suddenly feel blubbery!"))
			mutations.Add(MUTATION_FAT)
			update_mutantrace(0)
			update_mutations(0)
			update_inv_wear_uniform(0)
			update_inv_wear_suit()
*/

	// nutrition decrease
	if(nutrition > 0 && stat != DEAD && !feeds_on_plasma())
		nutrition = max(0, nutrition - species.hunger_factor)

	if(nutrition > 450)
		if(overeatduration < 600) //capped so people don't take forever to unfat
			overeatduration++
	else
		if(overeatduration > 1)
			overeatduration -= 2 //doubled the unfat rate

	if(!HAS_SPECIES_FLAGS(species, SPECIES_FLAG_IS_SYNTHETIC))
		handle_trace_chems()

	updatehealth()

	return //TODO: DEFERRED

/mob/living/carbon/human/handle_regular_status_updates()
	if(stat == DEAD)	//DEAD. BROWN BREAD. SWIMMING WITH THE SPESS CARP
		blinded = 1
		set_silence(0)
	else				//ALIVE. LIGHTS ARE ON
		updatehealth()	//TODO
		if(!in_stasis)
			stabilize_body_temperature()	//Body temperature adjusts itself
			handle_organs()	//Optimized.
			handle_blood()

		// Synthetics can go without a brain, as their body keeps running until their head is put back on.
		var/needs_brain = species.needs_organ_function(/decl/organ_function/thought) && !HAS_SPECIES_FLAGS(species, SPECIES_FLAG_IS_SYNTHETIC)
		// Running out of blood, or having no heart to pump it, could have already killed us.
		if(stat == DEAD || health <= CONFIG_GET(/decl/configuration_entry/health_threshold_dead) || (needs_brain && !has_brain()))
			death()
			blinded = 1
			set_silence(0)
			return TRUE

		// the analgesic effect wears off slowly
		analgesic = max(0, analgesic - 1)

		//UNCONSCIOUS. NO-ONE IS HOME
		if((getOxyLoss() > 50) || (CONFIG_GET(/decl/configuration_entry/health_threshold_crit) > health))
			Paralyse(3)

		if(is_paralysed())
			blinded = 1
			set_stat(UNCONSCIOUS)
		else if(is_sleeping())
			speech_problem_flag = 1
			handle_dreams()
			blinded = 1
			set_stat(UNCONSCIOUS)
			if(prob(2) && health && !hal_crit && isnotnull(client))
				spawn(0)
					emote("snore")
		//CONSCIOUS
		else
			set_stat(CONSCIOUS)

		if(embedded_flag && !(life_tick % 10))
			var/list/E
			E = get_visible_implants(0)
			if(!length(E))
				embedded_flag = 0


		//Eyes
		if(has_trait(/decl/trait/blind) || is_temporarily_blind())
			blinded = 1
		else if(istype(glasses, /obj/item/clothing/glasses/sunglasses/blindfold))	//resting your eyes with a blindfold heals blurry eyes faster
			adjust_blurriness(-2)	//this is on top of them healing on their own
			blinded = 1

		//Ears
		if(istype(l_ear, /obj/item/clothing/ears/earmuffs) || istype(r_ear, /obj/item/clothing/ears/earmuffs))	//resting your ears with earmuffs heals ear damage faster
			ear_damage = max(ear_damage - 0.15, 0)
			deafen(1)
		else if(!is_deaf() && ear_damage < 25)	//ear damage heals slowly under this threshold. otherwise you'll need earmuffs
			ear_damage = max(ear_damage-0.05, 0)

		//Other
		if(is_stunned())
			speech_problem_flag = 1

		if(isnotnull(gloves) && germ_level > gloves.germ_level && prob(10))
			gloves.germ_level += 1

	return TRUE

/mob/living/carbon/human/handle_random_events()
	// Puke if toxloss is too high
	if(!stat)
		if(getToxLoss() >= 45 && nutrition > 20)
			vomit()

	//0.1% chance of playing a scary sound to someone who's in complete darkness
	//if(isturf(loc) && rand(1,1000) == 1)
		//var/turf/currentTurf = loc
		//if(!currentTurf.lighting_lumcount)
		//	playsound_local(src,pick(scarySounds),50, 1, -1)

/mob/living/carbon/human/handle_virus_updates()
	if(has_trait(/decl/trait/godmode))
		return FALSE	//godmode
	if(bodytemperature > 406)
		for(var/datum/disease/D in viruses)
			D.cure()
		for (var/ID in virus2)
			var/datum/disease2/disease/V = virus2[ID]
			V.cure(src)

	if(life_tick % 3) //don't spam checks over all objects in view every tick.
		for(var/obj/effect/decal/cleanable/O in view(1, src))
			if(istype(O, /obj/effect/decal/cleanable/blood))
				var/obj/effect/decal/cleanable/blood/B = O
				if(length(B.virus2))
					for (var/ID in B.virus2)
						var/datum/disease2/disease/V = B.virus2[ID]
						infect_virus2(src, V.getcopy())

			else if(istype(O, /obj/effect/decal/cleanable/mucus))
				var/obj/effect/decal/cleanable/mucus/M = O
				if(length(M.virus2))
					for (var/ID in M.virus2)
						var/datum/disease2/disease/V = M.virus2[ID]
						infect_virus2(src, V.getcopy())

	if(length(virus2))
		for (var/ID in virus2)
			var/datum/disease2/disease/V = virus2[ID]
			if(isnull(V)) // Trying to figure out a runtime error that keeps repeating
				CRASH("virus2 nulled before calling activate()")
			else
				V.activate(src)
			// activate may have deleted the virus
			if(isnull(V))
				continue

			// check if we're immune
			if(V.antigen & antibodies)
				V.dead = 1

	return

/mob/living/carbon/human/proc/handle_stomach()
	spawn(0)
		for(var/mob/living/M in stomach_contents)
			if(M.loc != src)
				stomach_contents.Remove(M)
				continue
			if(iscarbon(M) && stat != DEAD)
				if(M.stat == DEAD)
					M.death(1)
					stomach_contents.Remove(M)
					qdel(M)
					continue
				if(global.PCair.current_cycle % 3 == 1)
					if(!M.has_trait(/decl/trait/godmode))
						M.adjustBruteLoss(5)
					nutrition += 10

/mob/living/carbon/human/handle_changeling()
	mind?.changeling?.regenerate(src)

/mob/living/carbon/human/handle_shock()
	..()
	if(has_trait(/decl/trait/godmode))
		return FALSE	//godmode
	if(analgesic || HAS_SPECIES_FLAGS(species, SPECIES_FLAG_NO_PAIN))
		return // analgesic avoids all traumatic shock temporarily

	if(health < CONFIG_GET(/decl/configuration_entry/health_threshold_softcrit))// health 0 makes you immediately collapse
		shock_stage = max(shock_stage, 61)

	if(traumatic_shock >= 80)
		shock_stage += 1
	else if(health < CONFIG_GET(/decl/configuration_entry/health_threshold_softcrit))
		shock_stage = max(shock_stage, 61)
	else
		shock_stage = min(shock_stage, 160)
		shock_stage = max(shock_stage - 1, 0)
		return

	if(shock_stage == 10)
		var/word = pick("It hurts so much!", "You really need some painkillers..", "Dear god, the pain!")
		to_chat(src, SPAN_DANGER("[word]"))

	if(shock_stage >= 30)
		if(shock_stage == 30)
			emote("me", 1, "is having trouble keeping their eyes open.")
		blur_eyes(2)
		make_stutter(5)

	if(shock_stage == 40)
		var/word = pick("The pain is excruciating!", "Please, just end the pain!", "Your whole body is going numb!")
		to_chat(src, SPAN_DANGER("[word]"))

	if(shock_stage >= 60)
		if(shock_stage == 60)
			emote("me", 1, "'s body becomes limp.")
		if(prob(2))
			var/word = pick("The pain is excruciating!", "Please, just end the pain!", "Your whole body is going numb!")
			to_chat(src, SPAN_DANGER("[word]"))
			Weaken(20)

	if(shock_stage >= 80)
		if(prob(5))
			var/word = pick("The pain is excruciating!", "Please, just end the pain!", "Your whole body is going numb!")
			to_chat(src, SPAN_DANGER("[word]"))
			Weaken(20)

	if(shock_stage >= 120)
		if(prob(2))
			var/word = pick("You black out!", "You feel like you could die any moment now.", "You're about to lose consciousness.")
			to_chat(src, SPAN_DANGER("[word]"))
			Paralyse(5)

	if(shock_stage == 150)
		emote("me", 1, "can no longer stand, collapsing!")
		Weaken(20)

	if(shock_stage >= 150)
		Weaken(20)

/mob/living/carbon/human/proc/handle_pulse()
	if(life_tick % 5)
		return pulse	//update pulse every 5 life ticks (~1 tick/sec, depending on server load)

	if(isnotnull(species) && HAS_SPECIES_FLAGS(species, SPECIES_FLAG_NO_BLOOD))
		return PULSE_NONE //No blood, no pulse.

	if(stat == DEAD)
		return PULSE_NONE	//that's it, you're dead, nothing can influence your pulse

	var/temp = PULSE_NORM

	if(round(vessel.get_reagent_amount(/datum/reagent/blood)) <= BLOOD_VOLUME_BAD)	//how much blood do we have
		temp = PULSE_THREADY	//not enough :(

	if(has_trait(/decl/trait/fake_death))
		temp = PULSE_NONE		//pretend that we're dead. unlike actual death, can be inflienced by meds

	//handles different chems' influence on pulse
	for_no_type_check(var/datum/reagent/R, reagents.reagent_list)
		if(R.type in GLOBL.tachycardics)
			if(temp <= PULSE_FAST && temp >= PULSE_NONE)
				temp++

		if(R.type in GLOBL.bradycardics)
			if(temp <= PULSE_THREADY && temp >= PULSE_NORM)
				temp--

		if(R.type in GLOBL.heartstopper) //To avoid using fakedeath
			temp = PULSE_NONE

		if(R.type in GLOBL.cheartstopper) //Conditional heart-stoppage
			if(R.volume >= R.overdose)
				temp = PULSE_NONE

	return temp