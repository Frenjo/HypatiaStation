/mob/living/carbon/human
	name = "unknown"
	real_name = "unknown"
	voice_name = "unknown"
	icon = 'icons/mob/human.dmi'
	icon_state = "body_m_s"

	emote_stat = UNCONSCIOUS

	var/alist/hud_list
	var/decl/species/species //Contains icon generation and language information, set during New().
	var/embedded_flag	  //To check if we've need to roll for damage on movement while an item is imbedded in us.

/mob/living/carbon/human/New(new_loc, new_species = null)
	LAZYINITALIST(hud_list)

	if(isnull(dna))
		dna = new /datum/dna(null)
		// Species name is handled by set_species()

	if(!species)
		if(new_species)
			set_species(new_species)
		else
			set_species()

	create_reagents(1000)

	hud_list[HEALTH_HUD]		= image('icons/hud/hud.dmi', src, "hudhealth100")
	hud_list[STATUS_HUD]		= image('icons/hud/hud.dmi', src, "hudhealthy")
	hud_list[ID_HUD]			= image('icons/hud/hud.dmi', src, "hudunknown")
	hud_list[WANTED_HUD]		= image('icons/hud/hud.dmi', src, "hudblank")
	hud_list[IMPSHIELD_HUD]		= image('icons/hud/hud.dmi', src, "hudblank")
	hud_list[IMPLOYAL_HUD]		= image('icons/hud/hud.dmi', src, "hudblank")
	hud_list[IMPCHEM_HUD]		= image('icons/hud/hud.dmi', src, "hudblank")
	hud_list[IMPTRACK_HUD]		= image('icons/hud/hud.dmi', src, "hudblank")
	hud_list[SPECIALROLE_HUD]	= image('icons/hud/hud.dmi', src, "hudblank")
	hud_list[STATUS_HUD_OOC]	= image('icons/hud/hud.dmi', src, "hudhealthy")

	. = ..()

	dna.real_name = real_name

	//prev_gender = gender // Debug for plural genders
	make_blood()

/mob/living/carbon/human/Stat()
	..()
	statpanel(PANEL_STATUS)

	stat("Intent:", "[a_intent]")
	stat("Move Mode:", "[move_intent.name]")
	if(runs_on_battery())
		var/obj/item/organ/internal/battery/battery = get_organ_by_function(/decl/organ_function/power)
		stat("Battery:", isnull(battery) ? "Missing" : "[round(battery.get_charge_fraction() * 100)]%")
	var/decl/special_role/malf_ai/malf_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	if(malf_role.takeover_declared)
		stat(null, "Time left: [malf_role.get_takeover_time()]")
	if(global.PCemergency)
		var/timeleft
		if(global.PCemergency.departure_held)
			stat(null, "ETD-HELD")
		else if(global.PCemergency.online())
			if(global.PCemergency.has_eta())
				timeleft = global.PCemergency.estimate_arrival_time()
				stat(null, "ETA-[(timeleft / 60) % 60]:[add_zero(num2text(timeleft % 60), 2)]")
			else
				timeleft = global.PCemergency.estimate_launch_time()
				stat(null, "ETD-[(timeleft / 60) % 60]:[add_zero(num2text(timeleft % 60), 2)]")

	if(client.statpanel == PANEL_STATUS)
		if(internal)
			if(!internal.air_contents)
				qdel(internal)
			else
				stat("Internal Atmosphere Info", internal.name)
				stat("Tank Pressure", internal.air_contents.return_pressure())
				stat("Distribution Pressure", internal.distribute_pressure)

		var/obj/item/organ/internal/xenos/plasmavessel/P = internal_organs_by_name["plasma vessel"]
		if(P)
			stat(null, "Plasma Stored: [P.stored_plasma]/[P.max_plasma]")

		if(mind)
			if(mind.changeling)
				stat("Chemical Storage", mind.changeling.chem_charges)
				stat("Genetic Damage Time", mind.changeling.geneticdamage)
		var/obj/item/clothing/suit/space/ninja/ninja_suit = wear_suit
		if(istype(ninja_suit) && ninja_suit.is_suit_initialized)
			stat("Energy Charge", round(ninja_suit.cell.charge / 100))

/mob/living/carbon/human/restrained()
	if(istype(wear_suit, /obj/item/clothing/suit/straight_jacket))
		return TRUE
	return ..()

// called when something steps onto a human
// this could be made more general, but for now just handle mulebot
/mob/living/carbon/human/Crossed(atom/movable/AM)
	var/mob/living/bot/mulebot/mulebot = AM
	if(istype(mulebot))
		mulebot.RunOver(src)

///eyecheck()
///Returns how well we're protected from bright lights. They affect us at 0 or below, and below that is worse than usual
/mob/living/carbon/human/eyecheck()
	var/number = 0

	if(!species.needs_organ_function(/decl/organ_function/sight) || runs_on_battery()) //No eyes, can't hurt them. Bright lights don't bother optical sensors either.
		return 2

	var/obj/item/organ/internal/eyes/eyes = get_organ_by_function(/decl/organ_function/sight)
	if(isnull(eyes) || eyes.is_broken()) // Eyes are fucked, not a 'weak point'.
		return 2
	number += eyes.flash_protection

	if(istype(head, /obj/item/clothing/head/welding))
		var/obj/item/clothing/head/welding/welding = head
		if(!welding.up)
			number += 2
	if(istype(head, /obj/item/clothing/head/helmet/space))
		number += 2
	if(istype(glasses, /obj/item/clothing/glasses/thermal))
		number -= 1
	if(istype(glasses, /obj/item/clothing/glasses/sunglasses))
		number += 1
	if(istype(glasses, /obj/item/clothing/glasses/welding))
		var/obj/item/clothing/glasses/welding/welding = glasses
		if(!welding.up)
			number += 2
	return number

/mob/living/carbon/human/get_innate_traits()
	return species?.traits

/mob/living/carbon/human/abiotic(full_body = 0)
	if(full_body && ((src.l_hand && !src.l_hand.abstract) || (src.r_hand && !src.r_hand.abstract) || (src.back || src.wear_mask || src.head || src.shoes || src.wear_uniform || src.wear_suit || src.glasses || src.l_ear || src.r_ear || src.gloves)))
		return TRUE

	if((src.l_hand && !src.l_hand.abstract) || (src.r_hand && !src.r_hand.abstract))
		return TRUE

	return FALSE

/mob/living/carbon/human/proc/check_dna()
	dna.check_integrity(src)
	return

/mob/living/carbon/human/proc/vomit()
	if(HAS_SPECIES_FLAGS(species, SPECIES_FLAG_IS_SYNTHETIC))
		return //Machines don't throw up.

	if(!lastpuke)
		lastpuke = 1
		to_chat(src, SPAN_WARNING("You feel nauseous..."))
		spawn(150)	//15 seconds until second warning
			to_chat(src, SPAN_WARNING("You feel like you are about to throw up!"))
			spawn(100)	//and you have 10 more for mad dash to the bucket
				Stun(5)

				visible_message(
					SPAN_WARNING("[src] throws up!"),
					SPAN_WARNING("You throw up!")
				)
				playsound(loc, 'sound/effects/splat.ogg', 50, 1)

				var/turf/location = loc
				if(isopenturf(location))
					location.add_vomit_floor(src, 1)

				nutrition -= 40
				adjustToxLoss(-3)
				spawn(350)	//wait 35 seconds before next volley
					lastpuke = 0

/mob/living/carbon/human/revive()
	for(var/obj/item/organ/external/O in organs)
		O.status &= ~ORGAN_BROKEN
		O.status &= ~ORGAN_BLEEDING
		O.status &= ~ORGAN_SPLINTED
		O.status &= ~ORGAN_CUT_AWAY
		O.status &= ~ORGAN_ATTACHABLE
		if(!O.amputated)
			O.status &= ~ORGAN_DESTROYED
			O.destspawn = 0
		O.wounds.Cut()
		O.heal_damage(1000, 1000, 1, 1)

	var/obj/item/organ/external/head/h = organs_by_name["head"]
	h.disfigured = FALSE

	for(var/obj/item/organ/external/head/H in GLOBL.movable_atom_list)
		if(H.brainmob)
			if(H.brainmob.real_name == src.real_name)
				if(H.brainmob.mind)
					H.brainmob.mind.transfer_to(src)
					qdel(H)

	restore_internal_organs()
	for(var/obj/item/organ/internal/I in internal_organs)
		I.damage = 0
		I.cut_away = FALSE

	for(var/datum/disease/virus in viruses)
		virus.cure()
	for(var/ID in virus2)
		var/datum/disease2/disease/V = virus2[ID]
		V.cure(src)

	..()

/mob/living/carbon/human/verb/check_pulse()
	set category = null
	set name = "Check Pulse"
	set desc = "Approximately count somebody's pulse. Requires you to stand still at least 6 seconds."
	set src in view(1)
	var/self = 0

	if(usr.stat == UNCONSCIOUS || usr.restrained() || !isliving(usr))
		return

	if(usr == src)
		self = 1
	if(!self)
		usr.visible_message(
			SPAN_INFO("[usr] kneels down, puts \his hand on [src]'s wrist and begins counting their pulse."),
			"You begin counting [src]'s pulse"
		)
	else
		usr.visible_message(
			SPAN_INFO("[usr] begins counting their pulse."),
			"You begin counting your pulse."
		)

	if(src.pulse)
		to_chat(usr, SPAN_INFO("[self ? "You have a" : "[src] has a"] pulse! Counting..."))
	else
		to_chat(usr, SPAN_WARNING("[src] has no pulse!"))	//it is REALLY UNLIKELY that a dead person would check his own pulse
		return

	to_chat(usr, "Don't move until counting is finished.")
	var/time = world.time
	sleep(60)
	if(usr.l_move_time >= time)	//checks if our mob has moved during the sleep()
		to_chat(usr, "You moved while counting. Try again.")
	else
		to_chat(usr, SPAN_INFO("[self ? "Your" : "[src]'s"] pulse is [src.get_pulse(GETPULSE_HAND)]."))

// Lesser forms only need their hands free, so they can keep whatever they're wearing.
/mob/living/carbon/human/get_vent_item_problem()
	if(!is_lesser_form())
		return ..()
	. = can_use_vents() // Somebody could have picked us up while we were choosing a vent.
	if(.)
		return
	if(isnotnull(handcuffed) || isnotnull(legcuffed))
		return "You can't crawl through vents while you're cuffed!"
	if(isnotnull(l_hand) || isnotnull(r_hand))
		return "You can't crawl through vents while you're carrying something!"
	return null

// Either our species or our shoes can stop us from slipping over.
/mob/living/carbon/human/is_slip_proof()
	return HAS_SPECIES_FLAGS(species, SPECIES_FLAG_NO_SLIP) || (isnotnull(shoes) && HAS_ITEM_FLAGS(shoes, ITEM_FLAG_NO_SLIP))