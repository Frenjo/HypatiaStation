/mob/living/simple/slime/death(gibbed)
	if(stat == DEAD)
		return FALSE

	if(!gibbed && isslimeadult(src))
		stat = DEAD // Stops our AI.
		ghostize()
		split()
		qdel(src)
		return TRUE

	. = ..()
	icon_state = "[colour] baby slime dead"
	cut_overlays()

// The generic animal code calls this once our health runs out, but we last until the config's death threshold.
/mob/living/simple/slime/Die()
	if(health < CONFIG_GET(/decl/configuration_entry/health_threshold_dead))
		death()

// Makes the two babies which an adult leaves behind when it dies.
/mob/living/simple/slime/proc/split()
	for(var/i in 1 to 2)
		var/mob/living/simple/slime/baby = new primarytype(loc)
		baby.rabid = 1