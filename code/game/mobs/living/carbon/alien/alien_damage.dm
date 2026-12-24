/mob/living/carbon/alien/ex_act(severity)
	if(!blinded)
		flash_screen()

	var/b_loss = null
	var/f_loss = null
	switch (severity)
		if(EX_ACT_DEVASTATING)
			b_loss += 500
			gib()
			return

		if(EX_ACT_HEAVY)
			b_loss += 60

			f_loss += 60

			ear_damage += 30
			adjust_deafness(120)

		if(EX_ACT_LIGHT)
			b_loss += 30
			if(prob(50))
				Paralyse(1)
			ear_damage += 15
			adjust_deafness(60)

	adjustBruteLoss(b_loss)
	adjustFireLoss(f_loss)

	updatehealth()

/mob/living/carbon/alien/blob_act()
	if(stat == DEAD)
		return
	var/shielded = 0

	var/damage = null
	if(stat != DEAD)
		damage = rand(10, 30)

	if(shielded)
		damage /= 4

		//paralysis += 1

	to_chat(src, SPAN_WARNING("The blob attacks you!"))

	adjustFireLoss(damage)

	updatehealth()
	return