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


/mob/living/carbon/human/ex_act(severity)
	if(!blinded)
		flash_screen()

	var/shielded = 0
	var/b_loss = null
	var/f_loss = null
	switch(severity)
		if(EX_ACT_DEVASTATING)
			b_loss += 500
			if(!prob(getarmor(null, "bomb")))
				gib()
				return
			else
				var/atom/target = get_edge_target_turf(src, get_dir(src, get_step_away(src, src)))
				throw_at(target, 200, 4)
			//return
//				var/atom/target = get_edge_target_turf(user, get_dir(src, get_step_away(user, src)))
				//user.throw_at(target, 200, 4)

		if(2.0)
			if(!shielded)
				b_loss += 60

			f_loss += 60

			if(prob(getarmor(null, "bomb")))
				b_loss = b_loss / 1.5
				f_loss = f_loss / 1.5

			if(!istype(l_ear, /obj/item/clothing/ears/earmuffs) && !istype(r_ear, /obj/item/clothing/ears/earmuffs))
				ear_damage += 30
				ear_deaf += 120
			if(prob(70) && !shielded)
				Paralyse(10)

		if(3.0)
			b_loss += 30
			if(prob(getarmor(null, "bomb")))
				b_loss = b_loss/2
			if(!istype(l_ear, /obj/item/clothing/ears/earmuffs) && !istype(r_ear, /obj/item/clothing/ears/earmuffs))
				ear_damage += 15
				ear_deaf += 60
			if(prob(50) && !shielded)
				Paralyse(10)

	var/update = 0

	// focus most of the blast on one organ
	var/obj/item/organ/external/take_blast = pick(organs)
	update |= take_blast.take_damage(b_loss * 0.9, f_loss * 0.9, used_weapon = "Explosive blast")

	// distribute the remaining 10% on all limbs equally
	b_loss *= 0.1
	f_loss *= 0.1

	var/weapon_message = "Explosive Blast"

	for(var/obj/item/organ/external/temp in organs)
		switch(temp.organ_tag)
			if("head")
				update |= temp.take_damage(b_loss * 0.2, f_loss * 0.2, used_weapon = weapon_message)
			if("chest")
				update |= temp.take_damage(b_loss * 0.4, f_loss * 0.4, used_weapon = weapon_message)
			if("l_arm")
				update |= temp.take_damage(b_loss * 0.05, f_loss * 0.05, used_weapon = weapon_message)
			if("r_arm")
				update |= temp.take_damage(b_loss * 0.05, f_loss * 0.05, used_weapon = weapon_message)
			if("l_leg")
				update |= temp.take_damage(b_loss * 0.05, f_loss * 0.05, used_weapon = weapon_message)
			if("r_leg")
				update |= temp.take_damage(b_loss * 0.05, f_loss * 0.05, used_weapon = weapon_message)
			if("r_foot")
				update |= temp.take_damage(b_loss * 0.05, f_loss * 0.05, used_weapon = weapon_message)
			if("l_foot")
				update |= temp.take_damage(b_loss * 0.05, f_loss * 0.05, used_weapon = weapon_message)
			if("r_hand")
				update |= temp.take_damage(b_loss * 0.05, f_loss * 0.05, used_weapon = weapon_message)
			if("l_hand")
				update |= temp.take_damage(b_loss * 0.05, f_loss * 0.05, used_weapon = weapon_message)
	if(update)
		UpdateDamageIcon()


/mob/living/carbon/human/blob_act()
	if(stat == DEAD)
		return
	to_chat(src, SPAN_WARNING("The blob attacks you!"))
	var/dam_zone = pick("chest", "l_hand", "r_hand", "l_leg", "r_leg")
	var/obj/item/organ/external/affecting = get_organ(ran_zone(dam_zone))
	apply_damage(rand(30, 40), BRUTE, affecting, run_armor_check(affecting, "melee"))

/mob/living/carbon/human/meteorhit(obj/O)
	visible_message(SPAN_DANGER("[src] has been hit by [O]!"))
	if(health > 0)
		var/obj/item/organ/external/affecting = get_organ(pick("chest", "chest", "chest", "head"))
		if(!affecting)
			return
		if(istype(O, /obj/effect/immovablerod))
			if(affecting.take_damage(101, 0))
				UpdateDamageIcon()
		else
			if(affecting.take_damage((istype(O, /obj/effect/meteor/small) ? 10 : 25), 30))
				UpdateDamageIcon()
		updatehealth()
	return

/mob/living/carbon/human/take_animal_damage(mob/living/attacker, damage)
	var/obj/item/organ/external/affecting = get_organ(ran_zone(pick("chest", "l_hand", "r_hand", "l_leg", "r_leg")))
	apply_damage(damage, attacker.melee_damage_type, affecting, run_armor_check(affecting, "melee"))

/mob/living/carbon/human/proc/is_mindshield_implanted()
	for(var/L in contents)
		if(istype(L, /obj/item/implant/mindshield))
			for(var/obj/item/organ/external/O in organs)
				if(L in O.implants)
					return TRUE
	return FALSE

/mob/living/carbon/human/proc/is_loyalty_implanted()
	for(var/L in contents)
		if(istype(L, /obj/item/implant/loyalty))
			for(var/obj/item/organ/external/O in organs)
				if(L in O.implants)
					return TRUE
	return FALSE

/mob/living/carbon/human/attack_slime(mob/living/simple/slime/M)
	if(M.Victim)
		return // can't attack while eating!

	if(health > -100)
		was_attacked(M)
		visible_message(SPAN_DANGER("The [M.name] glomps [src]!"))

		var/damage = rand(1, 3)

		if(isslimeadult(M))
			damage = rand(10, 35)
		else
			damage = rand(5, 25)


		var/dam_zone = pick("head", "chest", "l_arm", "r_arm", "l_leg", "r_leg", "groin")

		var/obj/item/organ/external/affecting = get_organ(ran_zone(dam_zone))
		var/armor_block = run_armor_check(affecting, "melee")
		apply_damage(damage, BRUTE, affecting, armor_block)

		if(M.powerlevel > 0)
			var/stunprob = 10
			var/power = M.powerlevel + rand(0,3)

			switch(M.powerlevel)
				if(1 to 2)
					stunprob = 20
				if(3 to 4)
					stunprob = 30
				if(5 to 6)
					stunprob = 40
				if(7 to 8)
					stunprob = 60
				if(9)
					stunprob = 70
				if(10)
					stunprob = 95

			if(prob(stunprob))
				M.powerlevel -= 3
				if(M.powerlevel < 0)
					M.powerlevel = 0

				visible_message(SPAN_DANGER("The [M.name] has shocked [src]!"))

				Weaken(power)
				if(stuttering < power)
					stuttering = power
				Stun(power)

				make_sparks(5, TRUE, src)

				if(prob(stunprob) && M.powerlevel >= 8)
					adjustFireLoss(M.powerlevel * rand(6, 10))

		updatehealth()

	return


/mob/living/carbon/human/restrained()
	if(istype(wear_suit, /obj/item/clothing/suit/straight_jacket))
		return TRUE
	return ..()

/mob/living/carbon/human/var/co2overloadtime = null
/mob/living/carbon/human/var/temperature_resistance = T0C + 75

// Returns a row of our strip panel, or null if our species has nowhere to wear it.
/mob/living/carbon/human/proc/get_inv_row(label, item_key, obj/item/worn, slot)
	if(!can_use_slot(slot))
		return null
	return "<BR><B>[label]:</B> <A href='byond://?src=\ref[src];item=[item_key]'>[isnotnull(worn) ? worn : "Nothing"]</A>"

/mob/living/carbon/human/show_inv(mob/user)
	user.set_machine(src)
	var/dat = {"
	<B><HR><FONT size=3>[name]</FONT></B>
	<BR><HR>
	<BR><B>Head(Mask):</B> <A href='byond://?src=\ref[src];item=mask'>[isnotnull(wear_mask) ? wear_mask : "Nothing"]</A>
	<BR><B>Left Hand:</B> <A href='byond://?src=\ref[src];item=l_hand'>[isnotnull(l_hand) ? l_hand  : "Nothing"]</A>
	<BR><B>Right Hand:</B> <A href='byond://?src=\ref[src];item=r_hand'>[isnotnull(r_hand) ? r_hand : "Nothing"]</A>
	[get_inv_row("Gloves", "gloves", gloves, SLOT_ID_GLOVES)]
	[get_inv_row("Eyes", "eyes", glasses, SLOT_ID_GLASSES)]
	[get_inv_row("Left Ear", "l_ear", l_ear, SLOT_ID_L_EAR)]
	[get_inv_row("Right Ear", "r_ear", r_ear, SLOT_ID_R_EAR)]
	[get_inv_row("Head", "head", head, SLOT_ID_HEAD)]
	[get_inv_row("Shoes", "shoes", shoes, SLOT_ID_SHOES)]
	[get_inv_row("Belt", "belt", belt, SLOT_ID_BELT)]
	[get_inv_row("Uniform", "uniform", wear_uniform, SLOT_ID_WEAR_UNIFORM)]
	[get_inv_row("(Exo)Suit", "suit", wear_suit, SLOT_ID_WEAR_SUIT)]
	<BR><B>Back:</B> <A href='byond://?src=\ref[src];item=back'>[isnotnull(back) ? back : "Nothing"]</A> [(istype(wear_mask, /obj/item/clothing/mask) && istype(back, /obj/item/tank) && !internal) ? " <A href='byond://?src=\ref[src];item=internal'>Set Internal</A>" : ""]
	[get_inv_row("ID", "id", id_store, SLOT_ID_ID_STORE)]
	[get_inv_row("Suit Storage", "suit_store", suit_store, SLOT_ID_SUIT_STORE)]
	<BR>[isnotnull(handcuffed) ? "<A href='byond://?src=\ref[src];item=handcuff'>Handcuffed</A>" : "<A href='byond://?src=\ref[src];item=handcuff'>Not Handcuffed</A>"]
	<BR>[isnotnull(legcuffed) ? "<A href='byond://?src=\ref[src];item=legcuff'>Legcuffed</A>" : ""]
	<BR>[isnotnull(internal) ? "<A href='byond://?src=\ref[src];item=internal'>Remove Internal</A>" : ""]
	<BR><A href='byond://?src=\ref[src];item=splints'>Remove Splints</A>
	<BR><A href='byond://?src=\ref[src];item=pockets'>Empty Pockets</A>
	<BR><A href='byond://?src=\ref[user];refresh=1'>Refresh</A>
	<BR>"}
	SHOW_BROWSER(user, dat, "window=mob[name];size=340x480")
	onclose(user, "mob[name]")
	return

// called when something steps onto a human
// this could be made more general, but for now just handle mulebot
/mob/living/carbon/human/Crossed(atom/movable/AM)
	var/mob/living/bot/mulebot/mulebot = AM
	if(istype(mulebot))
		mulebot.RunOver(src)

//gets assignment from ID or ID inside PDA or PDA itself
//Useful when player do something with computers
/mob/living/carbon/human/proc/get_assignment(if_no_id = "No id", if_no_job = "No job")
	var/obj/item/pda/pda = id_store
	var/obj/item/card/id/id = id_store
	if(istype(pda))
		if(pda.id && istype(pda.id, /obj/item/card/id))
			. = pda.id.assignment
		else
			. = pda.ownjob
	else if(istype(id))
		. = id.assignment
	else
		return if_no_id
	if(!.)
		. = if_no_job
	return

//gets name from ID or ID inside PDA or PDA itself
//Useful when player do something with computers
/mob/living/carbon/human/proc/get_authentification_name(if_no_id = "Unknown")
	var/obj/item/pda/pda = id_store
	var/obj/item/card/id/id = id_store
	if(istype(pda))
		if(pda.id)
			. = pda.id.registered_name
		else
			. = pda.owner
	else if(istype(id))
		. = id.registered_name
	else
		return if_no_id
	return

//repurposed proc. Now it combines get_id_name() and get_face_name() to determine a mob's name variable. Made into a seperate proc as it'll be useful elsewhere
/mob/living/carbon/human/proc/get_visible_name()
	if(is_lesser_form()) // Hiding their faces doesn't make them any harder to recognise.
		return real_name
	if(wear_mask && HAS_INV_FLAGS(wear_mask, INV_FLAG_HIDE_FACE))	//Wearing a mask which hides our face, use id-name if possible
		return get_id_name("Unknown")
	if(head && HAS_INV_FLAGS(head, INV_FLAG_HIDE_FACE))
		return get_id_name("Unknown")		//Likewise for hats
	var/face_name = get_face_name()
	var/id_name = get_id_name("")
	if(id_name && (id_name != face_name))
		return "[face_name] (as [id_name])"
	return face_name

//Returns "Unknown" if facially disfigured and real_name if not. Useful for setting name when polyacided or when updating a human's name variable
/mob/living/carbon/human/proc/get_face_name()
	var/obj/item/organ/external/head/head = get_organ("head")
	if(!head || head.disfigured || (head.status & ORGAN_DESTROYED) || !real_name || (MUTATION_HUSK in mutations) || (MUTATION_SKELETON in mutations))	//disfigured. use id-name if possible
		return "Unknown"
	return real_name

//gets name from ID or PDA itself, ID inside PDA doesn't matter
//Useful when player is being seen by other mobs
/mob/living/carbon/human/proc/get_id_name(if_no_id = "Unknown")
	. = if_no_id
	if(istype(id_store, /obj/item/pda))
		var/obj/item/pda/P = id_store
		return P.owner
	if(isnotnull(id_store))
		var/obj/item/card/id/I = id_store.get_id()
		if(isnotnull(I))
			return I.registered_name

// Returns the name which security and medical HUDs look up this human's records under.
/mob/living/carbon/human/proc/get_record_name()
	if(isnull(id_store))
		return name
	if(istype(id_store, /obj/item/card/id))
		var/obj/item/card/id/card = id_store
		return card.registered_name
	if(istype(id_store, /obj/item/pda))
		var/obj/item/pda/pda = id_store
		return pda.owner
	return "wot"

//gets ID card object from special clothes slot or null.
/mob/living/carbon/human/proc/get_idcard()
	if(isnotnull(id_store))
		return id_store.get_id()

//Added a safety check in case you want to shock a human mob directly through electrocute_act.
/mob/living/carbon/human/electrocute_act(shock_damage, obj/source, siemens_coeff = 1.0, safety = 0)
	if(!safety)
		if(gloves)
			var/obj/item/clothing/gloves/G = gloves
			siemens_coeff = G.siemens_coefficient
	return ..(shock_damage, source, siemens_coeff)

/mob/living/carbon/human/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(topic.has("refresh"))
		if(isnotnull(machine) && in_range(src, user))
			show_inv(machine)

	//if game hasn't started, can't make an equip_e
	if(topic.has("item") && !user.stat && user.canmove && !user.restrained() && in_range(src, user) && global.PCticker)
		var/obj/effect/equip_e/human/O = new /obj/effect/equip_e/human()
		O.source = user
		O.target = src
		O.item = user.get_active_hand()
		O.s_loc = user.loc
		O.t_loc = loc
		O.place = topic.get_str("item")
		requests += O
		START_PROCESSING(PCobj, O)

	else if(topic.has("criminal"))
		if(hasHUD(usr, "security"))
			var/modified = 0
			var/perpname = "wot"
			if(isnotnull(id_store))
				var/obj/item/card/id/I = id_store.get_id()
				perpname = isnotnull(I) ? I.registered_name : name
			else
				perpname = name
			if(perpname)
				for_no_type_check(var/datum/record/E, GLOBL.data_core.general)
					if(E.fields["name"] == perpname)
						for_no_type_check(var/datum/record/R, GLOBL.data_core.security)
							if(R.fields["id"] == E.fields["id"])
								var/setcriminal = input(user, "Specify a new criminal status for this person.", "Security HUD", R.fields["criminal"]) in list("None", "*Arrest*", "Incarcerated", "Parolled", "Released", "Cancel")
								if(hasHUD(user, "security"))
									if(setcriminal != "Cancel")
										R.fields["criminal"] = setcriminal
										modified = 1

										spawn()
											BITSET(hud_updateflag, WANTED_HUD)
											if(ishuman(user))
												var/mob/living/carbon/human/U = user
												U.handle_regular_hud_updates()
											if(isrobot(user))
												var/mob/living/silicon/robot/U = user
												U.handle_regular_hud_updates()

			if(!modified)
				to_chat(user, SPAN_WARNING("Unable to locate a data core entry for this person."))

	else if(topic.has("secrecord"))
		if(hasHUD(user, "security"))
			var/perpname = get_record_name()
			var/read = 0
			for_no_type_check(var/datum/record/E, GLOBL.data_core.general)
				if(E.fields["name"] == perpname)
					for_no_type_check(var/datum/record/R, GLOBL.data_core.security)
						if(R.fields["id"] == E.fields["id"])
							if(hasHUD(user, "security"))
								to_chat(user, "<b>Name:</b> [R.fields["name"]]	<b>Criminal Status:</b> [R.fields["criminal"]]")
								to_chat(user, "<b>Minor Crimes:</b> [R.fields["mi_crim"]]")
								to_chat(user, "<b>Details:</b> [R.fields["mi_crim_d"]]")
								to_chat(user, "<b>Major Crimes:</b> [R.fields["ma_crim"]]")
								to_chat(user, "<b>Details:</b> [R.fields["ma_crim_d"]]")
								to_chat(user, "<b>Notes:</b> [R.fields["notes"]]")
								to_chat(user, "<a href='byond://?src=\ref[src];secrecordComment=`'>\[View Comment Log\]</a>")
								read = 1

			if(!read)
				to_chat(user, SPAN_WARNING("Unable to locate a data core entry for this person."))

	else if(topic.has("secrecordComment"))
		if(hasHUD(user, "security"))
			var/perpname = get_record_name()
			var/read = 0
			for_no_type_check(var/datum/record/E, GLOBL.data_core.general)
				if(E.fields["name"] == perpname)
					for_no_type_check(var/datum/record/R, GLOBL.data_core.security)
						if(R.fields["id"] == E.fields["id"])
							if(hasHUD(user, "security"))
								read = 1
								var/counter = 1
								while(R.fields["com_[counter]"])
									to_chat(user, "[R.fields["com_[counter]"]]")
									counter++
								if(counter == 1)
									to_chat(user, "No comment found")
								to_chat(user, "<a href='byond://?src=\ref[src];secrecordadd=`'>\[Add comment\]</a>")

			if(!read)
				to_chat(user, SPAN_WARNING("Unable to locate a data core entry for this person."))

	else if(topic.has("secrecordadd"))
		if(hasHUD(user, "security"))
			var/perpname = get_record_name()
			for_no_type_check(var/datum/record/E, GLOBL.data_core.general)
				if(E.fields["name"] == perpname)
					for_no_type_check(var/datum/record/R, GLOBL.data_core.security)
						if(R.fields["id"] == E.fields["id"])
							if(hasHUD(user, "security"))
								var/t1 = copytext(sanitize(input(user, "Add Comment:", "Sec. records", null, null) as message), 1, MAX_MESSAGE_LEN)
								if(!t1 || user.stat || user.restrained() || !hasHUD(user, "security"))
									return
								var/counter = 1
								while(R.fields["com_[counter]"])
									counter++
								if(ishuman(user))
									var/mob/living/carbon/human/U = user
									R.fields["com_[counter]"] = "Made by [U.get_authentification_name()] ([U.get_assignment()]) on [time2text(world.realtime, "DDD MMM DD hh:mm:ss")], [GLOBL.game_year]<BR>[t1]"
								if(isrobot(user))
									var/mob/living/silicon/robot/U = user
									R.fields["com_[counter]"] = "Made by [U.name] ([U.model.display_name] [U.braintype]) on [time2text(world.realtime, "DDD MMM DD hh:mm:ss")], [GLOBL.game_year]<BR>[t1]"

	else if(topic.has("medical"))
		if(hasHUD(user, "medical"))
			var/perpname = get_record_name()
			var/modified = 0
			for_no_type_check(var/datum/record/E, GLOBL.data_core.general)
				if(E.fields["name"] == perpname)
					for_no_type_check(var/datum/record/R, GLOBL.data_core.general)
						if(R.fields["id"] == E.fields["id"])
							var/setmedical = input(user, "Specify a new medical status for this person.", "Medical HUD", R.fields["p_stat"]) in list("*SSD*", "*Deceased*", "Physically Unfit", "Active", "Disabled", "Cancel")
							if(hasHUD(user, "medical"))
								if(setmedical != "Cancel")
									R.fields["p_stat"] = setmedical
									modified = 1
									if(length(GLOBL.data_core.pda_manifest))
										GLOBL.data_core.pda_manifest.Cut()

									spawn()
										if(ishuman(user))
											var/mob/living/carbon/human/U = user
											U.handle_regular_hud_updates()
										if(isrobot(user))
											var/mob/living/silicon/robot/U = user
											U.handle_regular_hud_updates()

			if(!modified)
				to_chat(user, SPAN_WARNING("Unable to locate a data core entry for this person."))

	else if(topic.has("medrecord"))
		if(hasHUD(user, "medical"))
			var/perpname = get_record_name()
			var/read = 0
			for_no_type_check(var/datum/record/E, GLOBL.data_core.general)
				if(E.fields["name"] == perpname)
					for_no_type_check(var/datum/record/R, GLOBL.data_core.medical)
						if(R.fields["id"] == E.fields["id"])
							if(hasHUD(user, "medical"))
								to_chat(user, "<b>Name:</b> [R.fields["name"]]	<b>Blood Type:</b> [R.fields["b_type"]]")
								to_chat(user, "<b>DNA:</b> [R.fields["b_dna"]]")
								to_chat(user, "<b>Minor Disabilities:</b> [R.fields["mi_dis"]]")
								to_chat(user, "<b>Details:</b> [R.fields["mi_dis_d"]]")
								to_chat(user, "<b>Major Disabilities:</b> [R.fields["ma_dis"]]")
								to_chat(user, "<b>Details:</b> [R.fields["ma_dis_d"]]")
								to_chat(user, "<b>Notes:</b> [R.fields["notes"]]")
								to_chat(user, "<a href='byond://?src=\ref[src];medrecordComment=`'>\[View Comment Log\]</a>")
								read = 1

			if(!read)
				to_chat(user, SPAN_WARNING("Unable to locate a data core entry for this person."))

	else if(topic.has("medrecordComment"))
		if(hasHUD(user, "medical"))
			var/perpname = get_record_name()
			var/read = 0
			for_no_type_check(var/datum/record/E, GLOBL.data_core.general)
				if(E.fields["name"] == perpname)
					for_no_type_check(var/datum/record/R, GLOBL.data_core.medical)
						if(R.fields["id"] == E.fields["id"])
							if(hasHUD(user, "medical"))
								read = 1
								var/counter = 1
								while(R.fields["com_[counter]"])
									to_chat(user, "[R.fields["com_[counter]"]]")
									counter++
								if(counter == 1)
									to_chat(user, "No comment found")
								to_chat(user, "<a href='byond://?src=\ref[src];medrecordadd=`'>\[Add comment\]</a>")

			if(!read)
				to_chat(user, SPAN_WARNING("Unable to locate a data core entry for this person."))

	else if(topic.has("medrecordadd"))
		if(hasHUD(user, "medical"))
			var/perpname = get_record_name()
			for_no_type_check(var/datum/record/E, GLOBL.data_core.general)
				if(E.fields["name"] == perpname)
					for_no_type_check(var/datum/record/R, GLOBL.data_core.medical)
						if(R.fields["id"] == E.fields["id"])
							if(hasHUD(user, "medical"))
								var/t1 = copytext(sanitize(input(user, "Add Comment:", "Med. records", null, null)  as message), 1, MAX_MESSAGE_LEN)
								if(!t1 || user.stat || user.restrained() || !hasHUD(user, "medical"))
									return
								var/counter = 1
								while(R.fields["com_[counter]"])
									counter++
								if(ishuman(user))
									var/mob/living/carbon/human/U = user
									R.fields["com_[counter]"] = "Made by [U.get_authentification_name()] ([U.get_assignment()]) on [time2text(world.realtime, "DDD MMM DD hh:mm:ss")], [GLOBL.game_year]<BR>[t1]"
								if(isrobot(user))
									var/mob/living/silicon/robot/U = user
									R.fields["com_[counter]"] = "Made by [U.name] ([U.model.display_name] [U.braintype]) on [time2text(world.realtime, "DDD MMM DD hh:mm:ss")], [GLOBL.game_year]<BR>[t1]"

	else if(topic.has("lookitem"))
		var/obj/item/I = topic.get_obj("lookitem")
		I.examine(usr)

	else if(topic.has("lookmob"))
		var/mob/M = topic.get_mob("lookmob")
		M.examine(usr)

///eyecheck()
///Returns a number between -1 to 2
/mob/living/carbon/human/eyecheck()
	var/number = 0

	if(!species.has_organ["eyes"]) //No eyes, can't hurt them.
		return 2

	if(internal_organs_by_name["eyes"]) // Eyes are fucked, not a 'weak point'.
		var/obj/item/organ/internal/I = internal_organs_by_name["eyes"]
		if(I.is_broken())
			return 2
	else
		return 2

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

/mob/living/carbon/human/get_species()
	if(!species)
		set_species()

	return species.type

/mob/living/carbon/human/get_species_name()
	if(!species)
		set_species()

	return species.name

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
	var/mob/target = input ("Who do you want to project your mind to?") as null | anything in creatures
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

/mob/living/carbon/human/proc/get_visible_gender()
	if(wear_suit && HAS_INV_FLAGS(wear_suit, INV_FLAG_HIDE_JUMPSUIT) && ((head && HAS_INV_FLAGS(head, INV_FLAG_HIDE_MASK)) || wear_mask))
		return NEUTER
	return gender

/mob/living/carbon/human/proc/increase_germ_level(n)
	if(gloves)
		gloves.germ_level += n
	else
		germ_level += n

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

/mob/living/carbon/human/proc/is_lung_ruptured()
	var/obj/item/organ/internal/lungs/L = internal_organs_by_name["lungs"]
	return L?.is_bruised()

/mob/living/carbon/human/proc/rupture_lung()
	var/obj/item/organ/internal/lungs/L = internal_organs_by_name["lungs"]

	if(isnotnull(L) && !L.is_bruised())
		src.custom_pain("You feel a stabbing pain in your chest!", 1)
		L.damage = L.min_bruised_damage

/*
/mob/living/carbon/human/verb/simulate()
	set name = "sim"
	set background = BACKGROUND_ENABLED

	var/damage = input("Wound damage","Wound damage") as num

	var/germs = 0
	var/tdamage = 0
	var/ticks = 0
	while (germs < 2501 && ticks < 100000 && round(damage/10)*20)
		log_misc("VIRUS TESTING: [ticks] : germs [germs] tdamage [tdamage] prob [round(damage/10)*20]")
		ticks++
		if (prob(round(damage/10)*20))
			germs++
		if (germs == 100)
			to_world("Reached stage 1 in [ticks] ticks")
		if (germs > 100)
			if (prob(10))
				damage++
				germs++
		if (germs == 1000)
			to_world("Reached stage 2 in [ticks] ticks")
		if (germs > 1000)
			damage++
			germs++
		if (germs == 2500)
			to_world("Reached stage 3 in [ticks] ticks")
	to_world("Mob took [tdamage] tox damage")
*/
//returns TRUE if made bloody, returns FALSE otherwise

/mob/living/carbon/human/add_blood(mob/living/carbon/human/M)
	if(!..())
		return FALSE
	//if this blood isn't already in the list, add it
	if(blood_DNA[M.dna.unique_enzymes])
		return FALSE //already bloodied with this blood. Cannot add more.
	blood_DNA[M.dna.unique_enzymes] = M.dna.b_type
	hand_blood_color = blood_color
	src.update_inv_gloves()	//handles bloody hands overlays and updating
	verbs += /mob/living/carbon/human/proc/bloody_doodle
	return TRUE //we applied blood to the item

/mob/living/carbon/human/clean_blood(clean_feet)
	. = ..()
	if(isnotnull(gloves))
		if(gloves.clean_blood())
			update_inv_gloves()
		gloves.germ_level = 0
	else
		if(. || bloody_hands)
			bloody_hands = 0
			update_inv_gloves()
		germ_level = 0

	if(clean_feet && !shoes && length(feet_blood_DNA))
		feet_blood_color = null
		feet_blood_DNA = null
		update_inv_shoes(1)
		return TRUE

/mob/living/carbon/human/get_visible_implants(class = 0)
	var/list/visible_implants = list()
	for(var/obj/item/organ/external/organ in src.organs)
		for(var/obj/item/O in organ.implants)
			if(!istype(O,/obj/item/implant) && O.w_class > class)
				visible_implants += O

	return(visible_implants)

/mob/living/carbon/human/on_object_yanked(obj/item/object)
	var/obj/item/organ/external/affected = null
	for(var/obj/item/organ/external/limb in organs) // Find the limb that it's stuck in.
		if(object in limb.implants)
			affected = limb

	affected.implants.Remove(object)
	shock_stage += 10
	bloody_hands(src)

	//if(prob(10)) //I'M SO ANEMIC I COULD JUST -DIE-.
	if(prob(40)) //I'M SO ANEMIC I COULD JUST -DIE-.
		affected.wounds.Add(new /datum/wound/internal_bleeding(15))
		custom_pain("Something tears wetly in your [affected.display_name] as [object] is pulled free!", 1)

/mob/living/carbon/human/proc/handle_embedded_objects()
	for(var/obj/item/organ/external/organ in src.organs)
		if(organ.status & ORGAN_SPLINTED) //Splints prevent movement.
			continue
		for(var/obj/item/O in organ.implants)
			if(!istype(O, /obj/item/implant) && prob(5)) //Moving with things stuck in you could be bad.
				// All kinds of embedded objects cause bleeding.
				var/msg = null
				switch(rand(1, 3))
					if(1)
						msg = SPAN_WARNING("A spike of pain jolts your [organ.display_name] as you bump [O] inside.")
					if(2)
						msg = SPAN_WARNING("Your movement jostles [O] in your [organ.display_name] painfully.")
					if(3)
						msg = SPAN_WARNING("[O] in your [organ.display_name] twists painfully as you move.")
				to_chat(src, msg)

				organ.take_damage(rand(1, 3), 0, 0)
				if(!(organ.status & ORGAN_ROBOT)) //There is no blood in protheses.
					organ.status |= ORGAN_BLEEDING
					src.adjustToxLoss(rand(1, 3))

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

// Takes the typepath of the new species.
/mob/living/carbon/human/proc/set_species(new_species, force_organs)
	if(isnull(dna))
		if(isnull(new_species))
			new_species = /decl/species/human
	else
		if(isnull(new_species))
			new_species = dna.species
		else
			dna.species = new_species

	if(isnotnull(species))
		if(species.type == new_species)
			return
		if(isnotnull(species.language))
			remove_language(species.language)
		if(isnotnull(species.default_language))
			remove_language(species.default_language)

	var/decl/species/old_species = species
	species = GET_DECL_INSTANCE(new_species)
	if(isnotnull(old_species))
		on_innate_traits_changed(old_species.traits)
		remove_component(get_component(/datum/component/grudge_holder)) // Our new species might not hold them.

	if(force_organs || !length(organs))
		species.create_organs(src)

	if(isnotnull(species.language))
		add_language(species.language)
	if(isnotnull(species.default_language))
		add_language(species.default_language)

	if(isnotnull(vessel)) // If we're only just being created, then make_blood() handles this.
		if(HAS_SPECIES_FLAGS(species, SPECIES_FLAG_NO_BLOOD))
			vessel.clear_reagents()
		else if(HAS_SPECIES_FLAGS(old_species, SPECIES_FLAG_NO_BLOOD))
			restore_blood()

	spawn(0)
		if(!GC_DESTROYED(src))
			if(isnull(stand_icon)) // We've only just been created, so nothing has drawn us yet.
				regenerate_icons()
			else
				update_icons()

	speak_emote = species.speak_emote || list("says")
	mob_bump_flag = species.bump_flag
	mob_swap_flags = species.swap_flags
	mob_push_flags = species.push_flags
	update_pass_flags()
	if(species.holder_type != old_species?.holder_type)
		update_scoopable()

	if(isnotnull(species))
		species.handle_post_spawn(src)
		return TRUE
	else
		return FALSE

/mob/living/carbon/human/on_dna_copied()
	if(is_lesser_form()) // We stay as we are, but this is who we'll become if we're ever humanised.
		var/decl/species/new_species = GET_DECL_INSTANCE(dna.species)
		original_name = dna.real_name
		original_species = new_species.greater_form || new_species.type // It might have come from a lesser form too.
		return
	..()
	change_species(dna.species)

// Turns us into another species, by typepath. This is for somebody who already exists, use set_species() for a body which is still being made.
// We keep our limbs, our injuries and the languages that we know. Returns TRUE if our species changed.
/mob/living/carbon/human/proc/change_species(new_species)
	if(isnull(new_species) || species.type == new_species)
		return FALSE

	var/decl/species/old_species = species
	var/was_lesser_form = is_lesser_form()
	var/list/decl/language/known_languages = languages.Copy()
	old_species.remove_inherent_verbs(src)
	set_species(new_species)
	languages |= known_languages
	if(!is_lesser_form())
		if(was_lesser_form)
			forget_lesser_languages(old_species)
		original_name = null
		original_species = null
		original_languages = null
	else
		if(!was_lesser_form)
			original_name = real_name
			original_species = old_species.type
			original_languages = known_languages
		if(isnotnull(original_species))
			dna?.species = original_species // Our DNA is still that of a person, it just has the monkey gene.
	if(was_lesser_form != is_lesser_form())
		voice_name = is_lesser_form() ? lowertext(species.name) : "unknown"
		refresh_changeling_powers()
	swap_internal_organs(old_species)
	drop_unwearable_items()

	// Our new species might not have any way of recovering from these.
	var/cured_limb_status = 0
	if(HAS_SPECIES_FLAGS(species, SPECIES_FLAG_NO_BREATHE))
		setOxyLoss(0)
	if(HAS_SPECIES_FLAGS(species, SPECIES_FLAG_NO_SCAN))
		setCloneLoss(0)
		cured_limb_status |= ORGAN_MUTATED
	if(!species.has_bones)
		cured_limb_status |= ORGAN_BROKEN | ORGAN_SPLINTED
	for_no_type_check(var/obj/item/organ/external/limb, organs)
		limb.status &= ~cured_limb_status

	updatehealth()
	if(isnotnull(client) && old_species.hud_type != species.hud_type)
		create_hud()
		update_action_buttons()
	regenerate_icons()
	return TRUE

// People don't keep the languages of the lesser form that they were, unless they already knew them.
/mob/living/carbon/human/proc/forget_lesser_languages(decl/species/lesser_species)
	for(var/language_type in list(lesser_species.language, lesser_species.default_language))
		if(isnull(language_type) || language_type == species.language || language_type == species.default_language)
			continue
		if(!(GET_DECL_INSTANCE(language_type) in original_languages))
			remove_language(language_type)

// We still understand the languages that we knew as a person while we're a lesser form, but can't speak them.
/mob/living/carbon/human/can_speak(decl/language/speaking)
	if(is_lesser_form() && (speaking in original_languages))
		if(speaking.type != species.language && speaking.type != species.default_language && !HAS_LANGUAGE_FLAGS(speaking, LANGUAGE_FLAG_HIVEMIND))
			return FALSE
	return ..()

/mob/living/carbon/human/get_default_language()
	if(isnull(species.default_language) || universal_speak) // Everybody understands us anyway.
		return null
	return GET_DECL_INSTANCE(species.default_language)

// Whatever we wrote about ourselves describes the person that we used to be.
/mob/living/carbon/human/print_flavor_text()
	return isnull(original_name) ? ..() : null

// Lets us be picked up if our species is small enough. If it isn't and somebody's carrying us, then they drop us.
/mob/living/carbon/human/proc/update_scoopable()
	remove_component(get_component(/datum/component/scoopable))
	if(isnotnull(species.holder_type))
		add_component(/datum/component/scoopable, species.holder_type)
	else if(istype(loc, /obj/item/holder))
		var/obj/item/holder/holder = loc
		holder.release()

// Swaps the internal organs that our old species has for the ones that our new species should have, and keeps any that already fit.
// If one takes the place of another, then it takes on its damage too.
/mob/living/carbon/human/proc/swap_internal_organs(decl/species/old_species)
	for(var/organ_name in (old_species.has_organ | species.has_organ))
		var/obj/item/organ/internal/old_organ = internal_organs_by_name[organ_name]
		if(isnull(old_organ) && (organ_name in old_species.has_organ))
			continue // We'd already lost this one.

		var/new_type = species.has_organ[organ_name]
		if(old_organ?.type == new_type)
			continue
		if(old_organ?.robotic == 2 && istype(old_organ, new_type)) // Mechanical organs work in anybody.
			continue
		var/old_damage = old_organ?.damage
		qdel(old_organ)
		if(isnull(new_type))
			continue

		var/obj/item/organ/internal/new_organ = new new_type(src)
		new_organ.damage = old_damage || 0

/mob/living/carbon/human/is_lesser_form()
	return isnotnull(species?.greater_form)

/mob/living/carbon/human/is_person()
	return !is_lesser_form()

/mob/living/carbon/human/get_virus_species()
	return is_lesser_form() ? (original_species || species.greater_form) : species.type

/mob/living/carbon/human/update_pass_flags()
	..()
	SET_PASS_FLAGS(src, species.pass_flags)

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

/mob/living/carbon/human/proc/bloody_doodle()
	set category = PANEL_IC
	set name = "Write in blood"
	set desc = "Use blood on your hands to write a short message on the floor or a wall, murder mystery style."

	if(src.stat)
		return

	if(usr != src)
		return FALSE //something is terribly wrong

	if(!bloody_hands)
		verbs -= /mob/living/carbon/human/proc/bloody_doodle

	if(src.gloves)
		to_chat(src, SPAN_WARNING("Your [src.gloves] are getting in the way."))
		return

	var/turf/open/T = src.loc
	if(!istype(T)) //to prevent doodling out of mechs and lockers
		to_chat(src, SPAN_WARNING("You cannot reach the floor."))
		return

	var/direction = input(src, "Which way?", "Tile selection") as anything in list("Here", "North", "South", "East", "West")
	if(direction != "Here")
		T = get_step(T, text2dir(direction))
	if(!istype(T))
		to_chat(src, SPAN_WARNING("You cannot doodle there."))
		return

	var/num_doodles = 0
	for(var/obj/effect/decal/cleanable/blood/writing/W in T)
		num_doodles++
	if(num_doodles > 4)
		to_chat(src, SPAN_WARNING("There is no space to write on!"))
		return

	var/max_length = bloody_hands * 30 //tweeter style

	var/message = stripped_input(src, "Write a message. It cannot be longer than [max_length] characters.", "Blood writing", "")

	if(message)
		var/used_blood_amount = round(length(message) / 30, 1)
		bloody_hands = max(0, bloody_hands - used_blood_amount) //use up some blood

		if(length(message) > max_length)
			message += "-"
			to_chat(src, SPAN_WARNING("You ran out of blood to write with!"))

		var/obj/effect/decal/cleanable/blood/writing/W = new(T)
		W.basecolor = (hand_blood_color) ? hand_blood_color : "#A10808"
		W.update_icon()
		W.message = message
		W.add_fingerprint(src)

// Gives us back any internal organs that our species should have but we've lost, such as a removed brain.
/mob/living/carbon/human/proc/restore_internal_organs()
	for(var/organ_name in species.has_organ)
		if(isnull(internal_organs_by_name[organ_name]))
			var/organ_type = species.has_organ[organ_name]
			new organ_type(src)
	if(brain_op_stage == 4)
		brain_op_stage = 0

/mob/living/carbon/human/take_brain(atom/new_loc)
	var/obj/item/organ/internal/brain/brain = internal_organs_by_name["brain"]
	if(isnull(brain))
		return isnull(species.has_organ["brain"]) ? ..() : null
	brain_op_stage = 4
	brain.remove()
	brain.forceMove(new_loc)
	return brain

// Returns TRUE if the provided item is one of our own organs, rather than something that we're carrying.
/mob/proc/is_own_organ(obj/item/item)
	return FALSE

/mob/living/carbon/human/is_own_organ(obj/item/organ/item)
	return istype(item) && item.owner == src

// Our organs can only be taken out of us by surgery.
/mob/living/carbon/human/drop_from_inventory(obj/item/W)
	return is_own_organ(W) ? FALSE : ..()

/mob/living/carbon/human/get_contents()
	return ..() - internal_organs - organs

/mob/living/carbon/human/has_brain()
	if(internal_organs_by_name["brain"])
		var/obj/item/organ/internal/brain = internal_organs_by_name["brain"]
		if(brain && istype(brain))
			return TRUE
	return FALSE
