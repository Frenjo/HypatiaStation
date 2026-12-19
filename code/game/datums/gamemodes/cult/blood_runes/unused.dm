// These can't be drawn because they don't have any words.
/decl/blood_rune/mend
	name = "mend"
	incantation = "Uhrast ka'hfa heldsagen ver%lot!"

/decl/blood_rune/mend/invoke(mob/living/user, obj/effect/rune/blood/source)
	chant(user, source)
	qdel(source)
	user.take_overall_damage(200, 0)
	runedec += 10
	user.visible_message(
		SPAN_WARNING("[user] keels over dead, his blood glowing blue as it escapes his body and dissipates into thin air."),
		SPAN_WARNING("In the last moment of your humble life, you feel an immense pain as fabric of reality mends... with your blood."),
		SPAN_WARNING("You hear faint rustle.")
	)
	while(!GC_DESTROYED(user) && user.stat == DEAD)
		sleep(600)
	runedec -= 10

// WIP rune, I'll wait for Rastaf0 to add limited blood.
/decl/blood_rune/burning_blood
	name = "burning blood"
	required_chanters = 5

/decl/blood_rune/burning_blood/invoke(mob/living/user, obj/effect/rune/blood/source)
	if(!has_enough_chanters(source))
		return

	for(var/obj/effect/rune/R in GLOBL.rune_list)
		if(R.blood_DNA == source.blood_DNA)
			for(var/mob/living/M in orange(2, R))
				M.take_overall_damage(0, 15)
				if(R.invisibility > M.see_invisible)
					to_chat(M, SPAN_WARNING("Aargh it burns!"))
				else
					to_chat(M, SPAN_WARNING("Rune suddenly ignites, burning you!"))
				var/turf/T = GET_TURF(R)
				T?.hotspot_expose(700, 125)
	for(var/obj/effect/decal/cleanable/blood/B in GLOBL.movable_atom_list)
		if(B.blood_DNA == source.blood_DNA)
			for(var/mob/living/M in orange(1, B))
				M.take_overall_damage(0, 5)
				to_chat(M, SPAN_WARNING("Blood suddenly ignites, burning you!"))
				var/turf/T = GET_TURF(B)
				T?.hotspot_expose(700, 125)
				qdel(B)
	qdel(source)