/mob/living/simple/slime/death(gibbed)
	if(stat == DEAD)
		return FALSE

	if(!gibbed && isslimeadult(src))
		set_stat(DEAD) // Stops our AI.
		ghostize()
		split()
		qdel(src)
		return TRUE

	. = ..()
	icon_state = "[colour] baby slime dead"
	cut_overlays()

// We last for longer than other animals do.
/mob/living/simple/slime/get_death_health()
	return CONFIG_GET(/decl/configuration_entry/health_threshold_dead)

// Makes the two babies which an adult leaves behind when it dies.
/mob/living/simple/slime/proc/split()
	for(var/i in 1 to 2)
		var/mob/living/simple/slime/baby = new primarytype(loc)
		baby.rabid = 1