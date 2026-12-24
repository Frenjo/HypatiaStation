/*
 * Primitives
 *
 * Small creatures which are the lesser form of a species but aren't one themselves, such as diona nymphs.
 * This holds everything that they share and shouldn't be spawned itself.
 */
/mob/living/carbon/primitive
	icon = 'icons/mob/monkey.dmi'
	gender = NEUTER
	pass_flags = PASS_FLAG_TABLE
	update_icon = 0		///no need to call regenerate_icon

	hud_type = /datum/hud/nymph

	mob_swap_flags = MONKEY|SLIME|SIMPLE_ANIMAL
	mob_push_flags = MONKEY|SLIME|SIMPLE_ANIMAL|ALIEN

	var/obj/item/clothing/head/head = null	// The hat that it's wearing.
	var/obj/item/card/id/id_store = null	// Fix for station bounced radios -- Skie
	var/greaterform								// The species that this turns into when humanised.
	var/original_name = null					// The name of the person that this used to be, or null if it's never been one.
	//var/uni_append = "12C4E2"					// Small appearance modifier for different species.
	var/list/uni_append = list(0x12C, 0x4E2)	// Same as above for DNA2.
	var/update_muts = 1							// Monkey gene must be set at start.
	var/alien = 0								//Used for reagent metabolism.
	// The typepaths of the emotes that it sometimes does when nobody's controlling it.
	var/list/idle_emotes = list(/decl/emote/scratch, /decl/emote/jump, /decl/emote/roll, /decl/emote/tail)

/mob/living/carbon/primitive/New()
	create_reagents(1000)

	if(name == initial(name)) // Anything with its own name keeps it.
		name = "[name] ([rand(1, 1000)])"
		real_name = name

	if(!(dna))
		if(gender == NEUTER)
			gender = pick(MALE, FEMALE)
		dna = new /datum/dna(null)
		dna.real_name = real_name
		dna.ResetSE()
		dna.ResetUI()
		//dna.uni_identity = "00600200A00E0110148FC01300B009"
		//dna.SetUI(list(0x006,0x002,0x00A,0x00E,0x011,0x014,0x8FC,0x013,0x00B,0x009))
		//dna.struc_enzymes = "43359156756131E13763334D1C369012032164D4FE4CD61544B6C03F251B6C60A42821D26BA3B0FD6"
		//dna.SetSE(list(0x433,0x591,0x567,0x561,0x31E,0x137,0x633,0x34D,0x1C3,0x690,0x120,0x321,0x64D,0x4FE,0x4CD,0x615,0x44B,0x6C0,0x3F2,0x51B,0x6C6,0x0A4,0x282,0x1D2,0x6BA,0x3B0,0xFD6))
		dna.unique_enzymes = md5(name)

		// We're a lesser form.
		dna.SetSEState(GLOBL.dna_data.monkey_block, 1)
		dna.SetSEValueRange(GLOBL.dna_data.monkey_block, 0xDAC, 0xFFF)
		// Fix gender
		dna.SetUIState(DNA_UI_GENDER, gender != MALE, 1)

		// Set the blocks to uni_append, if needed.
		if(length(uni_append))
			for(var/b in 1 to length(uni_append))
				dna.SetUIValue(DNA_UI_LENGTH - (length(uni_append) - b), uni_append[b], 1)
		dna.UpdateUI()

		update_muts=1

	. = ..()
	update_icons()

/mob/living/carbon/primitive/is_lesser_form()
	return TRUE

/mob/living/carbon/primitive/get_virus_species()
	return greaterform

/mob/living/carbon/primitive/movement_delay()
	. = ..()
	if(isnotnull(reagents))
		if(reagents.has_reagent(/datum/reagent/hyperzine) || reagents.has_reagent(/datum/reagent/drink/cold/nuka_cola))
			return -1

	var/health_deficiency = (100 - health)
	if(health_deficiency >= 45)
		. += (health_deficiency / 25)

	if(bodytemperature < 283.222)
		. += (283.222 - bodytemperature) / 10 * 1.75

	. += CONFIG_GET(/decl/configuration_entry/monkey_delay)

/mob/living/carbon/primitive/can_handle_topic(mob/user)
	. = ..()
	if(!.)
		return
	if(user.stat || user.restrained())
		return FALSE
	if(!in_range(src, user))
		return FALSE

/mob/living/carbon/primitive/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(topic.has("item"))
		var/obj/effect/equip_e/primitive/O = new /obj/effect/equip_e/primitive()
		O.source = user
		O.target = src
		O.item = user.get_active_hand()
		O.s_loc = user.loc
		O.t_loc = loc
		O.place = topic.get_str("item")
		requests += O
		spawn(0)
			O.process()

/mob/living/carbon/primitive/meteorhit(obj/O as obj)
	visible_message(SPAN_WARNING("[src] has been hit by [O]!"))
	if(health > 0)
		var/shielded = 0
		adjustBruteLoss(30)
		if ((O.icon_state == "flaming" && !( shielded )))
			adjustFireLoss(40)
		health = 100 - getOxyLoss() - getToxLoss() - getFireLoss() - getBruteLoss()
	return

//mob/living/carbon/primitive/bullet_act(var/obj/projectile/Proj)taken care of in living

/mob/living/carbon/primitive/attack_paw(mob/M as mob)
	..()

	if(M.a_intent == INTENT_HELP)
		help_shake_act(M)
	else
		if(M.a_intent == INTENT_HARM && !istype(M.wear_mask, /obj/item/clothing/mask/muzzle))
			if ((prob(75) && health > 0))
				playsound(loc, 'sound/weapons/melee/bite.ogg', 50, 1, -1)
				visible_message(SPAN_DANGER("[M] bites [src]!")) // "bites" sounds much better than "has bit" or "has bitten"
				var/damage = rand(1, 5)
				adjustBruteLoss(damage)
				health = 100 - getOxyLoss() - getToxLoss() - getFireLoss() - getBruteLoss()
				if(iscarbon(M))
					var/mob/living/carbon/biter = M
					biter.spread_jungle_fever(src)
			else
				visible_message(SPAN_DANGER("[M] attempted to bite [src]!"))
	return

/mob/living/carbon/primitive/attack_hand(mob/living/carbon/human/M as mob)
	if(!global.PCticker)
		to_chat(M, SPAN_WARNING("You cannot attack people before the game has started."))
		return

	if(M.a_intent == INTENT_HARM && M.is_lesser_form()) // They bite instead of punching.
		attack_paw(M)
		return

	if(M.gloves && istype(M.gloves,/obj/item/clothing/gloves))
		var/obj/item/clothing/gloves/G = M.gloves
		if(G.cell)
			if(M.a_intent == INTENT_HARM) //Stungloves. Any contact will stun the alien.
				if(G.cell.charge >= 2500)
					G.cell.use(2500)
					Weaken(5)
					if (stuttering < 5)
						stuttering = 5
					Stun(5)

					visible_message(
						SPAN_DANGER("[M] touches [src] with [G]!"),
						SPAN_DANGER("You touch [src] with your [G]!"),
						SPAN_WARNING("You hear someone fall!")
					)
					return
				else
					to_chat(M, SPAN_WARNING("Not enough charge!"))
					return

	if(M.a_intent == INTENT_HELP)
		help_shake_act(M)
	else
		if(M.a_intent == INTENT_HARM)
			if ((prob(75) && health > 0))
				visible_message(SPAN_DANGER("[M] punches [src]!"))
				playsound(loc, "punch", 25, 1, -1)
				var/damage = rand(5, 10)
				if (prob(40))
					damage = rand(10, 15)
					if (get_status_effect_time(/datum/status_effect/incapacitating/paralysed) < 10 SECONDS)
						Paralyse(rand(10, 15))
						spawn(0)
							visible_message(SPAN_DANGER("[M] knocks out [src]!"))
							return
				adjustBruteLoss(damage)
				updatehealth()
			else
				playsound(loc, 'sound/weapons/melee/punchmiss.ogg', 25, 1, -1)
				visible_message(SPAN_DANGER("[M] attempts to punch [src], but misses!"))
		else
			if(M.a_intent == INTENT_GRAB)
				if (M == src || anchored)
					return

				var/obj/item/grab/G = new /obj/item/grab(M, src )

				M.put_in_active_hand(G)

				grabbed_by += G
				G.synch()

				LAssailant = M

				playsound(loc, 'sound/weapons/melee/thudswoosh.ogg', 50, 1, -1)
				visible_message(SPAN_WARNING("[M] grabs [src] passively."))
			else
				if (!( is_paralysed() ))
					if (prob(25))
						Paralyse(2)
						playsound(loc, 'sound/weapons/melee/thudswoosh.ogg', 50, 1, -1)
						visible_message(SPAN_DANGER("[M] pushes down [src]!"))
					else
						drop_item()
						playsound(loc, 'sound/weapons/melee/thudswoosh.ogg', 50, 1, -1)
						visible_message(SPAN_DANGER("[M] disarms [src]!"))
	return

/mob/living/carbon/primitive/attack_slime(mob/living/simple/slime/M as mob)
	if(!global.PCticker)
		to_chat(M, SPAN_WARNING("You cannot attack people before the game has started."))
		return

	if(M.Victim) return // can't attack while eating!

	if (health > -100)
		visible_message(SPAN_DANGER("\The [M] glomps [src]!"))

		var/damage = 0
		if(isslimeadult(M))
			damage = rand(20, 40)
		else
			damage = rand(5, 35)

		adjustBruteLoss(damage)

		if(M.powerlevel > 0)
			var/stunprob = 10
			var/power = M.powerlevel + rand(0,3)

			switch(M.powerlevel)
				if(1 to 2) stunprob = 20
				if(3 to 4) stunprob = 30
				if(5 to 6) stunprob = 40
				if(7 to 8) stunprob = 60
				if(9) 	   stunprob = 70
				if(10) 	   stunprob = 95

			if(prob(stunprob))
				M.powerlevel -= 3
				if(M.powerlevel < 0)
					M.powerlevel = 0

				visible_message(SPAN_DANGER("\The [M] shocks [src]!"))

				Weaken(power)
				if(stuttering < power)
					stuttering = power
				Stun(power)

				make_sparks(5, TRUE, src)

				if(prob(stunprob) && M.powerlevel >= 8)
					adjustFireLoss(M.powerlevel * rand(6, 10))


		updatehealth()

	return

/mob/living/carbon/primitive/Stat()
	..()
	statpanel(PANEL_STATUS)
	stat("Intent: ", "[a_intent]")
	stat("Move Mode: ", "[move_intent.name]")
	if(client && mind)
		if(client.statpanel == PANEL_STATUS)
			if(mind.changeling)
				stat("Chemical Storage", mind.changeling.chem_charges)
				stat("Genetic Damage Time", mind.changeling.geneticdamage)
	return

/mob/living/carbon/primitive/var/temperature_resistance = T0C + 75

/mob/living/carbon/primitive/emp_act(severity)
	if(id_store) id_store.emp_act(severity)
	..()

/mob/living/carbon/primitive/ex_act(severity)
	if(!blinded)
		flash_screen()

	switch(severity)
		if(EX_ACT_DEVASTATING)
			if(stat != DEAD)
				adjustBruteLoss(200)
				health = 100 - getOxyLoss() - getToxLoss() - getFireLoss() - getBruteLoss()
		if(EX_ACT_HEAVY)
			if(stat != DEAD)
				adjustBruteLoss(60)
				adjustFireLoss(60)
				health = 100 - getOxyLoss() - getToxLoss() - getFireLoss() - getBruteLoss()
		if(EX_ACT_LIGHT)
			if(stat != DEAD)
				adjustBruteLoss(30)
				health = 100 - getOxyLoss() - getToxLoss() - getFireLoss() - getBruteLoss()
			if(prob(50))
				Paralyse(10)
		else
	return

/mob/living/carbon/primitive/blob_act()
	if(stat != DEAD)
		adjustFireLoss(60)
		health = 100 - getOxyLoss() - getToxLoss() - getFireLoss() - getBruteLoss()
	if(prob(50))
		Paralyse(10)
	if(stat == DEAD && client)
		gib()
		return
	if(stat == DEAD && !client)
		gibs(loc, viruses)
		qdel(src)
		return

/mob/living/carbon/primitive/say(message, decl/language/speaking = null, verbage = "says", alt_name = "", italics = 0, message_range = world.view, list/used_radios = list())
	if(stat)
		return

	if(copytext(message, 1, 2) == "*")
		return emote(copytext(message, 2))

	if(length(speak_emote))
		verbage = pick(speak_emote)

	message = capitalize(trim_left(message))

	..(message, speaking, verbage, alt_name, italics, message_range, used_radios)

/mob/living/carbon/primitive/clothing_stops_disease(body_part)
	if(body_part != HEAD || !istype(head, /obj/item/clothing))
		return FALSE
	return !prob((head.permeability_coefficient * 100) - 1)

/mob/living/carbon/primitive/are_eyes_covered()
	return ..() || isnotnull(head) && HAS_ITEM_FLAGS(head, ITEM_FLAG_COVERS_EYES)

/mob/living/carbon/primitive/is_mouth_covered()
	return ..() || isnotnull(head) && HAS_ITEM_FLAGS(head, ITEM_FLAG_COVERS_MOUTH)

/mob/living/carbon/primitive/burn_skin(burn_amount)
	if(MUTATION_COLD_RESISTANCE in mutations)
		return FALSE
	adjustFireLoss(burn_amount)
	updatehealth()
	return TRUE