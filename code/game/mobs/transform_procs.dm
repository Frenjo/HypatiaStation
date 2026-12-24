/*
 * Lesser and Greater Forms
 *
 * Everything that turns somebody into their species' lesser form, or back again, should go through monkeyise() and humanise().
 * People change species and keep the same body, but anything which turns into or from a primitive gets a new one.
 * Use the body that they return instead of the old one, as it could be either.
 */
// Turns us into our species' lesser form and returns our body. Anybody without one gets gibbed instead, which returns null.
// This waits for the animation unless it's instant.
/mob/living/carbon/human/proc/monkeyise(lesser_form = species.lesser_form, instant = FALSE)
	RETURN_TYPE(/mob/living/carbon)

	if(is_lesser_form()) // We can't get any lesser than this.
		return null
	if(!prepare_transformation(instant ? null : "h2monkey"))
		return null
	if(isnull(lesser_form))
		if(isnotnull(species.primitive))
			return become_primitive(species.primitive)
		gib() // Trying to change something without one is going to be messy.
		return null

	var/person_name = real_name
	add_monkey_gene()
	a_intent = INTENT_HARM
	pose = null
	change_species(lesser_form)
	real_name = get_lesser_name(lowertext(species.name), person_name)
	name = real_name
	to_chat(src, "You are now [src].")
	return src

// Turns us into a primitive, for species whose lesser forms aren't a species themselves, and returns our new body.
/mob/living/carbon/human/proc/become_primitive(primitive_type)
	RETURN_TYPE(/mob/living/carbon/primitive)

	add_monkey_gene()
	var/mob/living/carbon/primitive/new_body = new primitive_type(loc)
	new_body.original_name = real_name
	new_body.greaterform = species.type
	new_body.real_name = get_lesser_name(initial(new_body.name), real_name)
	new_body.name = new_body.real_name
	new_body.a_intent = INTENT_HARM
	new_body.dna = dna

	move_to_new_body(new_body)
	return new_body

// Nobody can tell who a lesser form used to be, but it's always called the same thing.
/proc/get_lesser_name(species_name, person_name)
	return "[species_name] ([copytext(md5(person_name), 2, 6)])"

// This changes a copy of our DNA, as changelings share theirs with the sample that they started with.
/mob/living/carbon/human/proc/add_monkey_gene()
	dna = dna.Clone()
	dna.SetSEState(GLOBL.dna_data.monkey_block, 1)
	dna.SetSEValueRange(GLOBL.dna_data.monkey_block, 0xDAC, 0xFFF)
	active_genes |= /decl/gene/monkey

// Turns us into the provided species, or whatever we were before, and returns our body.
// This waits for the animation unless it's instant.
/mob/living/carbon/proc/humanise(new_species, instant = FALSE)
	RETURN_TYPE(/mob/living/carbon/human)

	return null

/mob/living/carbon/human/humanise(new_species = original_species, instant = FALSE)
	if(!is_lesser_form() || !prepare_transformation(instant ? null : "monkey2h"))
		return null

	var/person_name = original_name
	dna = dna.Clone()
	a_intent = INTENT_HELP
	change_species(new_species || species.greater_form)
	become_person(person_name)
	to_chat(src, "You are now [src].")
	return src

/mob/living/carbon/primitive/humanise(new_species = greaterform, instant = FALSE)
	if(!prepare_transformation(instant ? null : "monkey2h"))
		return null

	var/mob/living/carbon/human/new_body = new /mob/living/carbon/human(loc, new_species)
	new_body.dna = dna.Clone()
	new_body.dna.species = new_body.species.type
	new_body.become_person(original_name)

	move_to_new_body(new_body)
	return new_body

// Finishes turning us into a person, with a random name if we've never been one before.
/mob/living/carbon/human/proc/become_person(new_name)
	if(dna.GetSEState(GLOBL.dna_data.monkey_block)) // Otherwise we'd turn straight back.
		dna.SetSEState(GLOBL.dna_data.monkey_block, 0)
	active_genes.Remove(/decl/gene/monkey)
	gender = dna.GetUIState(DNA_UI_GENDER) ? FEMALE : MALE

	while(isnull(new_name)) // This has to be one that nobody else has.
		new_name = random_name(gender)
		if(findname(new_name))
			new_name = null
	real_name = new_name
	name = new_name
	dna.real_name = new_name
	UpdateAppearance()

/mob/living/carbon/primitive/on_dna_copied()
	..()
	greaterform = dna.species // This is what we'll become if we're ever humanised.
	original_name = dna.real_name

// Gets us ready to be replaced by a new body, and hides us while the provided animation plays if there is one.
// Returns FALSE if we're already being transformed, or were deleted before the animation finished.
/mob/living/carbon/proc/prepare_transformation(animation_state)
	if(monkeyizing || GC_DESTROYED(src))
		return FALSE

	drop_outside_items()
	if(isnull(animation_state))
		return TRUE

	monkeyizing = TRUE
	canmove = FALSE
	stunned = 1
	icon = null
	invisibility = INVISIBILITY_MAXIMUM

	var/atom/movable/overlay/animation = new /atom/movable/overlay(loc)
	animation.icon_state = "blank"
	animation.icon = 'icons/mob/mob.dmi'
	animation.master = src
	flick(animation_state, animation)
	sleep(4.8 SECONDS)
	qdel(animation)
	if(GC_DESTROYED(src))
		return FALSE

	monkeyizing = FALSE
	stunned = 0
	icon = initial(icon)
	invisibility = initial(invisibility)
	update_canmove()
	drop_outside_items() // Somebody might have given us something in the meantime.
	return TRUE

// Drops everything that we're wearing or carrying, along with anybody inside of us, but keeps things which are a part of us such as implants.
/mob/living/carbon/proc/drop_outside_items()
	var/mob/living/simple/borer/borer = has_brain_worms()
	if(istype(borer))
		borer.detatch() // This also gives us our body back if it was in control.
	for(var/mob/living/passenger in src)
		stomach_contents.Remove(passenger)
		passenger.forceMove(loc)

	for(var/obj/item/item in src)
		if(istype(item, /obj/item/implant) || istype(item, /obj/item/alien_embryo))
			continue
		if(item.loc == src) // Dropping a uniform drops whatever was attached to it too.
			drop_from_inventory(item)

	// Anything that was stuck in us has just fallen out.
	embedded.Cut()
	verbs.Remove(/mob/proc/yank_out_object)
	if(length(pinned))
		pinned.Cut()
		anchored = FALSE

// Our limbs keep track of what's stuck in them separately.
/mob/living/carbon/human/drop_outside_items()
	..()
	for_no_type_check(var/datum/organ/external/limb, organs)
		for(var/obj/item/item in limb.implants)
			if(item.loc != src)
				limb.implants.Remove(item)
	embedded_flag = FALSE

// Gives us damage from being transformed, or that our old body had.
/mob/living/carbon/proc/take_transformation_damage(brute, burn)
	take_overall_damage(brute, burn)

// This is shared evenly between our limbs, as putting too much on any one of them would break it.
/mob/living/carbon/human/take_transformation_damage(brute, burn)
	var/list/datum/organ/external/limbs = get_damageable_organs()
	for_no_type_check(var/datum/organ/external/limb, limbs)
		limb.take_damage(brute / length(limbs), burn / length(limbs))
	updatehealth()
	BITSET(hud_updateflag, HEALTH_HUD)
	UpdateDamageIcon()

// Moves our mind, damage, diseases and implants to our new body, then deletes us.
/mob/living/carbon/proc/move_to_new_body(mob/living/carbon/new_body)
	new_body.take_transformation_damage(getBruteLoss(), getFireLoss())
	new_body.adjustToxLoss(getToxLoss())
	new_body.adjustOxyLoss(getOxyLoss())
	new_body.stat = stat
	new_body.suiciding = suiciding

	for(var/datum/disease/disease in viruses)
		viruses.Remove(disease) // Anything that we still have gets cured when we're deleted.
		new_body.viruses.Add(disease)
		disease.affected_mob = new_body
		if(disease.holder == src)
			disease.holder = new_body
	new_body.resistances |= resistances
	new_body.virus2 = virus2.Copy()
	new_body.antibodies |= antibodies

	if(isnotnull(mind))
		mind.transfer_to(new_body)
	else if(isnotnull(client))
		new_body.key = key

	for(var/obj/item/implant/implant in src)
		implant.move_to_body(new_body)
	for(var/obj/item/alien_embryo/embryo in src)
		embryo.leave_host()
		embryo.forceMove(new_body)
		embryo.enter_host(new_body)

	to_chat(new_body, "You are now [new_body].")
	monkeyizing = TRUE // Nothing should happen to our old body any more.
	QDEL_IN(src, 0) // Deleting us straight away would stop every proc that we're running, so nobody would get the new body.

/mob/dead/new_player/AIize()
	spawning = TRUE
	return ..()

/mob/living/carbon/human/AIize()
	if(monkeyizing)
		return
	for(var/t in organs)
		qdel(t)

	return ..()

/mob/living/carbon/AIize()
	if(monkeyizing)
		return
	for(var/obj/item/W in src)
		drop_from_inventory(W)
	monkeyizing = 1
	canmove = FALSE
	icon = null
	invisibility = INVISIBILITY_MAXIMUM
	return ..()

/mob/proc/AIize()
	if(client)
		SOUND_TO(src, sound(null, repeat = 0, wait = 0, volume = 85, channel = 1)) // Stop the jams for AIs.
	var/mob/living/silicon/ai/O = new(loc, BASE_LAW_TYPE, , 1)//No MMI but safety is in effect.
	O.invisibility = 0
	O.aiRestorePowerRoutine = AI_POWER_RESTORATION_OFF

	if(mind)
		mind.transfer_to(O)
		O.mind.original = O
	else
		O.key = key

	var/obj/loc_landmark
	for(var/obj/effect/landmark/start/sloc in GLOBL.landmark_list)
		if(sloc.name != "AI")
			continue
		if(locate(/mob/living) in sloc.loc)
			continue
		loc_landmark = sloc
	if(!loc_landmark)
		for_no_type_check(var/obj/effect/landmark/tripai, GLOBL.landmark_list)
			if(tripai.name == "tripai")
				if(locate(/mob/living) in tripai.loc)
					continue
				loc_landmark = tripai
	if(!loc_landmark)
		to_chat(O, "Oh god sorry we can't find an unoccupied AI spawn location, so we're spawning you on top of someone.")
		for(var/obj/effect/landmark/start/sloc in GLOBL.landmark_list)
			if(sloc.name == "AI")
				loc_landmark = sloc

	O.forceMove(loc_landmark.loc)
	for(var/obj/item/radio/intercom/comm in O.loc)
		comm.ai += O

	to_chat(O, "<B>You are playing the station's AI. The AI cannot move, but can interact with many objects while viewing them (through cameras).</B>")
	to_chat(O, "<B>To look at other parts of the station, click on yourself to get a camera menu.</B>")
	to_chat(O, "<B>While observing through a camera, you can use most (networked) devices which you can see, such as computers, APCs, intercoms, doors, etc.</B>")
	to_chat(O, "To use something, simply click on it.")
	to_chat(O, "Use say \"[LANGUAGE_PREFIX_KEY]b message\" to speak to your cyborgs through binary.")
	var/decl/special_role/malf_ai/malf_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	if(!malf_role.is_chosen(O.mind))
		O.show_laws()
		to_chat(O, "<b>These laws may be changed by other players, or by you being the traitor.</b>")

	O.job = "AI"

	O.rename_self("ai", 1)
	. = O
	qdel(src)

//human -> robot
/mob/living/carbon/human/proc/Robotize()
	if(monkeyizing)
		return
	for(var/obj/item/W in src)
		drop_from_inventory(W)
	regenerate_icons()
	monkeyizing = 1
	canmove = FALSE
	icon = null
	invisibility = INVISIBILITY_MAXIMUM
	for(var/t in organs)
		qdel(t)

	var/mob/living/silicon/robot/O = new /mob/living/silicon/robot(loc)
	var/mmi_type = O.mmi_types_by_title[mind?.job_alt_title ? mind.job_alt_title : mind?.assigned_job?.title]
	if(isnull(mmi_type)) // Anybody who didn't start as a cyborg keeps the kind of brain that they already have.
		var/obj/item/organ/internal/brain/brain = internal_organs_by_name["brain"]
		mmi_type = brain?.digital_type || /obj/item/mmi

	O.gender = gender
	O.invisibility = 0

	if(mind)	//TODO
		mind.transfer_to(O)
		if(istype(O.mind.assigned_job, /datum/job/robot))
			O.mind.original = O
		else if(mind?.has_special_role())
			O.mind.store_memory("In case you look at this after being borged, the objectives are only here until I find a way to make them not show up for you, as I can't simply delete them without screwing up round-end reporting. --NeoFite")
	else
		O.key = key

	O.forceMove(loc)
	O.job = "Robot"

	O.mmi = new mmi_type(O)
	O.mmi.transfer_identity(src) // Does not transfer key/client.

	O.notify_ai(1)
	O.namepick()

	QDEL_IN(src, 0) // To prevent the proc from returning null.
	return O

//human -> alien
/mob/living/carbon/human/proc/Alienize()
	if(monkeyizing)
		return
	for(var/obj/item/W in src)
		drop_from_inventory(W)
	regenerate_icons()
	monkeyizing = 1
	canmove = FALSE
	icon = null
	invisibility = INVISIBILITY_MAXIMUM
	for(var/t in organs)
		qdel(t)

	var/caste_type = pick(/decl/species/xenos/hunter, /decl/species/xenos/sentinel, /decl/species/xenos/drone)
	var/mob/living/carbon/human/new_xeno = create_new_xenomorph(caste_type, loc)

	new_xeno.a_intent = INTENT_HARM
	new_xeno.key = key

	to_chat(new_xeno, "<B>You are now an alien.</B>")
	QDEL_IN(src, 0) // To prevent the proc from returning null.
	return

/mob/living/carbon/human/proc/slimeize(adult as num, reproduce as num)
	if(monkeyizing)
		return
	for(var/obj/item/W in src)
		drop_from_inventory(W)
	regenerate_icons()
	monkeyizing = 1
	canmove = FALSE
	icon = null
	invisibility = INVISIBILITY_MAXIMUM
	for(var/t in organs)
		qdel(t)

	var/mob/living/simple/slime/new_slime
	if(reproduce)
		var/number = pick(14;2, 3, 4)	//reproduce (has a small chance of producing 3 or 4 offspring)
		var/list/babies = list()
		for(var/i in 1 to number)
			var/mob/living/simple/slime/M = new/mob/living/simple/slime(loc)
			M.nutrition = round(nutrition/number)
			step_away(M, src)
			babies += M
		new_slime = pick(babies)
	else
		if(adult)
			new_slime = new /mob/living/simple/slime/adult(loc)
		else
			new_slime = new /mob/living/simple/slime(loc)
	new_slime.a_intent = INTENT_HARM
	new_slime.key = key

	to_chat(new_slime, "<B>You are now a slime. Skreee!</B>")
	QDEL_IN(src, 0) // To prevent the proc from returning null.
	return

/mob/living/carbon/human/proc/corgize()
	if(monkeyizing)
		return
	for(var/obj/item/W in src)
		drop_from_inventory(W)
	regenerate_icons()
	monkeyizing = 1
	canmove = FALSE
	icon = null
	invisibility = INVISIBILITY_MAXIMUM
	for(var/t in organs)	//this really should not be necessary
		qdel(t)

	var/mob/living/simple/corgi/new_corgi = new /mob/living/simple/corgi(loc)
	new_corgi.a_intent = INTENT_HARM
	new_corgi.key = key

	to_chat(new_corgi, "<B>You are now a Corgi. Yap Yap!</B>")
	QDEL_IN(src, 0) // To prevent the proc from returning null.
	return

/mob/living/carbon/human/Animalize()
	var/list/mobtypes = typesof(/mob/living/simple)
	var/mobpath = input(usr, "Which type of mob should [src] turn into?", "Choose a type") in mobtypes

	if(!safe_animal(mobpath))
		to_chat(usr, SPAN_WARNING("Sorry but this mob type is currently unavailable."))
		return

	if(monkeyizing)
		return
	for(var/obj/item/W in src)
		drop_from_inventory(W)

	regenerate_icons()
	monkeyizing = 1
	canmove = FALSE
	icon = null
	invisibility = INVISIBILITY_MAXIMUM

	for(var/t in organs)
		qdel(t)

	var/mob/new_mob = new mobpath(src.loc)

	new_mob.key = key
	new_mob.a_intent = INTENT_HARM

	to_chat(new_mob, "You suddenly feel more... animalistic.")
	QDEL_IN(src, 0) // To prevent the proc from returning null.
	return

/mob/proc/Animalize()
	var/list/mobtypes = typesof(/mob/living/simple)
	var/mobpath = input(usr, "Which type of mob should [src] turn into?", "Choose a type") in mobtypes

	if(!safe_animal(mobpath))
		to_chat(usr, SPAN_WARNING("Sorry but this mob type is currently unavailable."))
		return

	var/mob/new_mob = new mobpath(src.loc)

	new_mob.key = key
	new_mob.a_intent = INTENT_HARM
	to_chat(new_mob, "You feel more... animalistic.")

	qdel(src)

/* Certain mob types have problems and should not be allowed to be controlled by players.
 *
 * This proc is here to force coders to manually place their mob in this list, hopefully tested.
 * This also gives a place to explain -why- players shouldnt be turn into certain mobs and hopefully someone can fix them.
 */
/mob/proc/safe_animal(MP)
//Bad mobs! - Remember to add a comment explaining what's wrong with the mob
	if(!MP)
		return FALSE	//Sanity, this should never happen.

	if(ispath(MP, /mob/living/simple/space_worm))
		return FALSE //Unfinished. Very buggy, they seem to just spawn additional space worms everywhere and eating your own tail results in new worms spawning.

	if(ispath(MP, /mob/living/simple/construct/behemoth))
		return FALSE //I think this may have been an unfinished WiP or something. These constructs should really have their own class simple_animal/construct/subtype

	if(ispath(MP, /mob/living/simple/construct/armoured))
		return FALSE //Verbs do not appear for players. These constructs should really have their own class simple_animal/construct/subtype

	if(ispath(MP, /mob/living/simple/construct/wraith))
		return FALSE //Verbs do not appear for players. These constructs should really have their own class simple_animal/construct/subtype

	if(ispath(MP, /mob/living/simple/construct/builder))
		return FALSE //Verbs do not appear for players. These constructs should really have their own class simple_animal/construct/subtype

//Good mobs!
	if(ispath(MP, /mob/living/simple/cat))
		return TRUE
	if(ispath(MP, /mob/living/simple/corgi))
		return TRUE
	if(ispath(MP, /mob/living/simple/crab))
		return TRUE
	if(ispath(MP, /mob/living/simple/hostile/carp))
		return TRUE
	if(ispath(MP, /mob/living/simple/mushroom))
		return TRUE
	if(ispath(MP, /mob/living/simple/shade))
		return TRUE
	if(ispath(MP, /mob/living/simple/tomato))
		return TRUE
	if(ispath(MP, /mob/living/simple/mouse))
		return TRUE //It is impossible to pull up the player panel for mice (Fixed! - Nodrak)
	if(ispath(MP, /mob/living/simple/hostile/bear))
		return TRUE //Bears will auto-attack mobs, even if they're player controlled (Fixed! - Nodrak)
	if(ispath(MP, /mob/living/simple/parrot))
		return TRUE //Parrots are no longer unfinished! -Nodrak

	//Not in here? Must be untested!
	return FALSE