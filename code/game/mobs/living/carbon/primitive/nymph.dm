/*
  Tiny babby plant critter plus procs.
*/

//Mob defines.
/mob/living/carbon/primitive/nymph
	name = "diona nymph"
	voice_name = "diona nymph"
	speak_emote = list("chirrups")
	icon = 'icons/mob/nymph.dmi'
	icon_state = "nymph"

	death_message = "lets out a faint chimper as it collapses and stops moving..."

	greaterform = /decl/species/diona
	alien = IS_DIONA

	var/list/donors = list()
	var/ready_evolve = 0
	var/glow_strength = 0	// How strongly it's glowing from radiation, or zero if it isn't.
	var/flower_chance = 15	// The percentage chance of a flower growing between its antennae.
	var/flower_colour		// The colour of the flower, or null if it doesn't have one.

/mob/living/carbon/primitive/nymph/attack_hand(mob/living/carbon/human/M)
	if(M.a_intent == INTENT_HELP && istype(M.species, /decl/species/diona))
		to_chat(M, SPAN_INFO("You feel your being twine with that of [src] as it merges with your biomass."))
		to_chat(src, SPAN_INFO("You feel your being twine with that of [M] as you merge with its biomass."))
		join_gestalt(M)
		return

	..()

/mob/living/carbon/primitive/nymph/UnarmedAttack(atom/A, proximity_flag)
	if(a_intent == INTENT_HELP && istype(A, /obj/machinery/hydroponics) && tend_tray(A))
		return
	if(a_intent != INTENT_HARM && gestalt_with(A))
		return
	return ..()

/mob/living/carbon/primitive/nymph/New()
	..()
	gender = NEUTER
	add_language(/decl/language/diona)
	add_component(/datum/component/scoopable, /obj/item/holder/diona)
	src.verbs += /mob/living/carbon/primitive/nymph/proc/merge
	if(prob(flower_chance))
		flower_colour = pick("#FF0000", "#FF7F00", "#FFFF00", "#00FF00", "#0000FF", "#4B0082", "#8F00FF")
		update_icons()

/mob/living/carbon/primitive/nymph/get_emote_paths()
	return ..() + list(/decl/emote/monkey/chirp)

/mob/living/carbon/primitive/nymph/death(gibbed)
	if(stat != DEAD)
		control_nymph(get_next_nymph())
	forget_split_nymphs()
	. = ..()
	update_icons() // They might've already been lying down.
	var/obj/structure/diona_gestalt/gestalt = loc
	if(istype(gestalt))
		gestalt.shed(src)

/mob/living/carbon/primitive/nymph/Destroy()
	forget_split_nymphs()
	return ..()

/mob/living/carbon/primitive/nymph/finish_life()
	. = ..()
	update_glow()

// Nymphs glow green when they've absorbed a lot of radiation.
// This is too dim for them to feed on their own light.
/mob/living/carbon/primitive/nymph/proc/update_glow()
	if(on_fire) // Fire gives off its own light.
		if(glow_strength)
			glow_strength = 0
			set_light(3, initial(light_power), COLOR_WHITE)
		return

	var/new_strength = 0
	if(stat != DEAD && radiation > 20)
		new_strength = clamp(round(radiation / 200, 0.1), 0.5, 1)
	if(new_strength == glow_strength)
		return

	glow_strength = new_strength
	if(glow_strength)
		set_light(5 * glow_strength, glow_strength, "#55FF55")
	else
		set_light(0, initial(light_power), COLOR_WHITE)

// Nymphs gain nutrition and heal from radiation instead of being hurt by it.
/mob/living/carbon/primitive/nymph/handle_radiation()
	var/rads = radiation / 25
	radiation -= rads
	nutrition += rads
	heal_overall_damage(rads, rads)
	adjustOxyLoss(-rads)
	adjustToxLoss(-rads)

// Nymphs feed on light, which also heals them if there's enough of it.
/mob/living/carbon/primitive/nymph/handle_chemicals_in_body()
	var/light_amount = 0 //how much light there is in the place, affects receiving nutrition and healing
	if(isturf(loc)) //else, there's considered to be no light
		var/turf/T = loc
		light_amount = T.get_lumcount() * 10 - 5 //hardcapped so it's not abused by having a ton of flashlights

	nutrition += light_amount
	traumatic_shock -= light_amount

	if(nutrition > 500)
		nutrition = 500
	if(light_amount > 2) //if there's enough light, heal
		adjustBruteLoss(-1)
		adjustFireLoss(-1)
		adjustToxLoss(-1)
		adjustOxyLoss(-1)

	return ..()

//Verbs after this point.
/mob/living/carbon/primitive/nymph/proc/merge()
	set category = "Diona"
	set name = "Merge with gestalt"
	set desc = "Merge with another diona."

	if(iscarbon(src.loc))
		src.verbs -= /mob/living/carbon/primitive/nymph/proc/merge
		return

	var/list/choices = list()
	for(var/mob/living/carbon/C in view(1, src))

		if(!src.Adjacent(C) || !C.client)
			continue

		if(ishuman(C))
			var/mob/living/carbon/human/D = C
			if(istype(D.species, /decl/species/diona))
				choices += C

	var/mob/living/M = input(src, "Who do you wish to merge with?") in null|choices

	if(!M || !src || !(src.Adjacent(M)))
		return

	if(ishuman(M))
		to_chat(M, SPAN_INFO("You feel your being twine with that of [src] as it merges with your biomass."))
		to_chat(src, SPAN_INFO("You feel your being twine with that of [M] as you merge with its biomass."))
		join_gestalt(M)
	else
		return

/mob/living/carbon/primitive/nymph/proc/split()
	set category = "Diona"
	set name = "Split from gestalt"
	set desc = "Split away from your gestalt as a lone nymph."

	var/obj/structure/diona_gestalt/gestalt = loc
	if(istype(gestalt))
		to_chat(src, SPAN_INFO("You wriggle out of \the [gestalt]."))
		gestalt.shed(src)
		return

	if(!iscarbon(src.loc))
		src.verbs -= /mob/living/carbon/primitive/nymph/proc/split
		return

	to_chat(loc, SPAN_INFO("You feel a pang of loss as \the [src] splits away from your biomass."))
	to_chat(src, SPAN_INFO("You wiggle out of the depths of [loc]'s biomass and plop to the ground."))
	leave_gestalt()

/mob/living/carbon/primitive/nymph/verb/evolve()
	set category = "Diona"
	set name = "Evolve"
	set desc = "Grow to a more complex form."

	if(!is_alien_whitelisted(src, /decl/species/diona::name) && CONFIG_GET(/decl/configuration_entry/usealienwhitelist))
		alert(src, "You are currently not whitelisted to play as a full diona.")
		return FALSE

	if(length(donors) < 5)
		to_chat(src, SPAN_WARNING("You are not yet ready for your growth..."))
		return

	if(nutrition < 400)
		to_chat(src, SPAN_WARNING("You have not yet consumed enough to grow..."))
		return

	src.split()
	src.visible_message("\red [src] begins to shift and quiver, and erupts in a shower of shed bark and twigs!","\red You begin to shift and quiver, then erupt in a shower of shed bark and twigs, attaining your adult form!")

	var/mob/living/carbon/human/adult = new /mob/living/carbon/human(GET_TURF(src), /decl/species/diona)

	if(istype(loc, /obj/item/holder))
		var/obj/item/holder/holder = loc
		holder.release()

	adult.learn_languages(src, TRUE)
	adult.regenerate_icons()

	adult.name = "diona ([rand(100,999)])"
	adult.real_name = adult.name
	adult.ckey = src.ckey

	for(var/obj/item/W in src.contents)
		src.drop_from_inventory(W)
	qdel(src)

/mob/living/carbon/primitive/nymph/verb/steal_blood()
	set category = "Diona"
	set name = "Steal Blood"
	set desc = "Take a blood sample from a suitable donor."

	var/list/choices = list()
	for(var/mob/living/carbon/human/H in oview(1,src))
		if(H.is_lesser_form())
			continue
		choices += H

	var/mob/living/carbon/human/M = input(src, "Who do you wish to take a sample from?") in null|choices

	if(!M || !src)
		return

	if(HAS_SPECIES_FLAGS(M.species, SPECIES_FLAG_NO_BLOOD))
		to_chat(src, SPAN_WARNING("That donor has no blood to take."))
		return

	if(donors.Find(M.real_name))
		to_chat(src, SPAN_WARNING("That donor offers you nothing new."))
		return

	src.visible_message("\red [src] flicks out a feeler and neatly steals a sample of [M]'s blood.","\red You flick out a feeler and neatly steal a sample of [M]'s blood.")
	donors += M.real_name
	for_no_type_check(var/decl/language/L, M.languages)
		languages += L

	spawn(25)
		update_progression()

/mob/living/carbon/primitive/nymph/proc/update_progression()
	if(!length(donors))
		return

	if(length(donors) == 5)
		ready_evolve = 1
		to_chat(src, SPAN_ALIUM("You feel ready to move on to your next stage of growth."))
	else if(length(donors) == 3)
		universal_understand = 1
		to_chat(src, SPAN_ALIUM("You feel your awareness expand, and realize you know how to understand the creatures around you."))
	else
		to_chat(src, SPAN_ALIUM("The blood seeps into your small form, and you draw out the echoes of memories and personality from it, working them into your budding mind."))

/mob/living/carbon/primitive/nymph/say_understands(mob/other, decl/language/speaking = null)
	if(ishuman(other) && !speaking)
		if(length(languages) >= 2) // They have sucked down some blood.
			return TRUE
	return ..()

/mob/living/carbon/primitive/nymph/say(message)
	var/verbage = "says"
	var/message_range = world.view

	if(client)
		if(client.prefs.muted & MUTE_IC)
			FEEDBACK_IC_MUTED(src)
			return

	message =  trim(copytext(sanitize(message), 1, MAX_MESSAGE_LEN))

	if(stat == DEAD)
		return say_dead(message)

	var/decl/language/speaking = null

	if(length(message) >= 2)
		var/channel_prefix = copytext(message, 1, 3)
		if(length(languages))
			for_no_type_check(var/decl/language/L, languages)
				if(lowertext(channel_prefix) == "[LANGUAGE_PREFIX_KEY][L.key]")
					verbage = L.speech_verb
					speaking = L
					break

	if(speaking)
		message = trim(copytext(message,3))

	message = capitalize(trim_left(message))

	if(!message || stat)
		return

	..(message, speaking, verbage, null, null, message_range, null)