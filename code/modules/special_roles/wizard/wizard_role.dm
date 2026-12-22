/decl/special_role/wizard
	name = "Wizard"

	role_type = SPECIAL_ROLE_WIZARD
	ban_name = "wizard"
	role_flag = BE_WIZARD

	report_name = "wizards/witches"
	report_objectives = TRUE
	feedback_name = "wizard"

	antag_hud_icon_state = "hudwizard"
	ninja_hud_icon_state = "hudwizard"

	panel_order = 4
	can_give_in_panel = TRUE
	objectives_label = "Randomize Wizard"

	create_order = 6
	create_label = "Make Wizard"
	create_log_name = "a wizard"
	create_amount = 1
	create_prompt = "Do you wish to be considered for the position of Space Wizard Foundation 'diplomat'?"

	keeps_job = FALSE

/decl/special_role/wizard/can_start_round()
	if(load_den())
		return TRUE

	message_admins(SPAN_DANGER("A starting location for the wizard could not be found, please report this bug!"))
	return FALSE

/decl/special_role/wizard/setup(mob/living/carbon/human/wizard)
	. = ..()
	if(!load_den())
		wizard.forceMove(pick(GLOBL.latejoin))
		to_chat(wizard, "HOT INSERTION, GO GO GO!")
	else
		wizard.forceMove(pick(GLOBL.wizardstart))

	equip_wizard(wizard)
	name_wizard(wizard)
	if(!CONFIG_GET(/decl/configuration_entry/objectives_disabled))
		forge_wizard_objectives(wizard)
	greet_wizard(wizard)

/decl/special_role/wizard/on_removal(datum/mind/wizard)
	. = ..()
	wizard.current?.spellremove()

/decl/special_role/wizard/is_alive(datum/mind/wizard)
	return iscarbon(wizard.current) && ..()

/decl/special_role/wizard/can_succeed(datum/mind/wizard)
	return ..() && isnotnull(wizard.current) && wizard.current.stat != DEAD

/decl/special_role/wizard/declare_result()
	if(!length(current_antagonists) || is_anybody_alive())
		return

	feedback_set_details("round_end_result", "loss - wizard killed")
	to_world(SPAN_DANGER("<FONT size = 3>The wizard[length(current_antagonists) > 1 ? "s" : ""] has been killed by the crew! The Space Wizards Federation has been taught a lesson they will not soon forget!</FONT>"))

// Loads the wizard's den the first time that somebody needs it, returning whether there's anywhere in it for them to start.
/decl/special_role/wizard/proc/load_den()
	if(!length(GLOBL.wizardstart))
		var/datum/map_template/base/wizard_den/den = new /datum/map_template/base/wizard_den()
		den.load_on_new_level()
	return length(GLOBL.wizardstart) > 0

/decl/special_role/wizard/proc/equip_wizard(mob/living/carbon/human/wizard)
	if(!istype(wizard))
		return

	// So zards properly get their items when they are admin-made.
	qdel(wizard.wear_suit)
	qdel(wizard.head)
	qdel(wizard.shoes)
	qdel(wizard.r_hand)
	qdel(wizard.r_pocket)
	qdel(wizard.l_pocket)

	wizard.equip_outfit(/decl/hierarchy/outfit/wizard)
	wizard.update_icons()

	for(var/obj/item/spellbook/S in wizard.contents)
		S.op = 0

/decl/special_role/wizard/proc/name_wizard(mob/living/carbon/human/wizard)
	set waitfor = FALSE

	// Allows the wizard to choose a custom name or go with a random one.
	var/wizard_name_first = pick(GLOBL.wizard_first)
	var/wizard_name_second = pick(GLOBL.wizard_second)
	var/randomname = "[wizard_name_first] [wizard_name_second]"
	var/newname = copytext(sanitize(input(wizard, "You are the Space Wizard. Would you like to change your name to something else?", "Name change", randomname) as null | text), 1, MAX_NAME_LEN)
	if(!newname)
		newname = randomname

	wizard.real_name = newname
	wizard.name = newname
	if(isnotnull(wizard.mind))
		wizard.mind.name = newname

/decl/special_role/wizard/proc/forge_wizard_objectives(mob/living/carbon/human/wizard)
	var/datum/mind/wizard_mind = wizard.mind
	switch(rand(1, 100))
		if(1 to 30)
			add_targeted_objective(wizard_mind, /datum/objective/assassinate)
			add_unique_objective(wizard_mind, /datum/objective/escape)

		if(31 to 60)
			add_targeted_objective(wizard_mind, /datum/objective/steal)
			add_unique_objective(wizard_mind, /datum/objective/escape)

		if(61 to 100)
			add_targeted_objective(wizard_mind, /datum/objective/assassinate)
			add_targeted_objective(wizard_mind, /datum/objective/steal)
			add_unique_objective(wizard_mind, /datum/objective/survive)

		else
			add_unique_objective(wizard_mind, /datum/objective/hijack)

/decl/special_role/wizard/proc/greet_wizard(mob/living/carbon/human/wizard)
	to_chat(wizard, SPAN_DANGER("<font size=3>You are the Space Wizard!</font>"))
	to_chat(wizard, "You will find a list of available spells in your spell book. Choose your magic arsenal carefully.")
	to_chat(wizard, "In your pockets you will find a teleport scroll. Use it as needed.")
	wizard.mind.store_memory("<B>Remember:</B> do not forget to prepare your spells.")
	to_chat(wizard, "<B>The Space Wizards Federation has given you the following tasks:</B>")
	show_objectives(wizard)

/*
 * Admin Panel
 */
/decl/special_role/wizard/get_panel_tools(datum/mind/wizard)
	return list(
		list(get_antagonist_panel_button("Undress", alist("common" = "undress")), get_panel_button("Dress Up", "dressup")),
		list(get_panel_button("To Lair", "lair")),
		list(get_panel_button("Let Choose Name", "name"))
	)

/decl/special_role/wizard/handle_panel_action(datum/mind/wizard, mob/user, action)
	var/mob/living/body = wizard.current
	switch(action)
		if("lair")
			if(!load_den())
				to_chat(user, SPAN_WARNING("The lair couldn't be loaded!"))
				return
			body.forceMove(pick(GLOBL.wizardstart))
		if("dressup")
			equip_wizard(body)
		if("name")
			name_wizard(body)
		else
			..()

/decl/special_role/wizard/forge_objectives_by_admin(datum/mind/wizard)
	forge_wizard_objectives(wizard.current)