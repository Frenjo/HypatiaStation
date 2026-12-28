/mob/living/carbon/human/gib()
	for(var/obj/item/organ/external/E in src.organs)
		if(istype(E, /obj/item/organ/external/chest))
			continue
		// Only make the limb drop if it's not too damaged
		if(prob(100 - E.get_damage()))
			// Override the current limb status and don't cause an explosion
			E.droplimb(1, 1, FALSE)
	if(key) // Nobody's going to see our body again, but our ghost will look like it.
		update_body(0)

	..(species ? species.gibbed_anim : "gibbed-h")

	if(species)
		hgibs(loc, viruses, dna, species.flesh_color, species.blood_color)
	else
		hgibs(loc, viruses, dna)

/mob/living/carbon/human/dust()
	if(species)
		..(species.dusted_anim, species.remains_type)
	else
		..()

/mob/living/carbon/human/get_death_message()
	return species.death_message

/mob/living/carbon/human/death(gibbed)
	if(stat == DEAD)
		return

	BITSET(hud_updateflag, HEALTH_HUD)
	BITSET(hud_updateflag, STATUS_HUD)

	handle_hud_list()

	//Handle species-specific deaths.
	if(species)
		species.handle_death(src)

	// Ninjas don't leave anything behind.
	var/obj/item/clothing/suit/space/ninja/ninja_suit = wear_suit
	if(istype(ninja_suit))
		ninja_suit.self_destruct(gibbed)

	//Handle brain slugs.
	var/obj/item/organ/external/head = get_organ("head")
	var/mob/living/simple/borer/B

	for(var/I in head.implants)
		if(istype(I, /mob/living/simple/borer))
			B = I
	if(B)
		if(!B.ckey && ckey && B.controlling)
			B.ckey = ckey
			B.controlling = 0
		if(B.host_brain.ckey)
			ckey = B.host_brain.ckey
			B.host_brain.ckey = null
			B.host_brain.name = "host brain"
			B.host_brain.real_name = "host brain"

		verbs -= /mob/living/carbon/proc/release_control

	if(!gibbed && species.death_sound)
		playsound(loc, species.death_sound, 80, 1, 1)

	if(isnotnull(global.PCticker?.mode))
		sql_report_death(src)
		global.PCticker.mode.check_win()
		if(is_person() && length(get_antagonists(/decl/special_role/raider)))
			GLOBL.vox_kills++ //Bad vox. Shouldn't be killing humans.

	return ..(gibbed)

// Gets rid of our body straight after we've died, and leaves everything that we were carrying behind.
/mob/living/carbon/human/proc/vanish_after_death(remains_type = null)
	set waitfor = FALSE

	sleep(1) // We have to finish dying first.
	if(GC_DESTROYED(src) || monkeyizing) // Being gibbed or dusted gets rid of our body by itself.
		return
	drop_outside_items()
	if(isnotnull(remains_type))
		new remains_type(GET_TURF(src))
	qdel(src)

/mob/living/carbon/human/proc/makeSkeleton()
	if(MUTATION_SKELETON in src.mutations)	return

	if(f_style)
		f_style = "Shaved"
	if(h_style)
		h_style = "Bald"
	update_hair(0)

	mutations.Add(MUTATION_SKELETON)
	update_body()
	return

/mob/living/carbon/human/proc/ChangeToHusk()
	if(MUTATION_HUSK in mutations)	return

	if(f_style)
		f_style = "Shaved"		//we only change the icon_state of the hair datum, so it doesn't mess up their UI/UE
	if(h_style)
		h_style = "Bald"
	update_hair(0)

	mutations.Add(MUTATION_HUSK)
	update_body()
	return

/mob/living/carbon/human/proc/Drain()
	ChangeToHusk()
	//mutations |= MUTATION_NO_CLONE
	return

/mob/living/silicon/robot/binarycheck()
	return get_binary_link()?.language_type == /decl/language/binary