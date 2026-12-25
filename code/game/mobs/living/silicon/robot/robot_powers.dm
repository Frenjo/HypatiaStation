/mob/living/silicon/robot/restore_light()
	update_lamp()

/mob/living/silicon/robot/proc/toggle_lights()
	luminosity = !luminosity
	update_lamp()
	hud_used?.update_elements()

// Turns our light on or off to match whether our lamp's on, for when something else has changed it.
/mob/living/silicon/robot/proc/update_lamp()
	light_color = model.integrated_light_colour // This can be null, which set_light() would ignore.
	if(luminosity)
		set_light(model.integrated_light_range, initial(light_power))
	else
		set_light(0)