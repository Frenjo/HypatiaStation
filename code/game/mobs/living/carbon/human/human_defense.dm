/*
Contains most of the procs that are called when a mob is attacked by something

bullet_act
ex_act
meteor_act
emp_act

*/

/mob/living/carbon/human/bullet_act(obj/projectile/P, def_zone)

	if(isnotnull(wear_suit) && istype(wear_suit, /obj/item/clothing/suit/armor/laserproof))
		if(istype(P, /obj/projectile/energy))
			var/reflectchance = 40 - round(P.damage / 3)
			if(!(def_zone in list("chest", "groin")))
				reflectchance /= 2
			if(prob(reflectchance))
				visible_message(SPAN_DANGER("The [P.name] gets reflected by [src]'s [wear_suit.name]!"))

				P.reflect(src, 10)

				return -1 // complete projectile permutation

	if(check_shields(P.damage, "the [P.name]"))
		P.on_hit(src, 2)
		handle_suit_punctures(P.damage_type, P.damage)
		return 2

//BEGIN BOOK'S TASER NERF.
	if(istype(P, /obj/projectile/energy/electrode))
		var/obj/item/organ/external/select_area = get_organ(def_zone) // We're checking the outside, buddy!
		var/list/body_parts = list(head, wear_mask, wear_suit, wear_uniform, gloves, shoes) // What all are we checking?
		// var/deflectchance=90 //Is it a CRITICAL HIT with that taser?
		for(var/bp in body_parts) //Make an unregulated var to pass around.
			if(!bp)
				continue //Does this thing we're shooting even exist?
			if(bp && istype(bp, /obj/item/clothing)) // If it exists, and it's clothed
				var/obj/item/clothing/C = bp // Then call an argument C to be that clothing!
				if(C.body_parts_covered & select_area.body_part) // Is that body part being targeted covered?
					P.stamina = P.stamina * C.siemens_coefficient
		if(P.stamina <= 0)
			visible_message(SPAN_WARNING("The electrodes fail to shock [src] through their clothing!"))
			return
		P.on_hit(src)
		flash_pain()
		to_chat(src, SPAN_WARNING("You have been shot!"))

		var/obj/item/cloaking_device/C = locate(/obj/item/cloaking_device) in src
		if(C && C.active)
			C.attack_self(src)//Should shut it off
			update_icons()
			to_chat(src, SPAN_INFO("Your [C.name] was disrupted!"))
			Stun(2)

		if(istype(get_active_hand(), /obj/item/assembly/signaler))
			var/obj/item/assembly/signaler/signaler = get_active_hand()
			if(signaler.deadman && prob(80))
				src.visible_message(SPAN_WARNING("[src] triggers their deadman's switch!"))
				signaler.signal()

		return
//END TASER NERF

	var/obj/item/organ/external/organ = get_organ(check_zone(def_zone))
	var/armor = checkarmor(organ, "bullet")
	if((P.embed && prob(20 + max(P.damage - armor, -10))) && P.damage_type == BRUTE)
		var/obj/item/shard/shrapnel/SP = new()
		(SP.name) = "[P.name] shrapnel"
		(SP.desc) = "[SP.desc] It looks like it was fired from [P.shot_from]."
		SP.forceMove(src)
		organ.implants += SP
		visible_message(SPAN_DANGER("The projectile sticks in the wound!"))
		embedded_flag = 1
		src.verbs += /mob/living/proc/yank_out_object
		SP.add_blood(src)

	return (..(P , def_zone))


/mob/living/carbon/human/getarmor(def_zone, type)
	var/armorval = 0
	var/organnum = 0

	if(def_zone)
		if(isorgan(def_zone))
			return checkarmor(def_zone, type)
		var/obj/item/organ/external/affecting = get_organ(ran_zone(def_zone))
		return checkarmor(affecting, type)
		//If a specific bodypart is targetted, check how that bodypart is protected and return the value.

	//If you don't specify a bodypart, it checks ALL your bodyparts for protection, and averages out the values
	for(var/obj/item/organ/external/organ in organs)
		armorval += checkarmor(organ, type)
		organnum++
	return (armorval/max(organnum, 1))


/mob/living/carbon/human/proc/checkarmor(obj/item/organ/external/def_zone, type)
	if(!type)
		return 0
	var/protection = 0
	for(var/obj/item/worn in list(head, wear_mask, wear_suit, wear_uniform))
		if(isnotnull(worn.armor) && (worn.body_parts_covered & def_zone.body_part))
			protection += worn.armor[type]
	return protection

/mob/living/carbon/human/proc/check_head_coverage()
	var/list/body_parts = list(head, wear_mask, wear_suit, wear_uniform)
	for(var/bp in body_parts)
		if(!bp)
			continue
		if(bp && istype(bp, /obj/item/clothing))
			var/obj/item/clothing/C = bp
			if(C.body_parts_covered & HEAD)
				return TRUE
	return FALSE

/mob/living/carbon/human/proc/check_shields(damage = 0, attack_text = "the attack")
	if(l_hand && isitem(l_hand))//Current base is the prob(50-d/3)
		var/obj/item/I = l_hand
		if(I.IsShield() && (prob(50 - round(damage / 3))))
			visible_message(SPAN_DANGER("[src] blocks [attack_text] with the [l_hand.name]!"))
			return TRUE
	if(r_hand && isitem(r_hand))
		var/obj/item/I = r_hand
		if(I.IsShield() && (prob(50 - round(damage / 3))))
			visible_message(SPAN_DANGER("[src] blocks [attack_text] with the [r_hand.name]!"))
			return TRUE
	if(wear_suit && isitem(wear_suit))
		var/obj/item/I = wear_suit
		if(I.IsShield() && (prob(35)))
			visible_message(SPAN_DANGER("The reactive teleport system flings [src] clear of [attack_text]!"))
			var/list/turfs = list()
			for_no_type_check(var/turf/T, RANGE_TURFS(src, 6))
				if(isspace(T))
					continue
				if(T.density)
					continue
				if(T.x > world.maxx-6 || T.x < 6)
					continue
				if(T.y > world.maxy-6 || T.y < 6)
					continue
				turfs += T
			if(!length(turfs))
				turfs += pick(/turf in RANGE_TURFS(src, 6))
			var/turf/picked = pick(turfs)
			if(!isturf(picked))
				return
			forceMove(picked)
			return TRUE
	return FALSE

/mob/living/carbon/human/emp_act(severity)
	for(var/obj/item/organ/external/O  in organs)
		if(O.status & ORGAN_DESTROYED)
			continue
		O.emp_act(severity)
		for(var/obj/item/organ/internal/I  in O.internal_organs)
			if(I.robotic == 0)
				continue
			I.emp_act(severity)
	..() // This handles everything that we're carrying.

/mob/living/carbon/human/was_attacked(mob/living/attacker, being_cuffed = FALSE)
	if(isliving(attacker) && attacker != src)
		species.handle_attacked(src, attacker, being_cuffed)

/mob/living/carbon/human/attacked_by(obj/item/I, mob/living/user, def_zone)
	if(!I || !user)
		return FALSE

	var/target_zone = get_zone_with_miss_chance(user.get_target_zone(), src)
	if(user == src) // Attacking yourself can't miss
		target_zone = user.get_target_zone()
	if(!target_zone)
		visible_message(SPAN_DANGER("[user] misses [src] with \the [I]!"))
		return FALSE

	var/obj/item/organ/external/affecting = get_organ(target_zone)
	if(!affecting)
		return FALSE
	if(affecting.status & ORGAN_DESTROYED)
		to_chat(user, "What [affecting.display_name]?")
		return FALSE
	var/hit_area = affecting.display_name

	if((user != src) && check_shields(I.force, "the [I.name]"))
		return FALSE

	if(istype(I,/obj/item/card/emag))
		if(!(affecting.status & ORGAN_ROBOT))
			to_chat(user, SPAN_WARNING("That limb isn't robotic."))
			return
		if(affecting.sabotaged)
			to_chat(user, SPAN_WARNING("[src]'s [affecting.display_name] is already sabotaged!"))
		else
			to_chat(user, SPAN_WARNING("You sneakily slide [I] into the dataport on [src]'s [affecting.display_name] and short out the safeties."))
			var/obj/item/card/emag/emag = I
			emag.uses--
			affecting.sabotaged = 1
		return TRUE

	if(length(I.attack_verb))
		visible_message(SPAN_DANGER("[src] has been [pick(I.attack_verb)] in the [hit_area] with [I.name] by [user]!"))
	else
		visible_message(SPAN_DANGER("[src] has been attacked in the [hit_area] with [I.name] by [user]!"))

	var/armor = run_armor_check(affecting, "melee", "Your armor has protected your [hit_area].", "Your armor has softened hit to your [hit_area].")
	if(armor >= 2)
		return FALSE
	if(!I.force)
		return FALSE

	apply_damage(I.force, I.damtype, affecting, armor, is_sharp(I), has_edge(I), I)

	var/bloody = 0
	if(((I.damtype == BRUTE) || (I.damtype == STAMINA)) && prob(25 + (I.force * 2)))
		I.add_blood(src)	//Make the weapon bloody, not the person.
//		if(user.hand)	user.update_inv_l_hand()	//updates the attacker's overlay for the (now bloodied) weapon
//		else			user.update_inv_r_hand()	//removed because weapons don't have on-mob blood overlays
		if(prob(33))
			bloody = 1
			var/turf/location = loc
			if(isopenturf(location))
				location.add_blood(src)
			if(ishuman(user))
				var/mob/living/carbon/human/H = user
				if(get_dist(H, src) <= 1) //people with TK won't get smeared with blood
					H.bloody_body(src)
					H.bloody_hands(src)

		switch(hit_area)
			if("head")//Harder to score a stun but if you do it lasts a bit longer
				if(prob(I.force))
					apply_effect(20, PARALYZE, armor)
					visible_message(SPAN_DANGER("[src] has been knocked unconscious!"))
					if(src != user && I.damtype == BRUTE)
						var/decl/special_role/revolutionary/rev_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
						rev_role.deconvert(mind)

				if(bloody)//Apply blood
					if(isnotnull(wear_mask))
						wear_mask.add_blood(src)
						update_inv_wear_mask(0)
					if(isnotnull(head))
						head.add_blood(src)
						update_inv_head(0)
					if(isnotnull(glasses) && prob(33))
						glasses.add_blood(src)
						update_inv_glasses(0)

			if("chest")//Easier to score a stun but lasts less time
				if(prob((I.force + 10)))
					//apply_effect(5, WEAKEN, armor)
					apply_effect(6, WEAKEN, armor)
					visible_message(SPAN_DANGER("[src] has been knocked down!"))

				if(bloody)
					bloody_body(src)
	return TRUE

/mob/living/carbon/human/proc/bloody_hands(mob/living/source, amount = 2)
	if(gloves)
		gloves.add_blood(source)
		gloves.transfer_blood = amount
		gloves.bloody_hands_mob = source
	else
		add_blood(source)
		bloody_hands = amount
		bloody_hands_mob = source
	update_inv_gloves()		//updates on-mob overlays for bloody hands and/or bloody gloves

/mob/living/carbon/human/proc/bloody_body(mob/living/source)
	if(isnotnull(wear_suit))
		wear_suit.add_blood(source)
		update_inv_wear_suit(0)
	if(isnotnull(wear_uniform))
		wear_uniform.add_blood(source)
		update_inv_wear_uniform(0)

/mob/living/carbon/human/proc/handle_suit_punctures(damtype, damage)
	if(!wear_suit)
		return
	if(!istype(wear_suit, /obj/item/clothing/suit/space))
		return
	if(damtype != BURN && damtype != BRUTE)
		return

	var/obj/item/clothing/suit/space/SS = wear_suit
	var/penetrated_dam = max(0, (damage - max(0, (SS.breach_threshold - SS.damage))))
	if(penetrated_dam)
		SS.create_breaches(damtype, penetrated_dam)

// Every layer that's covering us gets its own chance to stop it.
/mob/living/carbon/human/clothing_stops_disease(body_part)
	var/list/obj/item/layers
	switch(body_part)
		if(HEAD)
			layers = list(head, wear_mask)
		if(UPPER_TORSO) // Arms and legs included.
			layers = list(wear_suit, wear_uniform)
		if(HANDS)
			layers = list((wear_suit?.body_parts_covered & HANDS) ? wear_suit : null, gloves)
		if(FEET)
			layers = list((wear_suit?.body_parts_covered & FEET) ? wear_suit : null, shoes)

	for(var/obj/item/clothing/layer in layers)
		if(!prob((layer.permeability_coefficient * 100) - 1))
			return TRUE
	return FALSE

// Our limbs handle this by themselves when they're hit.
/mob/living/carbon/human/embed_thrown_object(obj/object)
	return

/mob/living/carbon/human/ex_act(severity)
	if(!blinded)
		flash_screen()

	var/shielded = 0
	var/b_loss = null
	var/f_loss = null
	switch(severity)
		if(EX_ACT_DEVASTATING)
			b_loss += 500
			if(!prob(getarmor(null, "bomb")))
				gib()
				return
			else
				var/atom/target = get_edge_target_turf(src, get_dir(src, get_step_away(src, src)))
				throw_at(target, 200, 4)
			//return
//				var/atom/target = get_edge_target_turf(user, get_dir(src, get_step_away(user, src)))
				//user.throw_at(target, 200, 4)

		if(2.0)
			if(!shielded)
				b_loss += 60

			f_loss += 60

			if(prob(getarmor(null, "bomb")))
				b_loss = b_loss / 1.5
				f_loss = f_loss / 1.5

			if(!istype(l_ear, /obj/item/clothing/ears/earmuffs) && !istype(r_ear, /obj/item/clothing/ears/earmuffs))
				ear_damage += 30
				adjust_deafness(120)
			if(prob(70) && !shielded)
				Paralyse(10)

		if(3.0)
			b_loss += 30
			if(prob(getarmor(null, "bomb")))
				b_loss = b_loss/2
			if(!istype(l_ear, /obj/item/clothing/ears/earmuffs) && !istype(r_ear, /obj/item/clothing/ears/earmuffs))
				ear_damage += 15
				adjust_deafness(60)
			if(prob(50) && !shielded)
				Paralyse(10)

	var/update = 0

	// focus most of the blast on one organ
	var/obj/item/organ/external/take_blast = pick(organs)
	update |= take_blast.take_damage(b_loss * 0.9, f_loss * 0.9, used_weapon = "Explosive blast")

	// distribute the remaining 10% on all limbs equally
	b_loss *= 0.1
	f_loss *= 0.1

	var/weapon_message = "Explosive Blast"

	for(var/obj/item/organ/external/temp in organs)
		switch(temp.organ_tag)
			if("head")
				update |= temp.take_damage(b_loss * 0.2, f_loss * 0.2, used_weapon = weapon_message)
			if("chest")
				update |= temp.take_damage(b_loss * 0.4, f_loss * 0.4, used_weapon = weapon_message)
			if("l_arm")
				update |= temp.take_damage(b_loss * 0.05, f_loss * 0.05, used_weapon = weapon_message)
			if("r_arm")
				update |= temp.take_damage(b_loss * 0.05, f_loss * 0.05, used_weapon = weapon_message)
			if("l_leg")
				update |= temp.take_damage(b_loss * 0.05, f_loss * 0.05, used_weapon = weapon_message)
			if("r_leg")
				update |= temp.take_damage(b_loss * 0.05, f_loss * 0.05, used_weapon = weapon_message)
			if("r_foot")
				update |= temp.take_damage(b_loss * 0.05, f_loss * 0.05, used_weapon = weapon_message)
			if("l_foot")
				update |= temp.take_damage(b_loss * 0.05, f_loss * 0.05, used_weapon = weapon_message)
			if("r_hand")
				update |= temp.take_damage(b_loss * 0.05, f_loss * 0.05, used_weapon = weapon_message)
			if("l_hand")
				update |= temp.take_damage(b_loss * 0.05, f_loss * 0.05, used_weapon = weapon_message)
	if(update)
		UpdateDamageIcon()

/mob/living/carbon/human/blob_act()
	if(stat == DEAD)
		return
	to_chat(src, SPAN_WARNING("The blob attacks you!"))
	var/dam_zone = pick("chest", "l_hand", "r_hand", "l_leg", "r_leg")
	var/obj/item/organ/external/affecting = get_organ(ran_zone(dam_zone))
	apply_damage(rand(30, 40), BRUTE, affecting, run_armor_check(affecting, "melee"))

/mob/living/carbon/human/meteorhit(obj/O)
	visible_message(SPAN_DANGER("[src] has been hit by [O]!"))
	if(health > 0)
		var/obj/item/organ/external/affecting = get_organ(pick("chest", "chest", "chest", "head"))
		if(!affecting)
			return
		if(istype(O, /obj/effect/immovablerod))
			if(affecting.take_damage(101, 0))
				UpdateDamageIcon()
		else
			if(affecting.take_damage((istype(O, /obj/effect/meteor/small) ? 10 : 25), 30))
				UpdateDamageIcon()
		updatehealth()
	return

/mob/living/carbon/human/take_animal_damage(mob/living/attacker, damage)
	var/obj/item/organ/external/affecting = get_organ(ran_zone(pick("chest", "l_hand", "r_hand", "l_leg", "r_leg")))
	apply_damage(damage, attacker.melee_damage_type, affecting, run_armor_check(affecting, "melee"))

/mob/living/carbon/human/attack_slime(mob/living/simple/slime/M)
	if(M.Victim)
		return // can't attack while eating!

	if(health > -100)
		was_attacked(M)
		visible_message(SPAN_DANGER("The [M.name] glomps [src]!"))

		var/damage = rand(1, 3)

		if(isslimeadult(M))
			damage = rand(10, 35)
		else
			damage = rand(5, 25)


		var/dam_zone = pick("head", "chest", "l_arm", "r_arm", "l_leg", "r_leg", "groin")

		var/obj/item/organ/external/affecting = get_organ(ran_zone(dam_zone))
		var/armor_block = run_armor_check(affecting, "melee")
		apply_damage(damage, BRUTE, affecting, armor_block)

		if(M.powerlevel > 0)
			var/stunprob = 10
			var/power = M.powerlevel + rand(0,3)

			switch(M.powerlevel)
				if(1 to 2)
					stunprob = 20
				if(3 to 4)
					stunprob = 30
				if(5 to 6)
					stunprob = 40
				if(7 to 8)
					stunprob = 60
				if(9)
					stunprob = 70
				if(10)
					stunprob = 95

			if(prob(stunprob))
				M.powerlevel -= 3
				if(M.powerlevel < 0)
					M.powerlevel = 0

				visible_message(SPAN_DANGER("The [M.name] has shocked [src]!"))

				Weaken(power)
				make_stutter(power)
				Stun(power)

				make_sparks(5, TRUE, src)

				if(prob(stunprob) && M.powerlevel >= 8)
					adjustFireLoss(M.powerlevel * rand(6, 10))

		updatehealth()

	return

//Added a safety check in case you want to shock a human mob directly through electrocute_act.
/mob/living/carbon/human/electrocute_act(shock_damage, obj/source, siemens_coeff = 1.0, safety = 0)
	if(!safety)
		if(gloves)
			var/obj/item/clothing/gloves/G = gloves
			siemens_coeff = G.siemens_coefficient
	return ..(shock_damage, source, siemens_coeff)