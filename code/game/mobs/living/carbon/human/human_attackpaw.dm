/mob/living/carbon/human/attack_paw(mob/M)
	. = ..()
	if(M.a_intent == INTENT_HELP)
		help_shake_act(M)
	else
		if(istype(wear_mask, /obj/item/clothing/mask/muzzle))
			return

		was_attacked(M)
		// "bites" sounds much better than "has bit" or "has bitten"
		visible_message(SPAN_DANGER("[M] bites [src]!"))

		var/damage = rand(1, 3)
		var/dam_zone = pick("chest", "l_hand", "r_hand", "l_leg", "r_leg")
		var/obj/item/organ/external/affecting = get_organ(ran_zone(dam_zone))
		apply_damage(damage, BRUTE, affecting, run_armor_check(affecting, "melee"))

		if(iscarbon(M))
			var/mob/living/carbon/biter = M
			biter.spread_jungle_fever(src)