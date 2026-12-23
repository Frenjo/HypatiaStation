/*
 * Monkey Behaviour
 *
 * What monkeys do when nobody's controlling them, on top of wandering around.
 */
/decl/species/monkey
	// The things that it likes to press.
	var/list/pressable_types = list(
		/obj/machinery/light_switch,
		/obj/machinery/door_control
	)

/decl/species/monkey/handle_idle(mob/living/carbon/human/H)
	..()
	show_pain(H)
	if(isturf(H.loc) && !H.incapacitated())
		play(H)

// Gets louder the longer that it's been in a lot of pain.
/decl/species/monkey/proc/show_pain(mob/living/carbon/human/H)
	if(!H.traumatic_shock || HAS_SPECIES_FLAGS(src, SPECIES_FLAG_NO_PAIN))
		return

	if(H.shock_stage < 40 && prob(3))
		H.emote("me", EMOTE_AUDIBLE, "[pick(speak_emote)] pitifully.")
	if(H.shock_stage > 10 && prob(3))
		H.emote(pick("cry", "whimper"))
	if(H.shock_stage >= 40 && prob(3))
		H.emote("scream")
	if(H.shock_stage >= 60 && H.lying && !H.restrained() && prob(3))
		H.emote("me", EMOTE_VISIBLE, "thrashes in agony!")

/decl/species/monkey/proc/play(mob/living/carbon/human/H)
	var/obj/item/held = H.get_active_hand()
	if(isnull(held))
		if(prob(5))
			pick_something_up(H)
		else if(prob(2))
			press_something(H)
		return

	if(istype(held, /obj/item/bikehorn) && prob(5))
		held.attack_self(H)
	else if(prob(2))
		get_rid_of(H, held)

// Picks up something small that's lying around, but never anything that somebody's carrying.
/decl/species/monkey/proc/pick_something_up(mob/living/carbon/human/H)
	var/list/obj/item/options = list()
	for(var/obj/item/I in range(1, H))
		if(!isturf(I.loc) || I.anchored || I.invisibility || I.w_class > WEIGHT_CLASS_SMALL)
			continue
		if(istype(I, /obj/item/disk/nuclear) || istype(I, /obj/item/holder) || !I.Adjacent(H))
			continue
		options.Add(I)
	if(!length(options))
		return

	var/obj/item/chosen = pick(options)
	chosen.attack_paw(H)
	if(H.get_active_hand() == chosen)
		H.visible_message(SPAN_INFO("\The [H] picks up \the [chosen]."))

/decl/species/monkey/proc/press_something(mob/living/carbon/human/H)
	var/list/obj/machinery/options = list()
	for(var/obj/machinery/machine in range(1, H))
		if(is_type_in_list(machine, pressable_types) && machine.Adjacent(H))
			options.Add(machine)
	if(!length(options))
		return

	var/obj/machinery/chosen = pick(options)
	H.visible_message(SPAN_INFO("\The [H] presses \the [chosen]."))
	chosen.attack_paw(H)

// Hands an item to somebody friendly, throws it somewhere random or just drops it.
/decl/species/monkey/proc/get_rid_of(mob/living/carbon/human/H, obj/item/I)
	if(prob(50))
		var/mob/living/carbon/human/friend = find_friend(H)
		if(isnotnull(friend))
			friend.take_from(H, I)
			return

	if(prob(50))
		var/turf/target = locate(H.x + rand(-7, 7), H.y + rand(-7, 7), H.z)
		if(isnotnull(target) && target != H.loc)
			spawn(0) // This waits for it to land.
				H.throw_item(target)
			return

	H.drop_from_inventory(I)

// Finds somebody next to it who's on help intent and has a hand free.
/decl/species/monkey/proc/find_friend(mob/living/carbon/human/H)
	for(var/mob/living/carbon/human/person in range(1, H))
		if(!person.is_person() || person.a_intent != INTENT_HELP || person.incapacitated())
			continue
		if((isnull(person.l_hand) || isnull(person.r_hand)) && person.Adjacent(H))
			return person
	return null