/mob/var/suiciding = 0

// Checks that we're able to commit suicide, and then asks if we're sure. Returns TRUE if we are.
/mob/living/proc/confirm_suicide()
	if(stat == DEAD)
		to_chat(src, "You're already dead!")
		return FALSE

	if(!global.PCticker)
		to_chat(src, "You can't commit suicide before the game starts!")
		return FALSE

	if(!is_suicide_permitted())
		return FALSE

	if(suiciding)
		to_chat(src, "You're already committing suicide! Be patient!")
		return FALSE

	return alert(src, "Are you sure you want to commit suicide?", "Confirm Suicide", "Yes", "No") == "Yes"

/mob/living/carbon/confirm_suicide()
	. = ..()
	if(. && (!canmove || restrained()))	//just while I finish up the new 'fun' suiciding verb. This is to prevent metagaming via suicide
		to_chat(src, "You can't commit suicide whilst restrained! ((You can type Ghost instead however.))")
		return FALSE

/mob/living/proc/is_suicide_permitted()
	return TRUE

/mob/living/carbon/human/is_suicide_permitted()
	var/list/allowed = list(
		/decl/special_role/operative, /decl/special_role/traitor, /decl/special_role/wizard,
		/decl/special_role/revolutionary/head, /decl/special_role/cultist, /decl/special_role/changeling
	)
	for(var/T in allowed)
		if(mind.has_special_role(T))
			return TRUE

	message_admins("[ckey] has tried to suicide, but they were not permitted due to not being antagonist as human.", 1)
	to_chat(src, "No. Adminhelp if there is a legitimate reason.")
	return FALSE

// Suffocates us until we've taken the provided amount of damage in total.
/mob/living/proc/suffocate_ourselves(total_damage = 175)
	adjustOxyLoss(max(total_damage - getToxLoss() - getFireLoss() - getBruteLoss() - getOxyLoss(), 0))
	updatehealth()

/mob/living/carbon/human/verb/suicide()
	set hidden = 1

	if(!confirm_suicide())
		return

	suiciding = 1
	var/obj/item/held_item = get_active_hand()
	if(held_item)
		var/damagetype = held_item.suicide_act(src)
		if(damagetype)
			var/damage_mod = 1
			switch(damagetype)	//Sorry about the magic numbers.
								//brute = 1, burn = 2, tox = 4, oxy = 8
				if(15) //4 damage types
					damage_mod = 4

				if(6, 11, 13, 14) //3 damage types
					damage_mod = 3

				if(3, 5, 7, 9, 10, 12) //2 damage types
					damage_mod = 2

				if(1, 2, 4, 8) //1 damage type
					damage_mod = 1

				else //This should not happen, but if it does, everything should still work
					damage_mod = 1

			//Do 175 damage divided by the number of damage types applied.
			if(damagetype & BRUTELOSS)
				adjustBruteLoss(175 / damage_mod)

			if(damagetype & FIRELOSS)
				adjustFireLoss(175 / damage_mod)

			if(damagetype & TOXLOSS)
				adjustToxLoss(175 / damage_mod)

			if(damagetype & OXYLOSS)
				adjustOxyLoss(175 / damage_mod)

			//If something went wrong, just do normal oxyloss
			if(!(damagetype | BRUTELOSS) && !(damagetype | FIRELOSS) && !(damagetype | TOXLOSS) && !(damagetype | OXYLOSS))
				adjustOxyLoss(max(175 - getToxLoss() - getFireLoss() - getBruteLoss() - getOxyLoss(), 0))

			updatehealth()
			return

	visible_message(pick( \
		SPAN_DANGER("[src] is attempting to bite \his tongue off! It looks like \he's trying to commit suicide."), \
		SPAN_DANGER("[src] is jamming \his thumbs into \his eye sockets! It looks like \he's trying to commit suicide."), \
		SPAN_DANGER("[src] is twisting \his own neck! It looks like \he's trying to commit suicide."), \
		SPAN_DANGER("[src] is holding \his breath! It looks like \he's trying to commit suicide.") \
	))
	suffocate_ourselves()

/mob/living/brain/verb/suicide()
	set hidden = 1

	if(!confirm_suicide())
		return

	suiciding = 1
	visible_message(SPAN_DANGER("[src]'s brain is growing dull and lifeless. It looks like it's lost the will to live."))
	spawn(50)
		death(0)
		suiciding = 0

/mob/living/carbon/primitive/verb/suicide()
	set hidden = 1

	if(!confirm_suicide())
		return

	suiciding = 1
	//instead of killing them instantly, just put them at -175 health and let 'em gasp for a while
	visible_message(SPAN_DANGER("[src] is attempting to bite \his tongue. It looks like \he's trying to commit suicide."))
	suffocate_ourselves()

/mob/living/silicon/ai/verb/suicide()
	set hidden = 1

	power_down()

/mob/living/silicon/robot/verb/suicide()
	set hidden = 1

	power_down()

/mob/living/silicon/proc/power_down()
	if(!confirm_suicide())
		return

	suiciding = 1
	visible_message(SPAN_DANGER("[src] is powering down. It looks like \he's trying to commit suicide."))
	//put em at -175
	suffocate_ourselves(maxHealth * 2)

/mob/living/silicon/pai/verb/suicide()
	set category = "pAI Commands"
	set desc = "Kill yourself and become a ghost (You will receive a confirmation prompt)"
	set name = "pAI Suicide"
	var/answer = input(src, "REALLY kill yourself? This action can't be undone.", "Suicide", "No") in list ("Yes", "No")
	if(answer == "Yes")
		var/obj/item/paicard/card = loc
		card.removePersonality()
		var/turf/T = GET_TURF(card)
		T.visible_message(
			SPAN_INFO("[src] flashes a message across its screen, \"Wiping core files. Please acquire a new personality to continue using pAI device functions.\""),
			SPAN_INFO("[src] bleeps electronically.")
		)
		death(0)
	else
		to_chat(src, "Aborting suicide attempt.")

/mob/living/simple/slime/verb/suicide()
	set hidden = 1

	if(!confirm_suicide())
		return

	suiciding = 1
	setOxyLoss(100)
	adjustBruteLoss(100 - getBruteLoss())
	setToxLoss(100)
	setCloneLoss(100)
	updatehealth()