/mob/living/bot/security/secbot
	name = "securitron"
	desc = "A little security robot. He looks less than thrilled."
	icon = 'icons/mob/bot/securitron.dmi'
	icon_state = "secbot0"

	health = 25
	maxHealth = 25

	model_version = "1.3"

	/// It beats simplemobs to death
	var/next_harm_time = 0

/mob/living/bot/security/secbot/beepsky
	name = "Officer Beep O'sky"
	desc = "It's Officer Beep O'sky! Powered by a potato and a shot of whiskey."
	idcheck = FALSE
	auto_patrol = TRUE

/mob/living/bot/security/secbot/armsky
	name = "Sergeant-at-Armsky"
	desc = "It's Sergeant-at-Armsky! Powered by a potato and a shot of whiskey, protecting the armoury 'til the end of time."
	idcheck = TRUE
	arrest_type = TRUE

/mob/living/bot/security/secbot/pingsky
	name = "Officer Pingsky"
	desc = "It's Officer Pingsky! Powered by a potato and a shot of whiskey, protecting the home of its robotic kin."
	idcheck = TRUE

/mob/living/bot/security/secbot/attack_weapon(obj/item/W, mob/user)
	. = ..()
	if(. && isnull(target)) // Retaliates against whoever hit it.
		target = user
		mode = SECBOT_HUNT

/mob/living/bot/security/secbot/stun_whack(mob/living/carbon/criminal)
	if(ishuman(criminal))
		..()

/mob/living/bot/security/secbot/can_reach_target()
	return ..() && isturf(target.loc)

/mob/living/bot/security/secbot/attack_target()
	if(iscarbon(target))
		return ..()

	if(!issimple(target) || world.time <= next_harm_time)
		return

	//just harmbaton them until dead
	next_harm_time = world.time + 15
	swing_baton()
	visible_message(SPAN_DANGER("[src] beats [target] with the stun baton!"))

	var/mob/living/simple/S = target
	S.AdjustStunned(10)
	S.adjustBruteLoss(15)
	if(S.stat)
		frustration = 8
		gloat()

// No expletive laden voice line please and thank you. -Frenjo
/mob/living/bot/security/secbot/gloat()
	playsound(src, pick('sound/voice/bgod.ogg', 'sound/voice/biamthelaw.ogg', 'sound/voice/bsecureday.ogg', 'sound/voice/bradio.ogg'/*, 'sound/voice/binsult.ogg'*/, 'sound/voice/bcreep.ogg'), 50, 0)

/mob/living/bot/security/secbot/play_alert_sound()
	playsound(src, pick('sound/voice/bcriminal.ogg', 'sound/voice/bjustice.ogg', 'sound/voice/bfreeze.ogg'), 50, 0)

/mob/living/bot/security/secbot/get_threat_level(mob/living/suspect)
	if(istype(suspect, /mob/living/simple/hostile))
		return suspect.stat == DEAD ? 0 : 4
	return ..()

/mob/living/bot/security/secbot/assess_lesser_form(mob/living/carbon/suspect)
	return idcheck ? 4 : 0

/mob/living/bot/security/secbot/assess_equipment(mob/living/carbon/human/perp)
	if(!idcheck || allowed(perp))
		return 0
	return ..()

/mob/living/bot/security/secbot/drop_parts(turf/T)
	var/obj/item/secbot_assembly/Sa = new /obj/item/secbot_assembly(T)
	Sa.build_step = 1
	Sa.add_overlay("hs_hole")
	Sa.created_name = name
	..()

	//var/obj/item/melee/baton/B = new /obj/item/melee/baton(T)
	//B.charges = 0
	new /obj/item/melee/baton(T)

	if(prob(50))
		new /obj/item/robot_part/l_arm(T)

// Secbot Assembly
/obj/item/clothing/head/helmet/attack_by(obj/item/attacking_item, mob/user)
	if(!issignaler(attacking_item))
		return ..()

	if(type != /obj/item/clothing/head/helmet) //Eh, but we don't want people making secbots out of space helmets.
		return ..()

	if(!astype(attacking_item, /obj/item/assembly/signaler).secured)
		return ..()

	qdel(attacking_item)
	var/obj/item/secbot_assembly/assembly = new /obj/item/secbot_assembly()
	user.put_in_hands(assembly)
	to_chat(user, SPAN_INFO("You add the signaler to the helmet."))
	user.drop_from_inventory(src)
	qdel(src)
	return TRUE

/obj/item/secbot_assembly
	name = "helmet/signaler assembly"
	desc = "Some sort of bizarre assembly."
	icon = 'icons/mob/bot/securitron.dmi'
	icon_state = "helmet_signaler"
	item_state = "helmet"

	var/build_step = 0
	var/created_name = "Securitron" // To preserve the name if it's a unique securitron I guess

/obj/item/secbot_assembly/initialise()
	. = ..()
	add_component(/datum/component/renameable/unfinished, nameof(created_name))

/obj/item/secbot_assembly/attack_by(obj/item/I, mob/user)
	if(iswelder(I) && !build_step)
		var/obj/item/welding_torch/WT = I
		if(WT.remove_fuel(0, user))
			build_step++
			playsound(src, 'sound/items/Welder.ogg', 100, 1)
			add_overlay("hs_hole")
			to_chat(user, SPAN_INFO("You weld a hole in \the [src]!"))
		return TRUE

	if(isprox(I) && build_step == 1)
		user.drop_item()
		build_step++
		name = "helmet/signaler/prox sensor assembly"
		add_overlay("hs_eye")
		to_chat(user, SPAN_INFO("You add the prox sensor to \the [src]!"))
		qdel(I)
		return TRUE

	if((istype(I, /obj/item/robot_part/l_arm) || istype(I, /obj/item/robot_part/r_arm)) && build_step == 2)
		user.drop_item()
		build_step++
		name = "helmet/signaler/prox sensor/robot arm assembly"
		add_overlay("hs_arm")
		to_chat(user, SPAN_INFO("You add the robot arm to \the [src]!"))
		qdel(I)
		return TRUE

	if(istype(I, /obj/item/melee/baton) && build_step >= 3)
		user.drop_item()
		build_step++
		var/mob/living/bot/security/secbot/bot = new /mob/living/bot/security/secbot(GET_TURF(src))
		bot.name = created_name
		to_chat(user, SPAN_INFO("You complete the Securitron! Beep boop."))
		qdel(I)
		qdel(src)
		return TRUE

	return ..()