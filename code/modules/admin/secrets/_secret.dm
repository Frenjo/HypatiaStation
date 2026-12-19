/*
 * Admin Secrets
 *
 * Each direct subtype is a section of the secrets panel, and everything below those is a button.
 * Buttons can share a line by being subtypes of another secret, which gives the line its name.
 * Everything is shown in the order that it's defined in, and rights are passed down from the sections.
 *
 * Anything with subtypes can't be used as a secret itself, so variations should be next to each other and not subtypes.
 */
/decl/hierarchy/admin_secret
	name = "Admin Secrets"
	sort_children = FALSE

	// The text of this secret's button, if it's different from the name.
	var/button_text = null
	// Any extra text to show after the button.
	var/note = null

	// Whether this is left out of the panel.
	var/hidden = FALSE

	// The admin rights needed to use this, or to see this section.
	var/rights = 0
	// The code for this in the "admin_secrets_fun_used" statistics, if it's recorded there.
	var/feedback_code = null
	// Set this if execute() calls record_feedback() itself.
	var/manual_feedback = FALSE
	// Whether using this is logged.
	var/log_use = TRUE
	// Whether everyone gets told when this is used.
	var/announce = FALSE

/decl/hierarchy/admin_secret/proc/get_button_text()
	return isnotnull(button_text) ? button_text : name

// Returns the HTML for this section of the panel.
/decl/hierarchy/admin_secret/proc/get_section(datum/admins/admin)
	. = "<b>[name]</b><br>"
	for_no_type_check(var/decl/hierarchy/admin_secret/secret, children)
		if(!secret.hidden)
			. += "[secret.get_line(admin)]<br>"
	. += "<hr>"

// Returns the HTML for this secret's line in its section, which can have several buttons on it.
/decl/hierarchy/admin_secret/proc/get_line(datum/admins/admin)
	if(!is_category())
		return get_button(admin)

	var/list/buttons = list()
	for_no_type_check(var/decl/hierarchy/admin_secret/secret, children)
		if(!secret.hidden)
			buttons.Add(secret.get_button(admin))
	return "[name]: [jointext(buttons, " | ")]"

// Returns the HTML for this secret's button, along with its note.
/decl/hierarchy/admin_secret/proc/get_button(datum/admins/admin)
	. = "<a href='byond://?src=\ref[admin];admin_secret=[type]'>[get_button_text()]</a>"
	if(isnotnull(note))
		. += " [note]"

// Called when the button is pressed.
/decl/hierarchy/admin_secret/proc/activate(mob/user, datum/admins/admin)
	SHOULD_NOT_OVERRIDE(TRUE)

	if(is_category())
		return
	if(!check_rights(rights))
		return
	if(!can_activate(user))
		return

	if(!manual_feedback)
		record_feedback()
	if(!execute(user, admin))
		return

	if(isnull(user))
		return
	if(log_use)
		log_admin("[key_name(user)] used secret [name]")
	if(announce)
		to_world("<B>A secret has been activated by [user.key]!</B>")

/decl/hierarchy/admin_secret/proc/record_feedback()
	if(isnull(feedback_code))
		return

	feedback_inc("admin_secrets_fun_used", 1)
	feedback_add_details("admin_secrets_fun_used", feedback_code)

// Returns TRUE if this can currently be used. This should tell the user why if it can't.
/decl/hierarchy/admin_secret/proc/can_activate(mob/user)
	return TRUE

// Does whatever the secret is for. Returns FALSE if it was cancelled or if it shouldn't be logged as used.
/decl/hierarchy/admin_secret/proc/execute(mob/user, datum/admins/admin)
	return FALSE

/*
 * Sections
 *
 * These are all defined here so that they stay in this order.
 */
/decl/hierarchy/admin_secret/info
	name = "Admin Secrets"
	rights = R_ADMIN

/decl/hierarchy/admin_secret/event
	name = "'Random' Events"
	rights = R_FUN

/decl/hierarchy/admin_secret/fun
	name = "Fun Secrets"
	rights = R_FUN

/decl/hierarchy/admin_secret/shuttle
	name = "Shuttle Secrets"
	rights = R_FUN

/decl/hierarchy/admin_secret/server
	name = "Server Secrets"
	rights = R_SERVER

/decl/hierarchy/admin_secret/security
	name = "Security Level Elevated"
	rights = R_DEBUG
	log_use = FALSE

/decl/hierarchy/admin_secret/coder
	name = "Coder Secrets"
	rights = R_DEBUG
	log_use = FALSE