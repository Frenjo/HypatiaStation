// These should all be procs, you can add them to humans/subspecies by
// species.dm's inherent_verbs ~ Z

/mob/living/carbon/human/proc/tackle()
	set category = "Abilities"
	set name = "Tackle"
	set desc = "Tackle someone down."

	if(last_special > world.time)
		return

	if(stat || is_paralysed() || is_stunned() || is_weakened() || lying || restrained() || buckled)
		to_chat(src, SPAN_WARNING("You cannot tackle someone in your current state."))
		return

	var/list/choices = list()
	for(var/mob/living/M in view(6,src))
		if(!issilicon(M))
			choices += M
	choices -= src

	var/mob/living/T = input(src,"Who do you wish to tackle?") as null|anything in choices

	if(!T || !src || src.stat) return

	if(get_dist(GET_TURF(T), GET_TURF(src)) > 6)
		return

	if(last_special > world.time)
		return

	if(stat || is_paralysed() || is_stunned() || is_weakened() || lying || restrained() || buckled)
		to_chat(src, SPAN_WARNING("You cannot leap in your current state."))
		return

	last_special = world.time + 50

	var/failed
	if(prob(75))
		T.Weaken(rand(0.5,3))
	else
		src.Weaken(rand(2,4))
		failed = 1

	playsound(loc, 'sound/weapons/melee/pierce.ogg', 25, 1, -1)
	if(failed)
		src.Weaken(rand(2,4))

	visible_message(SPAN_DANGER("[src] [failed ? "tried to tackle" : "has tackled"] down [T]!"))

/mob/living/carbon/human/proc/leap()
	set category = "Abilities"
	set name = "Leap"
	set desc = "Leap at a target and grab them aggressively."

	if(last_special > world.time)
		return

	if(stat || is_paralysed() || is_stunned() || is_weakened() || lying)
		to_chat(src, SPAN_WARNING("You cannot leap in your current state."))
		return

	var/list/choices = list()
	for(var/mob/living/M in view(6, src))
		if(!issilicon(M))
			choices += M
	choices -= src

	var/mob/living/T = input(src,"Who do you wish to leap at?") in null|choices

	if(!T || !src || src.stat)
		return

	if(get_dist(GET_TURF(T), GET_TURF(src)) > 6)
		return

	last_special = world.time + 100
	status_flags |= LEAPING

	visible_message(SPAN_WARNING("<b>\The [src]</b> leaps at [T]!"))
	src.throw_at(get_step(GET_TURF(T), GET_TURF(src)), 5, 1)
	playsound(src.loc, 'sound/voice/shriek1.ogg', 50, 1)

	sleep(5)

	if(status_flags & LEAPING)
		status_flags &= ~LEAPING

	if(!src.Adjacent(T))
		to_chat(src, SPAN_WARNING("You miss!"))
		return

	T.Weaken(5)

	var/use_hand = "left"
	if(l_hand)
		if(r_hand)
			to_chat(src, SPAN_WARNING("You need to have one hand free to grab someone."))
			return
		else
			use_hand = "right"

	visible_message(SPAN_WARNING("<b>\The [src]</b> seizes [T] aggressively!"))

	var/obj/item/grab/G = new(src, T)
	if(use_hand == "left")
		l_hand = G
	else
		r_hand = G

	G.state = GRAB_AGGRESSIVE
	G.icon_state = "grabbed1"
	G.synch()

/mob/living/carbon/human/proc/gut()
	set category = "Abilities"
	set name = "Gut"
	set desc = "While grabbing someone aggressively, rip their guts out or tear them apart."

	if(last_special > world.time)
		return

	if(stat || is_paralysed() || is_stunned() || is_weakened() || lying)
		to_chat(src, SPAN_WARNING("You cannot do that in your current state."))
		return

	var/obj/item/grab/G = locate() in src
	if(!G || !istype(G))
		to_chat(src, SPAN_WARNING("You are not grabbing anyone."))
		return

	if(G.state < GRAB_AGGRESSIVE)
		to_chat(src, SPAN_WARNING("You must have an aggressive grab to gut your prey!"))
		return

	last_special = world.time + 50

	visible_message(SPAN_WARNING("<b>\The [src]</b> rips viciously at \the [G.affecting]'s body with its claws!"))

	if(ishuman(G.affecting))
		var/mob/living/carbon/human/H = G.affecting
		H.apply_damage(50, BRUTE)
		if(H.stat == DEAD)
			H.gib()
	else
		var/mob/living/M = G.affecting
		if(!istype(M))
			return //wut
		M.apply_damage(50, BRUTE)
		if(M.stat == DEAD)
			M.gib()

/mob/living/carbon/human/proc/commune()
	set category = "Abilities"
	set name = "Commune with creature"
	set desc = "Send a telepathic message to an unlucky recipient."

	var/list/targets = list()
	var/target = null
	var/text = null

	targets += getmobs() //Fill list, prompt user with list
	target = input(src, "Select a creature!", "Speak to creature", null) as null|anything in targets

	if(!target) return

	text = input(src, "What would you like to say?", "Speak to creature", null, null)

	text = trim(copytext(sanitize(text), 1, MAX_MESSAGE_LEN))

	if(!text) return

	var/mob/M = targets[target]

	if(isghost(M) || M.stat == DEAD)
		to_chat(src, SPAN_WARNING("Not even a [species.name] can speak to the dead."))
		return

	log_say("[key_name(src)] communed to [key_name(M)]: [text]")

	to_chat(M, SPAN_INFO("Like lead slabs crashing into the ocean, alien thoughts drop into your mind: [text]"))
	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		if(H.species == species)
			return
		to_chat(H, SPAN_WARNING("Your nose begins to bleed..."))
		H.drip(1)

/mob/living/carbon/human/proc/regurgitate()
	set name = "Regurgitate"
	set desc = "Empties the contents of your stomach"
	set category = "Abilities"

	if(length(stomach_contents))
		for(var/mob/M in src)
			if(M in stomach_contents)
				stomach_contents.Remove(M)
				M.forceMove(loc)
		src.visible_message(SPAN_DANGER("[src] hurls out the contents of their stomach!"))
	return

/mob/living/carbon/human/proc/psychic_whisper(mob/M as mob in oview())
	set name = "Psychic Whisper"
	set desc = "Whisper silently to someone over a distance."
	set category = "Abilities"

	var/msg = sanitize(input(src, "Message:", "Psychic Whisper") as text | null)
	if(msg)
		log_say("PsychicWhisper: [key_name(src)]->[M.key] : [msg]")
		to_chat(M, SPAN_ALIUM("You hear a strange, alien voice in your head... \italic [msg]"))
		to_chat(src, SPAN_ALIUM("You said: \"[msg]\" to [M]."))
	return

/mob/living/carbon/human/proc/toggle_regeneration()
	set name = "Toggle Heal"
	set desc = "Turn your innate healing on or off."
	set category = "Abilities"

	var/datum/component/regeneration/regeneration = get_component(/datum/component/regeneration)
	if(isnull(regeneration))
		to_chat(src, SPAN_WARNING("You don't possess an innate healing ability."))
		return
	if(regeneration.toggle())
		to_chat(src, SPAN_ALIUM("You are now using nutrients to regenerate."))
	else
		to_chat(src, SPAN_ALIUM("You are no longer using nutrients to regenerate."))

/mob/living/carbon/human/proc/play_xylophone()
	if(!COOLDOWN_FINISHED(src, xylophone_cooldown))
		return

	visible_message(
		SPAN_WARNING("[src] begins playing his ribcage like a xylophone. It's quite spooky."),
		SPAN_INFO("You begin to play a spooky refrain on your ribcage."),
		SPAN_WARNING("You hear a spooky xylophone melody.")
	)
	var/song = pick('sound/effects/xylophone/xylophone1.ogg', 'sound/effects/xylophone/xylophone2.ogg', 'sound/effects/xylophone/xylophone3.ogg')
	playsound(loc, song, 50, 1, -1)
	COOLDOWN_START(src, xylophone_cooldown, 2 MINUTES)

/mob/living/carbon/human/proc/morph()
	set name = "Morph"
	set category = "Superpower"

	if(stat != CONSCIOUS)
		reset_view(0)
		remoteview_target = null
		return

	if(!(MUTATION_MORPH in mutations))
		src.verbs -= /mob/living/carbon/human/proc/morph
		return

	var/new_facial = input(src, "Please select facial hair color.", "Character Generation", rgb(r_facial, g_facial, b_facial)) as color
	if(new_facial)
		r_facial = hex2num(copytext(new_facial, 2, 4))
		g_facial = hex2num(copytext(new_facial, 4, 6))
		b_facial = hex2num(copytext(new_facial, 6, 8))

	var/new_hair = input(src, "Please select hair color.", "Character Generation", rgb(r_hair, g_hair, b_hair)) as color
	if(new_facial)
		r_hair = hex2num(copytext(new_hair, 2, 4))
		g_hair = hex2num(copytext(new_hair, 4, 6))
		b_hair = hex2num(copytext(new_hair, 6, 8))

	var/new_eyes = input(src, "Please select eye color.", "Character Generation", rgb(r_eyes, g_eyes, b_eyes)) as color
	if(new_eyes)
		r_eyes = hex2num(copytext(new_eyes, 2, 4))
		g_eyes = hex2num(copytext(new_eyes, 4, 6))
		b_eyes = hex2num(copytext(new_eyes, 6, 8))

	var/new_tone = input(src, "Please select skin tone level: 1-220 (1=albino, 35=caucasian, 150=black, 220='very' black)", "Character Generation", "[35-s_tone]") as text

	if(!new_tone)
		new_tone = 35
	s_tone = max(min(round(text2num(new_tone)), 220), 1)
	s_tone = -s_tone + 35

	// Hair.
	var/new_style = input(src, "Please select hair style", "Character Generation", h_style) as null | anything in GLOBL.hair_styles_list
	// If new style selected (not cancel.)
	if(new_style)
		h_style = new_style

	// Facial hair.
	new_style = input(src, "Please select facial style", "Character Generation", f_style) as null | anything in GLOBL.facial_hair_styles_list
	if(new_style)
		f_style = new_style

	var/new_gender = alert(usr, "Please select gender.", "Character Generation", "Male", "Female")
	if(new_gender)
		if(new_gender == "Male")
			gender = MALE
		else
			gender = FEMALE
	regenerate_icons()
	check_dna()

	visible_message(
		SPAN_INFO("\The [src] morphs and changes [get_visible_gender() == MALE ? "his" : get_visible_gender() == FEMALE ? "her" : "their"] appearance!"),
		SPAN_INFO("You change your appearance!"),
		SPAN_WARNING("Oh, god!  What the hell was that?  It sounded like flesh getting squished and bone ground into a different shape!")
	)

/mob/living/carbon/human/proc/remotesay()
	set name = "Project mind"
	set category = "Superpower"

	if(stat != CONSCIOUS)
		reset_view(0)
		remoteview_target = null
		return

	if(!(MUTATION_REMOTE_TALK in src.mutations))
		src.verbs -= /mob/living/carbon/human/proc/remotesay
		return
	var/list/creatures = list()
	for(var/mob/living/carbon/h in GLOBL.mob_list)
		creatures += h
	var/mob/living/carbon/target = input ("Who do you want to project your mind to?") as null | anything in creatures
	if(isnull(target))
		return

	var/say = input ("What do you wish to say")
	if(MUTATION_REMOTE_TALK in target.mutations)
		to_chat(target, SPAN_INFO("You hear [src]'s voice: [say]"))
	else
		to_chat(target, SPAN_INFO("You hear a voice that seems to echo around the room: [say]"))
	to_chat(src, SPAN_INFO("You project your mind into [target]: [say]"))
	for(var/mob/dead/ghost/G in GLOBL.mob_list)
		to_chat(G, "<i>Telepathic message from <b>[src]</b> to <b>[target]</b>: [say]</i>")

/mob/living/carbon/human/proc/remoteobserve()
	set name = "Remote View"
	set category = "Superpower"

	if(stat != CONSCIOUS)
		remoteview_target = null
		reset_view(0)
		return

	if(!(MUTATION_REMOTE_VIEW in src.mutations))
		remoteview_target = null
		reset_view(0)
		src.verbs -= /mob/living/carbon/human/proc/remoteobserve
		return

	if(client.eye != client.mob)
		remoteview_target = null
		reset_view(0)
		return

	var/list/mob/creatures = list()

	for(var/mob/living/carbon/h in GLOBL.mob_list)
		var/turf/temp_turf = GET_TURF(h)
		if((isnotstationlevel(temp_turf.z) && isnotmininglevel(temp_turf.z)) || h.stat != CONSCIOUS) //Not on mining or the station. Or dead
			continue
		creatures += h

	var/mob/target = input ("Who do you want to project your mind to ?") as mob in creatures

	if(target)
		remoteview_target = target
		reset_view(target)
	else
		remoteview_target = null
		reset_view(0)