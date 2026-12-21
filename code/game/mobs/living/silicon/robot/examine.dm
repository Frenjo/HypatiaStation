/mob/living/silicon/robot/get_examine_header(mob/user)
	. = list()
	. += SPAN_INFO_B("*---------*")
	. += SPAN_INFO("This is [icon2html(src, user)] <em>[src]</em>, \a <em>[model.display_name] [braintype]</em>!")
	if(desc)
		. += SPAN_INFO(desc)

// Returns any lines about how we can be remotely controlled.
/mob/living/silicon/robot/proc/get_shell_examine_text()
	RETURN_TYPE(/list)

	. = list()
	if(is_shell && stat != DEAD)
		. += SPAN_INFO("It appears to be an [is_empty_shell() ? "empty" : "active"] shell.")

/mob/living/silicon/robot/get_examine_text()
	. = ..()
	if(getBruteLoss())
		if(getBruteLoss() < 75)
			. += SPAN_WARNING("It looks slightly dented.")
		else
			. += SPAN_DANGER("It looks severely dented!")

	if(getFireLoss())
		if(getFireLoss() < 75)
			. += SPAN_WARNING("It looks slightly charred.")
		else
			. += SPAN_DANGER("It looks severely burnt and heat-warped!")

	if(health < get_critical_health()) // If it's in the "critically damaged" state.
		. += SPAN_WARNING("It looks barely operational.")

	if(opened)
		. += SPAN_WARNING("Its cover is open and the power cell is [cell ? "installed" : "missing"].")
	else
		. += SPAN_INFO("Its cover is closed.")

	if(!has_power)
		. += SPAN_WARNING("It appears to be running on backup power.")

	. += get_shell_examine_text()

	switch(stat)
		if(CONSCIOUS)
			if(isnull(client) && !is_shell)
				. += "It appears to be in stand-by mode." // AFK
		if(UNCONSCIOUS)
			. += SPAN_WARNING("It doesn't seem to be responding.")
		if(DEAD)
			. += SPAN_DEADSAY("It looks completely unsalvageable.")

	. += SPAN_INFO_B("*---------*")

	var/flavour_text = print_flavor_text()
	if(flavour_text)
		. += SPAN_INFO(flavour_text)

	if(isnotnull(pose))
		if(findtext(pose, ".", length(pose)) == 0 && findtext(pose, "!", length(pose)) == 0 && findtext(pose, "?", length(pose)) == 0)
			pose = addtext(pose, ".") // Makes sure all emotes end with a period.
		. += SPAN_INFO("It is [pose]")