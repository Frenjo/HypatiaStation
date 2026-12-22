//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:32

/mob/living/carbon/primitive
	var/temperature_alert = 0


/mob/living/carbon/primitive/Life()
	set background = BACKGROUND_ENABLED

	if(update_muts)
		update_muts = 0
		domutcheck(src, null, MUTCHK_FORCED)
	. = ..()

	if(stat != DEAD)
		handle_breathing()

		//Updates the number of stored chemicals for powers
		handle_changeling()

		//Chemicals in the body
		handle_chemicals_in_body()

		//Disabilities
		handle_disabilities()

		//Virus updates, duh
		handle_virus_updates()

	//Apparently, the person who wrote this code designed it so that
	//blinded get reset each cycle and then get activated later in the
	//code. Very ugly. I dont care. Moving this stuff here so its easy
	//to find it.
	blinded = null

	//Status updates, death etc.
	handle_regular_status_updates()
	update_canmove()

	if(client)
		handle_regular_hud_updates()

	// Grabbing
	for(var/obj/item/grab/G in src)
		G.process()

	if(!client && stat == CONSCIOUS)
		if(prob(33) && canmove && isturf(loc) && !pulledby) //won't move if being pulled
			step(src, pick(GLOBL.cardinal))

		if(prob(1))
			emote(pick("scratch", "jump", "roll", "tail"))
	updatehealth()

// Not everything breathes, so this does nothing by default.
/mob/living/carbon/primitive/proc/handle_breathing()
	return

/mob/living/carbon/primitive/handle_mutations_and_radiation()
	if(getFireLoss())
		if((MUTATION_COLD_RESISTANCE in mutations) || prob(50))
			switch(getFireLoss())
				if(1 to 50)
					adjustFireLoss(-1)
				if(51 to 100)
					adjustFireLoss(-5)

	if((MUTATION_HULK in mutations) && health <= 25)
		var/decl/gene/basic/hulk/hulk_gene = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(hulk_gene.is_active(src))
			hulk_gene.switch_off(src)
		mutations.Remove(MUTATION_HULK)
		to_chat(src, SPAN_WARNING("You suddenly feel very weak."))
		Weaken(3)
		emote("collapse")

	if(radiation)
		handle_radiation()

/mob/living/carbon/primitive/proc/handle_radiation()
	if(radiation > 100)
		radiation = 100
		Weaken(10)
		to_chat(src, SPAN_WARNING("You feel weak."))
		emote("collapse")

	switch(radiation)
		if(1 to 49)
			radiation--
			if(prob(25))
				adjustToxLoss(1)

		if(50 to 74)
			radiation -= 2
			adjustToxLoss(1)
			if(prob(5))
				radiation -= 5
				Weaken(3)
				to_chat(src, SPAN_WARNING("You feel weak."))
				emote("collapse")

		if(75 to 100)
			radiation -= 3
			adjustToxLoss(3)
			if(prob(1))
				to_chat(src, SPAN_WARNING("You mutate!"))
				randmutb(src)
				domutcheck(src, null)
				emote("gasp")

/mob/living/carbon/primitive/handle_environment(datum/gas_mixture/environment)
	if(!environment)
		return

	//Moved pressure calculations here for use in skip-processing check.
	var/pressure = environment.return_pressure()
	var/adjusted_pressure = calculate_affecting_pressure(pressure)

	var/decl/xgm_gas_data/gas_data = GET_DECL_INSTANCE(/decl/xgm_gas_data)
	if(adjusted_pressure < WARNING_HIGH_PRESSURE && adjusted_pressure > WARNING_LOW_PRESSURE && abs(environment.temperature - 293.15) < 20 && abs(bodytemperature - 310.14) < 0.5 && environment.gas[/decl/xgm_gas/plasma] < gas_data.overlay_limit[/decl/xgm_gas/plasma])
		return // Temperatures are within normal ranges, fuck all this processing. ~Ccomp

	var/environment_heat_capacity = environment.heat_capacity()
	if(isspace(GET_TURF(src)))
		var/turf/heat_turf = GET_TURF(src)
		environment_heat_capacity = heat_turf.heat_capacity

	if(environment.temperature > (T0C + 50) || environment.temperature < (T0C + 10))
		var/transfer_coefficient = 1

		handle_temperature_damage(HEAD, environment.temperature, environment_heat_capacity * transfer_coefficient)

	if(stat == DEAD)
		bodytemperature += 0.1 * (environment.temperature - bodytemperature) * environment_heat_capacity / (environment_heat_capacity + 270000)

	//Account for massive pressure differences
	switch(adjusted_pressure)
		if(HAZARD_HIGH_PRESSURE to INFINITY)
			adjustBruteLoss(min(((adjusted_pressure / HAZARD_HIGH_PRESSURE) - 1) * PRESSURE_DAMAGE_COEFFICIENT, MAX_HIGH_PRESSURE_DAMAGE))
			pressure_alert = 2
		if(WARNING_HIGH_PRESSURE to HAZARD_HIGH_PRESSURE)
			pressure_alert = 1
		if(WARNING_LOW_PRESSURE to WARNING_HIGH_PRESSURE)
			pressure_alert = 0
		if(HAZARD_LOW_PRESSURE to WARNING_LOW_PRESSURE)
			pressure_alert = -1
		else
			if(!(MUTATION_COLD_RESISTANCE in mutations))
				adjustBruteLoss(LOW_PRESSURE_DAMAGE)
				pressure_alert = -2
			else
				pressure_alert = -1

	return

/mob/living/carbon/primitive/calculate_affecting_pressure(var/pressure)
	..()
	return pressure

/mob/living/carbon/primitive/proc/handle_disabilities()
	if (disabilities & EPILEPSY)
		if ((prob(1) && paralysis < 10))
			to_chat(src, SPAN_WARNING("You have a seizure!"))
			Paralyse(10)
	if (disabilities & COUGHING)
		if ((prob(5) && paralysis <= 1))
			drop_item()
			spawn( 0 )
				emote("cough")
				return
	if (disabilities & TOURETTES)
		if ((prob(10) && paralysis <= 1))
			Stun(10)
			spawn( 0 )
				emote("twitch")
				return
	if (disabilities & NERVOUS)
		if (prob(10))
			stuttering = max(10, stuttering)

/mob/living/carbon/primitive/proc/handle_virus_updates()
	if(has_trait(/decl/trait/godmode))	return FALSE	//godmode
	if(bodytemperature > 406)
		for(var/datum/disease/D in viruses)
			D.cure()
		for (var/ID in virus2)
			var/datum/disease2/disease/V = virus2[ID]
			V.cure(src)

	for(var/obj/effect/decal/cleanable/O in view(1,src))
		if(istype(O,/obj/effect/decal/cleanable/blood))
			var/obj/effect/decal/cleanable/blood/B = O
			if(length(B.virus2))
				for (var/ID in B.virus2)
					var/datum/disease2/disease/V = B.virus2[ID]
					infect_virus2(src,V)

		else if(istype(O,/obj/effect/decal/cleanable/mucus))
			var/obj/effect/decal/cleanable/mucus/M = O

			if(length(M.virus2))
				for (var/ID in M.virus2)
					var/datum/disease2/disease/V = M.virus2[ID]
					infect_virus2(src,V)

	if(length(virus2))
		for (var/ID in virus2)
			var/datum/disease2/disease/V = virus2[ID]
			if(isnull(V)) // Trying to figure out a runtime error that keeps repeating
				CRASH("virus2 nulled before calling activate()")
			else
				V.activate(src)
			// activate may have deleted the virus
			if(!V) continue

			// check if we're immune
			if(V.antigen & src.antibodies)
				V.dead = 1

	return

/mob/living/carbon/primitive/proc/handle_temperature_damage(body_part, exposed_temperature, exposed_intensity)
	if(has_trait(/decl/trait/godmode)) return
	var/discomfort = min( abs(exposed_temperature - bodytemperature)*(exposed_intensity)/2000000, 1.0)
	//adjustFireLoss(2.5*discomfort)

	if(exposed_temperature > bodytemperature)
		adjustFireLoss(20.0*discomfort)

	else
		adjustFireLoss(5.0*discomfort)

/mob/living/carbon/primitive/proc/handle_chemicals_in_body()
	if(reagents && length(reagents.reagent_list))
		reagents.metabolize(src,alien)

	if (drowsyness)
		drowsyness--
		eye_blurry = max(2, eye_blurry)
		if (prob(5))
			sleeping += 1
			Paralyse(5)

	if(confused)
		confused = max(0, confused - 1)

	if(resting)
		dizziness = max(0, dizziness - 5)
	else
		dizziness = max(0, dizziness - 1)

	return //TODO: DEFERRED

/mob/living/carbon/primitive/proc/handle_regular_status_updates()
	if(stat == DEAD)	//DEAD. BROWN BREAD. SWIMMING WITH THE SPESS CARP
		blinded = 1
		silent = 0
	else				//ALIVE. LIGHTS ARE ON
		updatehealth()
		if(health < CONFIG_GET(/decl/configuration_entry/health_threshold_dead) || brain_op_stage == 4.0)
			death()
			blinded = 1
			stat = DEAD
			silent = 0
			return TRUE

		//UNCONSCIOUS. NO-ONE IS HOME
		if(getOxyLoss() > 25 || CONFIG_GET(/decl/configuration_entry/health_threshold_crit) > health)
			if( health <= 20 && prob(1) )
				spawn(0)
					emote("gasp")
			if(!reagents.has_reagent(/datum/reagent/inaprovaline))
				adjustOxyLoss(1)
			Paralyse(3)
		if(halloss > 100)
			to_chat(src, SPAN_NOTICE("You're in too much pain to keep going..."))
			for(var/mob/O in oviewers(src, null))
				O.show_message("<B>[src]</B> slumps to the ground, too weak to continue fighting.", 1)
			Paralyse(10)
			setHalLoss(99)

		if(paralysis)
			AdjustParalysis(-1)
			blinded = 1
			stat = UNCONSCIOUS
			if(halloss > 0)
				adjustHalLoss(-3)
		else if(sleeping)
			handle_dreams()
			adjustHalLoss(-3)
			sleeping = max(sleeping-1, 0)
			blinded = 1
			stat = UNCONSCIOUS
			if( prob(10) && health && !hal_crit )
				spawn(0)
					emote("snore")
		else if(resting)
			if(halloss > 0)
				adjustHalLoss(-3)
		//CONSCIOUS
		else
			stat = CONSCIOUS
			if(halloss > 0)
				adjustHalLoss(-1)

		//Eyes
		if(has_trait(/decl/trait/blind))	//disabled-blind, doesn't get better on its own
			blinded = 1
		else if(eye_blind)			//blindness, heals slowly over time
			eye_blind = max(eye_blind-1,0)
			blinded = 1
		else if(eye_blurry)			//blurry eyes heal slowly
			eye_blurry = max(eye_blurry-1, 0)

		//Ears
		if(has_trait(/decl/trait/deaf))		//disabled-deaf, doesn't get better on its own
			ear_deaf = max(ear_deaf, 1)
		else if(ear_deaf)			//deafness, heals slowly over time
			ear_deaf = max(ear_deaf-1, 0)
		else if(ear_damage < 25)	//ear damage heals slowly under this threshold. otherwise you'll need earmuffs
			ear_damage = max(ear_damage-0.05, 0)

		//Other
		if(stunned)
			AdjustStunned(-1)

		if(weakened)
			weakened = max(weakened-1,0)	//before you get mad Rockdtben: I done this so update_canmove isn't called multiple times

		if(stuttering)
			stuttering = max(stuttering-1, 0)

		if(silent)
			silent = max(silent-1, 0)

		if(druggy)
			druggy = max(druggy-1, 0)
	return TRUE

/mob/living/carbon/primitive/proc/handle_regular_hud_updates()
	if(stat == DEAD || (MUTATION_XRAY in mutations))
		sight |= SEE_TURFS
		sight |= SEE_MOBS
		sight |= SEE_OBJS
		see_in_dark = 8
		see_invisible = SEE_INVISIBLE_LEVEL_TWO
	else if(stat != DEAD)
		sight &= ~SEE_TURFS
		sight &= ~SEE_MOBS
		sight &= ~SEE_OBJS
		see_in_dark = 2
		see_invisible = SEE_INVISIBLE_LIVING

	hud_used?.update_elements()

	client.screen.Remove(GLOBL.global_hud.blurry, GLOBL.global_hud.druggy, GLOBL.global_hud.vimpaired)

	if(stat != DEAD && !blinded)
		if(has_trait(/decl/trait/nearsighted))
			client.screen += GLOBL.global_hud.vimpaired

		if(eye_blurry)
			client.screen += GLOBL.global_hud.blurry

		if(druggy)
			client.screen += GLOBL.global_hud.druggy

	if(stat != DEAD)
		if(machine)
			if(!machine.check_eye(src))
				reset_view(null)
		else
			if(client && !client.adminobs)
				reset_view(null)

	return TRUE

/mob/living/carbon/primitive/proc/handle_random_events()
	if(prob(1) && prob(2))
		spawn(0)
			emote("scratch")
			return

/mob/living/carbon/primitive/proc/handle_changeling()
	if(mind && mind.changeling)
		mind.changeling.regenerate(src)