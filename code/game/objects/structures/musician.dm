//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:32

/obj/structure/piano
	name = "space minimoog"
	icon = 'icons/obj/musician.dmi'
	icon_state = "minimoog"
	anchored = TRUE
	density = TRUE

// The holodeck makes these by copying others, which doesn't call initialise() or copy components, so this uses New() as well.
/obj/structure/piano/New()
	. = ..()
	add_component(/datum/component/musical_instrument/piano)

/obj/structure/piano/initialise()
	. = ..()
	if(prob(50))
		name = "space minimoog"
		desc = "This is a minimoog, like a space piano, but more spacey!"
		icon_state = "minimoog"
	else
		name = "space piano"
		desc = "This is a space piano, like a regular piano, but always in tune! Even if the musician isn't."
		icon_state = "piano"

/obj/structure/piano/attack_hand(mob/user)
	if(!anchored)
		return
	var/datum/component/musical_instrument/instrument = get_component(/datum/component/musical_instrument)
	instrument?.open_window(user)

/obj/structure/piano/attack_tool(obj/item/tool, mob/user)
	if(iswrench(tool))
		var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(anchored)
			if(wrench.do_job(tool, user, src, 4 SECONDS, SPAN_INFO("You begin to loosen \the [src]'s casters...")) && anchored)
				user.visible_message(
					"[user] loosens \the [src]'s casters.",
					"\blue You have loosened \the [src]. Now it can be pulled somewhere else.",
					"You hear a ratchet."
				)
				anchored = FALSE
			return TRUE

		if(wrench.do_job(tool, user, src, 2 SECONDS, SPAN_INFO("You begin to tighten \the [src] to the floor...")) && !anchored)
			user.visible_message(
				"[user] tightens \the [src]'s casters.",
				"\blue You have tightened \the [src]'s casters. Now it can be played again.",
				"You hear a ratchet."
			)
			anchored = TRUE
		return TRUE

	return ..()

/*
 * Piano Component
 */
/datum/component/musical_instrument/piano
	instrument_name = "Piano"

/datum/component/musical_instrument/piano/can_play()
	var/obj/structure/piano/piano = parent_datum
	return ..() && piano.anchored

/datum/component/musical_instrument/piano/can_use(mob/user)
	var/obj/structure/piano/piano = parent_datum
	return ..() && piano.anchored

/datum/component/musical_instrument/piano/play_sound(turf/source, note_sound)
	for(var/mob/M in hearers(15, source))
		M.playsound_local(source, note_sound, 100, falloff = 5)

/datum/component/musical_instrument/piano/get_note_sound(note)
	var/static/list/note_sounds = list(
		"Cn1" = 'sound/instruments/piano/Cn1.ogg',
		"C#1" = 'sound/instruments/piano/C#1.ogg',
		"Db1" = 'sound/instruments/piano/Db1.ogg',
		"Dn1" = 'sound/instruments/piano/Dn1.ogg',
		"D#1" = 'sound/instruments/piano/D#1.ogg',
		"Eb1" = 'sound/instruments/piano/Eb1.ogg',
		"En1" = 'sound/instruments/piano/En1.ogg',
		"E#1" = 'sound/instruments/piano/E#1.ogg',
		"Fb1" = 'sound/instruments/piano/Fb1.ogg',
		"Fn1" = 'sound/instruments/piano/Fn1.ogg',
		"F#1" = 'sound/instruments/piano/F#1.ogg',
		"Gb1" = 'sound/instruments/piano/Gb1.ogg',
		"Gn1" = 'sound/instruments/piano/Gn1.ogg',
		"G#1" = 'sound/instruments/piano/G#1.ogg',
		"Ab1" = 'sound/instruments/piano/Ab1.ogg',
		"An1" = 'sound/instruments/piano/An1.ogg',
		"A#1" = 'sound/instruments/piano/A#1.ogg',
		"Bb1" = 'sound/instruments/piano/Bb1.ogg',
		"Bn1" = 'sound/instruments/piano/Bn1.ogg',
		"B#1" = 'sound/instruments/piano/B#1.ogg',
		"Cb2" = 'sound/instruments/piano/Cb2.ogg',
		"Cn2" = 'sound/instruments/piano/Cn2.ogg',
		"C#2" = 'sound/instruments/piano/C#2.ogg',
		"Db2" = 'sound/instruments/piano/Db2.ogg',
		"Dn2" = 'sound/instruments/piano/Dn2.ogg',
		"D#2" = 'sound/instruments/piano/D#2.ogg',
		"Eb2" = 'sound/instruments/piano/Eb2.ogg',
		"En2" = 'sound/instruments/piano/En2.ogg',
		"E#2" = 'sound/instruments/piano/E#2.ogg',
		"Fb2" = 'sound/instruments/piano/Fb2.ogg',
		"Fn2" = 'sound/instruments/piano/Fn2.ogg',
		"F#2" = 'sound/instruments/piano/F#2.ogg',
		"Gb2" = 'sound/instruments/piano/Gb2.ogg',
		"Gn2" = 'sound/instruments/piano/Gn2.ogg',
		"G#2" = 'sound/instruments/piano/G#2.ogg',
		"Ab2" = 'sound/instruments/piano/Ab2.ogg',
		"An2" = 'sound/instruments/piano/An2.ogg',
		"A#2" = 'sound/instruments/piano/A#2.ogg',
		"Bb2" = 'sound/instruments/piano/Bb2.ogg',
		"Bn2" = 'sound/instruments/piano/Bn2.ogg',
		"B#2" = 'sound/instruments/piano/B#2.ogg',
		"Cb3" = 'sound/instruments/piano/Cb3.ogg',
		"Cn3" = 'sound/instruments/piano/Cn3.ogg',
		"C#3" = 'sound/instruments/piano/C#3.ogg',
		"Db3" = 'sound/instruments/piano/Db3.ogg',
		"Dn3" = 'sound/instruments/piano/Dn3.ogg',
		"D#3" = 'sound/instruments/piano/D#3.ogg',
		"Eb3" = 'sound/instruments/piano/Eb3.ogg',
		"En3" = 'sound/instruments/piano/En3.ogg',
		"E#3" = 'sound/instruments/piano/E#3.ogg',
		"Fb3" = 'sound/instruments/piano/Fb3.ogg',
		"Fn3" = 'sound/instruments/piano/Fn3.ogg',
		"F#3" = 'sound/instruments/piano/F#3.ogg',
		"Gb3" = 'sound/instruments/piano/Gb3.ogg',
		"Gn3" = 'sound/instruments/piano/Gn3.ogg',
		"G#3" = 'sound/instruments/piano/G#3.ogg',
		"Ab3" = 'sound/instruments/piano/Ab3.ogg',
		"An3" = 'sound/instruments/piano/An3.ogg',
		"A#3" = 'sound/instruments/piano/A#3.ogg',
		"Bb3" = 'sound/instruments/piano/Bb3.ogg',
		"Bn3" = 'sound/instruments/piano/Bn3.ogg',
		"B#3" = 'sound/instruments/piano/B#3.ogg',
		"Cb4" = 'sound/instruments/piano/Cb4.ogg',
		"Cn4" = 'sound/instruments/piano/Cn4.ogg',
		"C#4" = 'sound/instruments/piano/C#4.ogg',
		"Db4" = 'sound/instruments/piano/Db4.ogg',
		"Dn4" = 'sound/instruments/piano/Dn4.ogg',
		"D#4" = 'sound/instruments/piano/D#4.ogg',
		"Eb4" = 'sound/instruments/piano/Eb4.ogg',
		"En4" = 'sound/instruments/piano/En4.ogg',
		"E#4" = 'sound/instruments/piano/E#4.ogg',
		"Fb4" = 'sound/instruments/piano/Fb4.ogg',
		"Fn4" = 'sound/instruments/piano/Fn4.ogg',
		"F#4" = 'sound/instruments/piano/F#4.ogg',
		"Gb4" = 'sound/instruments/piano/Gb4.ogg',
		"Gn4" = 'sound/instruments/piano/Gn4.ogg',
		"G#4" = 'sound/instruments/piano/G#4.ogg',
		"Ab4" = 'sound/instruments/piano/Ab4.ogg',
		"An4" = 'sound/instruments/piano/An4.ogg',
		"A#4" = 'sound/instruments/piano/A#4.ogg',
		"Bb4" = 'sound/instruments/piano/Bb4.ogg',
		"Bn4" = 'sound/instruments/piano/Bn4.ogg',
		"B#4" = 'sound/instruments/piano/B#4.ogg',
		"Cb5" = 'sound/instruments/piano/Cb5.ogg',
		"Cn5" = 'sound/instruments/piano/Cn5.ogg',
		"C#5" = 'sound/instruments/piano/C#5.ogg',
		"Db5" = 'sound/instruments/piano/Db5.ogg',
		"Dn5" = 'sound/instruments/piano/Dn5.ogg',
		"D#5" = 'sound/instruments/piano/D#5.ogg',
		"Eb5" = 'sound/instruments/piano/Eb5.ogg',
		"En5" = 'sound/instruments/piano/En5.ogg',
		"E#5" = 'sound/instruments/piano/E#5.ogg',
		"Fb5" = 'sound/instruments/piano/Fb5.ogg',
		"Fn5" = 'sound/instruments/piano/Fn5.ogg',
		"F#5" = 'sound/instruments/piano/F#5.ogg',
		"Gb5" = 'sound/instruments/piano/Gb5.ogg',
		"Gn5" = 'sound/instruments/piano/Gn5.ogg',
		"G#5" = 'sound/instruments/piano/G#5.ogg',
		"Ab5" = 'sound/instruments/piano/Ab5.ogg',
		"An5" = 'sound/instruments/piano/An5.ogg',
		"A#5" = 'sound/instruments/piano/A#5.ogg',
		"Bb5" = 'sound/instruments/piano/Bb5.ogg',
		"Bn5" = 'sound/instruments/piano/Bn5.ogg',
		"B#5" = 'sound/instruments/piano/B#5.ogg',
		"Cb6" = 'sound/instruments/piano/Cb6.ogg',
		"Cn6" = 'sound/instruments/piano/Cn6.ogg',
		"C#6" = 'sound/instruments/piano/C#6.ogg',
		"Db6" = 'sound/instruments/piano/Db6.ogg',
		"Dn6" = 'sound/instruments/piano/Dn6.ogg',
		"D#6" = 'sound/instruments/piano/D#6.ogg',
		"Eb6" = 'sound/instruments/piano/Eb6.ogg',
		"En6" = 'sound/instruments/piano/En6.ogg',
		"E#6" = 'sound/instruments/piano/E#6.ogg',
		"Fb6" = 'sound/instruments/piano/Fb6.ogg',
		"Fn6" = 'sound/instruments/piano/Fn6.ogg',
		"F#6" = 'sound/instruments/piano/F#6.ogg',
		"Gb6" = 'sound/instruments/piano/Gb6.ogg',
		"Gn6" = 'sound/instruments/piano/Gn6.ogg',
		"G#6" = 'sound/instruments/piano/G#6.ogg',
		"Ab6" = 'sound/instruments/piano/Ab6.ogg',
		"An6" = 'sound/instruments/piano/An6.ogg',
		"A#6" = 'sound/instruments/piano/A#6.ogg',
		"Bb6" = 'sound/instruments/piano/Bb6.ogg',
		"Bn6" = 'sound/instruments/piano/Bn6.ogg',
		"B#6" = 'sound/instruments/piano/B#6.ogg',
		"Cb7" = 'sound/instruments/piano/Cb7.ogg',
		"Cn7" = 'sound/instruments/piano/Cn7.ogg',
		"C#7" = 'sound/instruments/piano/C#7.ogg',
		"Db7" = 'sound/instruments/piano/Db7.ogg',
		"Dn7" = 'sound/instruments/piano/Dn7.ogg',
		"D#7" = 'sound/instruments/piano/D#7.ogg',
		"Eb7" = 'sound/instruments/piano/Eb7.ogg',
		"En7" = 'sound/instruments/piano/En7.ogg',
		"E#7" = 'sound/instruments/piano/E#7.ogg',
		"Fb7" = 'sound/instruments/piano/Fb7.ogg',
		"Fn7" = 'sound/instruments/piano/Fn7.ogg',
		"F#7" = 'sound/instruments/piano/F#7.ogg',
		"Gb7" = 'sound/instruments/piano/Gb7.ogg',
		"Gn7" = 'sound/instruments/piano/Gn7.ogg',
		"G#7" = 'sound/instruments/piano/G#7.ogg',
		"Ab7" = 'sound/instruments/piano/Ab7.ogg',
		"An7" = 'sound/instruments/piano/An7.ogg',
		"A#7" = 'sound/instruments/piano/A#7.ogg',
		"Bb7" = 'sound/instruments/piano/Bb7.ogg',
		"Bn7" = 'sound/instruments/piano/Bn7.ogg',
		"B#7" = 'sound/instruments/piano/B#7.ogg',
		"Cb8" = 'sound/instruments/piano/Cb8.ogg',
		"Cn8" = 'sound/instruments/piano/Cn8.ogg',
		"C#8" = 'sound/instruments/piano/C#8.ogg',
		"Db8" = 'sound/instruments/piano/Db8.ogg',
		"Dn8" = 'sound/instruments/piano/Dn8.ogg',
		"D#8" = 'sound/instruments/piano/D#8.ogg',
		"Eb8" = 'sound/instruments/piano/Eb8.ogg',
		"En8" = 'sound/instruments/piano/En8.ogg',
		"E#8" = 'sound/instruments/piano/E#8.ogg',
		"Fb8" = 'sound/instruments/piano/Fb8.ogg',
		"Fn8" = 'sound/instruments/piano/Fn8.ogg',
		"F#8" = 'sound/instruments/piano/F#8.ogg',
		"Gb8" = 'sound/instruments/piano/Gb8.ogg',
		"Gn8" = 'sound/instruments/piano/Gn8.ogg',
		"G#8" = 'sound/instruments/piano/G#8.ogg',
		"Ab8" = 'sound/instruments/piano/Ab8.ogg',
		"An8" = 'sound/instruments/piano/An8.ogg',
		"A#8" = 'sound/instruments/piano/A#8.ogg',
		"Bb8" = 'sound/instruments/piano/Bb8.ogg',
		"Bn8" = 'sound/instruments/piano/Bn8.ogg',
		"B#8" = 'sound/instruments/piano/B#8.ogg',
		"Cb9" = 'sound/instruments/piano/Cb9.ogg',
		"Cn9" = 'sound/instruments/piano/Cn9.ogg'
	)
	return note_sounds[note]