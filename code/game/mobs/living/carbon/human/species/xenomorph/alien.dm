/proc/create_new_xenomorph(caste_type, target)
	target = GET_TURF(target)
	if(isnull(target) || isnull(caste_type))
		return

	var/mob/living/carbon/human/new_alien = new /mob/living/carbon/human(target)
	new_alien.set_species(caste_type)
	return new_alien

/mob/living/carbon/human/xdrone/New(new_loc)
	h_style = "Bald"
	. = ..(new_loc, /decl/species/xenos/drone)

/mob/living/carbon/human/xsentinel/New(new_loc)
	h_style = "Bald"
	. = ..(new_loc, /decl/species/xenos/sentinel)

/mob/living/carbon/human/xhunter/New(new_loc)
	h_style = "Bald"
	. = ..(new_loc, /decl/species/xenos/hunter)

/mob/living/carbon/human/xqueen/New(new_loc)
	h_style = "Bald"
	. = ..(new_loc, /decl/species/xenos/queen)

/mob/living/carbon/human/Stat()
	. = ..()

// I feel like we should generalize/condense down all the various icon-rendering antag procs.
/*
----------------------------------------
Proc: AddInfectionImages()
Des: Gives the client of the alien an image on each infected mob.
----------------------------------------
*/
/mob/living/carbon/human/proc/AddInfectionImages()
	if(isnotnull(client))
		for(var/mob/living/C in GLOBL.mob_list)
			if(C.has_trait(/decl/trait/alien_host))
				var/obj/item/alien_embryo/A = locate() in C
				client.images.Add(image('icons/mob/simple/alien.dmi', loc = C, icon_state = "infected[A?.stage || 0]"))

/*
----------------------------------------
Proc: RemoveInfectionImages()
Des: Removes all infected images from the alien.
----------------------------------------
*/
/mob/living/carbon/human/proc/RemoveInfectionImages()
	if(isnotnull(client))
		for_no_type_check(var/image/I, client.images)
			if(dd_hasprefix_case(I.icon_state, "infected"))
				qdel(I)

/* TODO: Convert this over.
/mob/living/carbon/human/alien/show_inv(mob/user)
	user.set_machine(src)
	var/dat = {"
	<B><HR><FONT size=3>[name]</FONT></B>
	<BR><HR>
	<BR><B>Left Hand:</B> <A href='byond://?src=\ref[src];item=l_hand'>[(l_hand ? "[l_hand]" : "Nothing")]</A>
	<BR><B>Right Hand:</B> <A href='byond://?src=\ref[src];item=r_hand'>[(r_hand ? "[r_hand]" : "Nothing")]</A>
	<BR><B>Head:</B> <A href='byond://?src=\ref[src];item=head'>[(head ? "[head]" : "Nothing")]</A>
	<BR><B>(Exo)Suit:</B> <A href='byond://?src=\ref[src];item=suit'>[(wear_suit ? "[wear_suit]" : "Nothing")]</A>
	<BR><A href='byond://?src=\ref[src];item=pockets'>Empty Pouches</A>
	<BR>"}
	SHOW_BROWSER(user, dat, "window=mob[name];size=340x480")
	onclose(user, "mob[name]")
	return
	*/

/* TODO: Convert this over.
/mob/living/carbon/human/alien/queen/large
	icon = 'icons/mob/simple/alienqueen.dmi'
	icon_state = "queen_s"
	pixel_x = -16
/mob/living/carbon/human/alien/queen/large/update_icons()
	lying_prev = lying	//so we don't update overlays for lying/standing unless our stance changes again
	update_hud()		//TODO: remove the need for this to be here
	cut_overlays()
	if(lying)
		if(resting)					icon_state = "queen_sleep"
		else						icon_state = "queen_l"
		for(var/image/I in overlays_lying)
			add_overlay(I)
	else
		icon_state = "queen_s"
		for(var/image/I in overlays_standing)
			add_overlay(I)*/