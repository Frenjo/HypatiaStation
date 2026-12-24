/mob/living/carbon/primitive/get_examine_text(mob/user)
	. = ..()
	if(isnotnull(head))
		. += SPAN_INFO("It has [icon2html(head, user)] <em>\a [head]</em> on its head.")
	if(isnotnull(back))
		. += SPAN_INFO("It has [icon2html(back, user)] <em>\a [back]</em> on its back.")
	if(isnotnull(r_hand))
		. += SPAN_INFO("It has [icon2html(r_hand, user)] <em>\a [r_hand]</em> in its mouth.")

	if(getBruteLoss())
		if(getBruteLoss() < 30)
			. += SPAN_WARNING("It has minor bruising.")
		else
			. += SPAN_DANGER("It has severe bruising!")
	if(getFireLoss())
		if(getFireLoss() < 30)
			. += SPAN_WARNING("It has minor burns.")
		else
			. += SPAN_DANGER("It has severe burns!")

	if(stat == DEAD)
		. += SPAN_DEADSAY("It is limp and unresponsive, with no signs of life.")
	else if(stat == UNCONSCIOUS)
		. += SPAN_WARNING("It isn't responding to anything around it; it seems to be asleep.")

	if(digitalcamo)
		. += SPAN_INFO("It is repulsively uncanny!")

	. += SPAN_INFO_B("*---------*")