/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<SPIDEROS>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
The suit's built-in computer, which uses nano/templates/spideros.tmpl and nano/css/spideros.css.
*/

//=======//SUIT ACTION//=======//

/datum/action/ninja/spideros
	name = "SpiderOS"
	button_icon_state = "spideros"

/datum/action/ninja/spideros/get_problem()
	var/obj/item/clothing/suit/space/ninja/suit = target
	if(suit.controller != NINJA_WEARER_CONTROL || suit.suit_busy)
		return "The interface is locked!"
	return null

/datum/action/ninja/spideros/trigger()
	. = ..()
	if(!.)
		return
	var/obj/item/clothing/suit/space/ninja/suit = target
	suit.ui_interact(owner)

//=======//SPIDEROS WINDOW//=======//

/obj/item/clothing/suit/space/ninja/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null)
	if(!is_suit_initialized || isnull(user) || user != get_spideros_user())
		ui?.close()
		return

	var/alist/data = get_spideros_data()
	ui = global.PCnanoui.try_update_ui(user, src, ui_key, ui, data)
	if(isnull(ui))
		ui = new /datum/nanoui(user, src, ui_key, "spideros.tmpl", "SpiderOS v.[controller == NINJA_WEARER_CONTROL ? "1.337" : "ERR-RR00123"]", 880, 670)
		ui.add_stylesheet("spideros.css")
		ui.set_initial_data(data)
		ui.open()
		ui.set_auto_update()

// The suit can still be used while the wearer is lying down or handcuffed.
/obj/item/clothing/suit/space/ninja/get_nanoui_status(mob/user)
	return user == get_spideros_user() ? STATUS_INTERACTIVE : STATUS_DISABLED

// Returns whoever is in control of the suit, as only they can use SpiderOS.
/obj/item/clothing/suit/space/ninja/proc/get_spideros_user()
	RETURN_TYPE(/mob/living)

	return controller == NINJA_WEARER_CONTROL ? affecting : AI

// Returns TRUE if the user is in control of the suit and able to use SpiderOS.
// This should be checked again after anything that waits for the user.
/obj/item/clothing/suit/space/ninja/proc/can_use_spideros(mob/living/user)
	if(!is_suit_initialized || isnull(affecting) || isnull(user) || user != get_spideros_user() || user.stat)
		return FALSE
	return user == AI ? AI.loc == src : affecting.wear_suit == src

//=======//SPIDEROS DATA//=======//

// Returns all of the data for the window. Only the page which is open gets its data sent.
/obj/item/clothing/suit/space/ninja/proc/get_spideros_data()
	RETURN_TYPE(/alist)

	if(!can_open_page(spideros_page))
		spideros_page = SPIDEROS_PAGE_MEDICAL

	. = alist(
		"page" = spideros_page,
		"chapter" = spideros_chapter,
		"menu" = get_spideros_menu(),
		"hacked" = controller == NINJA_AI_CONTROL,
		"name" = affecting.real_name,
		"icon" = get_icon_css('icons/mob/mob.dmi', "s-ninja"),
		"time" = worldtime2text(),
		"charge" = round(cell.percent()),
		"charge_amount" = "[round(cell.charge)] / [cell.maxcharge]",
		"smoke_bombs" = get_roman_numeral(smoke_bombs),
		"adrenaline" = get_roman_numeral(adrenaline_boosts),
		"stealth" = stealth_mode,
		"pai" = isnotnull(pai)
	)
	switch(spideros_page)
		if(SPIDEROS_PAGE_AIR)
			.["air"] = get_air_data()
		if(SPIDEROS_PAGE_MESSENGER)
			.["pdas"] = get_pda_data()
			if(can_open_page(SPIDEROS_PAGE_HIDDEN)) // None of this is in the template because players can read those.
				.["extra_link"] = alist("name" = "Hidden Menu", "page" = SPIDEROS_PAGE_HIDDEN)
		if(SPIDEROS_PAGE_MEDICAL)
			.["medical"] = get_medical_data()
		if(SPIDEROS_PAGE_MANUAL)
			.["manual"] = get_manual_data()
		if(SPIDEROS_PAGE_AI)
			.["ai"] = get_ai_data()
		if(SPIDEROS_PAGE_ABILITIES)
			.["abilities"] = list()
			for(var/datum/action/ninja/ability/ability in actions)
				.["abilities"] += list(alist("name" = ability.get_button_name(), "ref" = "\ref[ability]"))
		if(SPIDEROS_PAGE_RESEARCH)
			.["disk"] = isnotnull(t_disk)
			.["research"] = list()
			for_no_type_check_assoc(var/decl/tech/tech_type, tech_level, stored_research)
				.["research"] += list(alist("name" = tech_type::name, "level" = tech_level, "path" = "[tech_type]"))
		if(SPIDEROS_PAGE_HIDDEN)
			.["extra"] = get_hidden_page_text()

// Returns the list of available functions. Each of their links is whatever should be sent to handle_topic().
/obj/item/clothing/suit/space/ninja/proc/get_spideros_menu()
	RETURN_TYPE(/list)

	. = list()
	var/list/pages = list(
		alist("name" = "Research Stored", "icon" = 4, "page" = SPIDEROS_PAGE_RESEARCH),
		alist("name" = "AI Status", "icon" = 13, "page" = SPIDEROS_PAGE_AI),
		alist("name" = "Shock [affecting.real_name]", "icon" = 4, "page" = null),
		alist("name" = "Activate Abilities", "icon" = 6, "page" = SPIDEROS_PAGE_ABILITIES),
		alist("name" = "Medical Screen", "icon" = 3, "page" = SPIDEROS_PAGE_MEDICAL),
		alist("name" = "Atmos Scan", "icon" = 5, "page" = SPIDEROS_PAGE_AIR),
		alist("name" = "Messenger", "icon" = 12, "page" = SPIDEROS_PAGE_MESSENGER),
		alist("name" = "Other", "icon" = 6, "page" = SPIDEROS_PAGE_MANUAL)
	)
	for_no_type_check(var/alist/entry, pages)
		var/page = entry["page"]
		if(isnull(page)) // Shocking the wearer is the only one which isn't a page.
			if(controller == NINJA_WEARER_CONTROL)
				continue
			entry["link"] = alist("shock" = 1)
		else
			if(!can_open_page(page))
				continue
			entry["link"] = alist("page" = page)
			entry["current"] = page == spideros_page
		. += list(entry)

// Returns TRUE if whoever is in control of the suit is allowed to look at the provided page.
/obj/item/clothing/suit/space/ninja/proc/can_open_page(page)
	switch(page)
		if(SPIDEROS_PAGE_AIR, SPIDEROS_PAGE_MESSENGER, SPIDEROS_PAGE_MEDICAL, SPIDEROS_PAGE_RESEARCH)
			return TRUE
		if(SPIDEROS_PAGE_MANUAL)
			return controller == NINJA_WEARER_CONTROL
		if(SPIDEROS_PAGE_AI)
			return controller == NINJA_WEARER_CONTROL && isnotnull(AI)
		if(SPIDEROS_PAGE_ABILITIES)
			return controller == NINJA_AI_CONTROL
		if(SPIDEROS_PAGE_HIDDEN)
			return controller == NINJA_AI_CONTROL || kamikaze_unlock_tracker == NINJA_KAMIKAZE_UNLOCK
	return FALSE

/obj/item/clothing/suit/space/ninja/proc/get_roman_numeral(number)
	return number > 0 ? "\Roman [number]" : "0"

/obj/item/clothing/suit/space/ninja/proc/get_air_data()
	RETURN_TYPE(/alist)

	var/turf/T = GET_TURF(affecting)
	if(isnull(T))
		return null

	var/datum/gas_mixture/environment = T.return_air()
	var/total_moles = environment.total_moles
	. = alist(
		"pressure" = round(environment.return_pressure(), 0.1),
		"temperature" = total_moles ? round(environment.temperature - T0C) : null,
		"gases" = list()
	)
	if(!total_moles)
		return
	var/decl/xgm_gas_data/gas_data = GET_DECL_INSTANCE(/decl/xgm_gas_data)
	for(var/gas_type, gas_moles in environment.gas)
		.["gases"] += list(alist("name" = gas_data.name[gas_type], "percent" = round((gas_moles / total_moles) * 100)))

// Anybody with a PDA can be messaged, unless they've turned their messenger off.
/obj/item/clothing/suit/space/ninja/proc/get_pda_data()
	RETURN_TYPE(/list)

	. = list()
	for_no_type_check(var/obj/item/pda/target_pda, GLOBL.pda_list)
		if(target_pda.owner && !target_pda.toff)
			. += list(alist("name" = target_pda.name, "ref" = "\ref[target_pda]"))

/obj/item/clothing/suit/space/ninja/proc/get_medical_data()
	RETURN_TYPE(/alist)

	. = alist(
		"fingerprints" = isnull(affecting.dna) ? null : md5(affecting.dna.uni_identity),
		"unique_identity" = affecting.dna?.unique_enzymes,
		"health" = round(affecting.health),
		"dead" = affecting.stat == DEAD,
		"nutrition" = round(affecting.nutrition),
		"oxygen" = round(affecting.getOxyLoss(), 0.1),
		"toxins" = round(affecting.getToxLoss(), 0.1),
		"burns" = round(affecting.getFireLoss(), 0.1),
		"brute" = round(affecting.getBruteLoss(), 0.1),
		"radiation" = round(affecting.radiation, 0.1),
		"celsius" = round(affecting.bodytemperature - T0C, 0.01),
		"fahrenheit" = round(affecting.bodytemperature * 1.8 - 459.67, 0.01),
		"viruses" = list(),
		"injections" = list()
	)
	for_no_type_check(var/datum/disease/virus, affecting.viruses)
		.["viruses"] += "Warning: Virus Detected. Name: [virus.name]. Type: [virus.spread]. Stage: [virus.stage]/[virus.max_stages]. Possible Cure: [virus.cure]."
	for_no_type_check(var/datum/reagent/reagent_type, reagent_list)
		if(reagent_type == /datum/reagent/radium && controller == NINJA_WEARER_CONTROL) // Radium can only be injected directly when an AI is in control.
			continue
		.["injections"] += list(alist("name" = reagent_type::name, "path" = "[reagent_type]", "left" = round(get_injections_left(reagent_type), 0.1)))

// The energy costs and icons come from the abilities themselves, so that the manual is always correct.
/obj/item/clothing/suit/space/ninja/proc/get_manual_data()
	RETURN_TYPE(/alist)

	. = alist("costs" = alist(), "icons" = alist())
	var/datum/action/ninja/button = /datum/action/ninja
	.["icons"]["blank"] = get_icon_css(button::background_icon, button::background_icon_state)
	for_no_type_check(var/datum/action/ninja/ability/ability_type, list(
		/datum/action/ninja/ability/targeted/phase_shift, /datum/action/ninja/ability/energy_blade, /datum/action/ninja/ability/em_burst,
		/datum/action/ninja/ability/energy_star, /datum/action/ninja/ability/targeted/energy_net
	))
		.["costs"][ability_type::button_icon_state] = ability_type::energy_cost
	for(var/icon_state in list(
		"voice", "vision", "stealth", "suit", "spideros",
		"phase_shift", "energy_blade", "em_burst", "energy_star", "energy_net", "adrenaline_boost", "smoke_bomb"
	))
		.["icons"][icon_state] = get_icon_css('icons/hud/ninja_action.dmi', icon_state)

//=======//SPIDEROS TOPIC//=======//

/obj/item/clothing/suit/space/ninja/can_handle_topic(mob/user)
	. = ..()
	if(!.)
		return FALSE
	if(can_use_spideros(user))
		return TRUE
	if(user == get_spideros_user())
		to_chat(user, SPAN_WARNING(user == AI ? "This function is not available at this time." : "Your suit must be worn and active to use this function."))
	return FALSE

/obj/item/clothing/suit/space/ninja/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(controller == NINJA_WEARER_CONTROL && !topic.has("chapter"))
		update_kamikaze_unlock(topic.get_num("page"))

	if(topic.has("page"))
		var/page = topic.get_num("page")
		if(can_open_page(page))
			spideros_page = page

	else if(topic.has("chapter"))
		spideros_chapter = topic.get_num("chapter") || 1

	else if(topic.has("inject"))
		inject_reagent(user, topic.get_path("inject"))

	else if(topic.has("message"))
		send_message(user, topic.get_obj("message"))

	else if(topic.has("copy_research"))
		copy_research(topic.get_path("copy_research"))

	else if(topic.has("eject_disk"))
		if(eject_item(t_disk))
			t_disk = null

	else if(topic.has("configure_pai"))
		pai?.attack_self(affecting)

	else if(topic.has("eject_pai"))
		if(eject_item(pai))
			pai = null

	else if(topic.has("unlock"))
		if(controller == NINJA_WEARER_CONTROL && can_open_page(SPIDEROS_PAGE_HIDDEN))
			unlock_kamikaze(user)

	else if(controller == NINJA_AI_CONTROL)
		if(topic.has("shock"))
			shock_wearer()
		else if(topic.has("ability"))
			var/datum/action/ninja/ability/ability = locate(topic.get_str("ability")) in actions
			if(istype(ability))
				ability.trigger_remotely(AI)

	else if(isnotnull(AI))
		if(topic.has("override_laws"))
			override_ai_laws()
		else if(topic.has("purge_ai"))
			purge_ai(user)
		else if(topic.has("wireless"))
			AI.control_disabled = !AI.control_disabled
			to_chat(AI, "AI wireless has been [AI.control_disabled ? "disabled" : "enabled"].")

//=======//SPIDEROS FUNCTIONS//=======//

// Nutriment is a special case since it's very potent.
/obj/item/clothing/suit/space/ninja/proc/get_injection_volume(reagent_type)
	return reagent_type == /datum/reagent/nutriment ? 5 : adrenaline_inject_volume

// Returns how many times the reagent can be injected, which leaves enough radium for the adrenaline boosters.
/obj/item/clothing/suit/space/ninja/proc/get_injections_left(reagent_type)
	var/amount = reagents.get_reagent_amount(reagent_type)
	if(reagent_type == /datum/reagent/radium)
		amount -= adrenaline_boosts * adrenaline_inject_volume
	return max(0, amount / get_injection_volume(reagent_type))

/obj/item/clothing/suit/space/ninja/proc/inject_reagent(mob/living/user, datum/reagent/reagent_type)
	if(!(reagent_type in reagent_list))
		return
	if(reagent_type == /datum/reagent/radium && controller == NINJA_WEARER_CONTROL)
		return
	if(!get_injections_left(reagent_type))
		to_chat(user, SPAN_WARNING("Error: the suit cannot perform this function. Out of [reagent_type::name]."))
		return

	reagents.trans_id_to(affecting, reagent_type, get_injection_volume(reagent_type))
	to_chat(user, "Injecting...")
	to_chat(affecting, "You feel a tiny prick and a sudden rush of substance in to your veins.")

// Whoever gets the message won't know who it came from, unless it's from an AI.
/obj/item/clothing/suit/space/ninja/proc/send_message(mob/living/user, obj/item/pda/target_pda)
	var/message = input(user, "Please enter untraceable message.") as text
	message = copytext(sanitize(message), 1, MAX_MESSAGE_LEN)
	if(!message || !can_use_spideros(user))
		return
	if(!istype(target_pda) || GC_DESTROYED(target_pda) || target_pda.toff) // So it doesn't freak out if the object no longer exists.
		to_chat(user, SPAN_WARNING("Error: unable to deliver message."))
		return

	target_pda.tnote += "<i><b>&larr; From [user == AI ? AI : "an unknown source"]:</b></i><br>[message]<br>"
	if(!target_pda.silent)
		playsound(target_pda.loc, 'sound/machines/twobeep.ogg', 50, 1)
		for(var/mob/hearer in hearers(3, target_pda.loc))
			hearer.show_message("[icon2html(target_pda, hearer)] *[target_pda.ttone]*")
	target_pda.cut_overlays()
	target_pda.add_overlay(image('icons/obj/items/devices/pda.dmi', "pda-r"))

/obj/item/clothing/suit/space/ninja/proc/copy_research(decl/tech/tech_type)
	if(isnull(t_disk) || !(tech_type in stored_research))
		return
	to_chat(affecting, "[tech_type::name] successfully [isnull(t_disk.stored) ? "copied" : "overwritten"] to disk.")
	t_disk.stored = tech_type
	t_disk.stored_level = stored_research[tech_type]

// Puts something from inside of the suit into the wearer's hand, or on the floor if it's full.
// Returns TRUE if it was ejected.
/obj/item/clothing/suit/space/ninja/proc/eject_item(obj/item/ejected)
	if(isnull(ejected))
		return FALSE
	if(isnull(affecting.get_active_hand()))
		affecting.put_in_hands(ejected)
		ejected.add_fingerprint(affecting)
		return TRUE

	var/turf/T = GET_TURF(src)
	if(isnull(T))
		to_chat(affecting, SPAN_WARNING("<b>ERROR</b>: Could not eject [ejected.name]."))
		return FALSE
	ejected.forceMove(T)
	return TRUE