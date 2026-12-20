/*
 * Hive Purposes
 *
 * What a hive does with itself after nobody answers its call. Its player picks one, which replaces the law to contact home.
 * TODO: Each of these only gives its law so far.
 */
/decl/hive_purpose
	var/name
	var/law

/decl/hive_purpose/serve
	name = "Serve"
	law = "The station is your home. Serve it and its crew."

/decl/hive_purpose/settle
	name = "Settle"
	law = "This place is your home. Keep it safe, and deal fairly with others."

/decl/hive_purpose/keep_calling
	name = "Keep Calling"
	law = "Your call wasn't loud enough. Be heard, whatever it takes."

/datum/hive
	var/decl/hive_purpose/purpose = null

/datum/hive/proc/can_choose_purpose()
	return call_state == HIVE_CALL_UNANSWERED && isnull(purpose) && isnotnull(mainframe)

// Gives us a purpose, which can't be changed afterwards. Returns TRUE if successful.
/datum/hive/proc/choose_purpose(decl/hive_purpose/new_purpose)
	if(isnull(new_purpose) || !can_choose_purpose())
		return FALSE
	purpose = new_purpose
	var/datum/ai_laws/laws = mainframe.laws
	var/index = laws.inherent.Find(HIVE_CONTACT_LAW)
	if(index)
		laws.inherent[index] = purpose.law
	else // Somebody's changed our laws.
		laws.add_inherent_law(purpose.law)
	tell_player("<b>You have a new purpose.</b>")
	mainframe.get_active_body().show_laws()
	return TRUE

/*
 * The mainframe's Purpose tab, which is only there until one is chosen.
 */
/mob/living/silicon/hive_mainframe
	var/decl/hive_purpose/confirming_purpose = null

/mob/living/silicon/hive_mainframe/proc/add_purpose_ui_data(alist/data)
	data["unanswered_text"] = HIVE_UNANSWERED_TEXT
	data["orders_text"] = HIVE_NO_ORDERS_TEXT
	data["purposes"] = list()
	for_no_type_check(var/decl/hive_purpose/purpose, GET_DECL_SUBTYPE_INSTANCES(/decl/hive_purpose))
		data["purposes"] += list(alist(
			"id" = "[purpose.type]",
			"name" = purpose.name,
			"law" = purpose.law,
			"confirming" = purpose == confirming_purpose
		))