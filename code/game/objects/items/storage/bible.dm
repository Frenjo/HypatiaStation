/obj/item/bible
	name = "bible"
	desc = "Apply to head repeatedly."
	icon = 'icons/obj/storage/bible.dmi'
	icon_state = "bible"
	throw_speed = 1
	throw_range = 5

	storage_type = /datum/storage

	var/mob/affecting = null
	var/deity_name = "Christ"

/obj/item/bible/booze
	desc = "To be applied to the head repeatedly."

	starts_with = list(
		/obj/item/reagent_holder/food/drinks/cans/beer = 2,
		/obj/item/cash = 3
	)

//BS12 EDIT
/* // All cult functionality moved to Null Rod
/obj/item/bible/proc/bless(mob/living/carbon/M)
	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		var/heal_amt = 10
		for(var/datum/organ/external/affecting in H.organs)
			if(affecting.heal_damage(heal_amt, heal_amt))
				H.UpdateDamageIcon()
	return

/obj/item/bible/attack(mob/living/M, mob/living/user)

	var/chaplain = 0
	if(user.mind && (user.mind.assigned_role == "Chaplain"))
		chaplain = 1


	M.attack_log += "\[[time_stamp()]\] <font color='orange'>Has been attacked with [src.name] by [user.name] ([user.ckey])</font>"
	user.attack_log += "\[[time_stamp()]\] <font color='red'>Used the [src.name] to attack [M.name] ([M.ckey])</font>"

	log_attack("<font color='red'>[user.name] ([user.ckey]) attacked [M.name] ([M.ckey]) with [src.name] (INTENT: [uppertext(user.a_intent)])</font>")

	if(!(ishuman(user) || ticker) && ticker.mode.name != "monkey")
		FEEDBACK_NOT_ENOUGH_DEXTERITY(user)
		return
	if(!chaplain)
		to_chat(user, "\red The book sizzles in your hands.")
		user.take_organ_damage(0,10)
		return

	if ((MUTATION_CLUMSY in user.mutations) && prob(50))
		to_chat(user, "\red The [src] slips out of your hand and hits your head.")
		user.take_organ_damage(10)
		user.Paralyse(20)
		return

//	if(..() == BLOCKED)
//		return

	if (M.stat !=2)
		if(M.mind && (M.mind.assigned_role == "Chaplain"))
			to_chat(user, "\red You can't heal yourself!")
			return
		/*if((M.mind in ticker.mode.cult) && (prob(20)))
			to_chat(M, "\red The power of [src.deity_name] clears your mind of heresy!")
			to_chat(user, "\red You see how [M]'s eyes become clear, the cult no longer holds control over him!")
			ticker.mode.remove_cultist(M.mind)*/
		if(ishuman(M) && prob(60))
			bless(M)
			for(var/mob/O in viewers(M, null))
				O.show_message(text("\red <B>[] heals [] with the power of [src.deity_name]!</B>", user, M), 1)
			to_chat(M, "\red May the power of [src.deity_name] compel you to be healed!")
			playsound(src.loc, "punch", 25, 1, -1)
		else
			var/mob/living/carbon/human/H = M
			if(ishuman(H) && !istype(H.head, /obj/item/clothing/head/helmet))
				M.adjustBrainLoss(10)
				to_chat(M, "\red You feel dumber.")
			for(var/mob/O in viewers(M, null))
				O.show_message(text("\red <B>[] beats [] over the head with []!</B>", user, M, src), 1)
			playsound(src.loc, "punch", 25, 1, -1)
	else if(M.stat == 2)
		for(var/mob/O in viewers(M, null))
			O.show_message(text("\red <B>[] smacks []'s lifeless corpse with [].</B>", user, M, src), 1)
		playsound(src.loc, "punch", 25, 1, -1)
	return
*/
/obj/item/bible/afterattack(atom/A, mob/user, proximity)
	if(!proximity)
		return
/*	if (isfloorturf(A))
		to_chat(user, "\blue You hit the floor with the bible.")
		if(user.mind && (user.mind.assigned_role == "Chaplain"))
			call(/obj/effect/rune/proc/revealrunes)(src)*/
	if(istype(user.mind?.assigned_job, /datum/job/chaplain))
		if(A.reagents?.has_reagent(/datum/reagent/water)) //blesses all the water in the holder
			to_chat(user, SPAN_INFO("You bless [A]."))
			var/water2holy = A.reagents.get_reagent_amount(/datum/reagent/water)
			A.reagents.del_reagent(/datum/reagent/water)
			A.reagents.add_reagent(/datum/reagent/water/holy, water2holy)

/obj/item/bible/attackby(obj/item/W, mob/user)
	if(isnotnull(storage?.use_sound))
		playsound(loc, storage.use_sound, 50, 1, -5)
	..()