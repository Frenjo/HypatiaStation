/*
 * Renameable
 *
 * Lets something be labelled with a pen, and says so when it's examined.
 * The name from before it was labelled is kept, so that a new label replaces the old one and a blank one removes it.
 * The parent's on_labelled() is called whenever its label changes.
 */
/datum/component/renameable
	VAR_PRIVATE/label_format		// What the name becomes, where %NAME% is the original name and %LABEL% is the label.
	VAR_PRIVATE/max_label_length

	VAR_PRIVATE/label = null
	VAR_PRIVATE/original_name = null

/datum/component/renameable/initialise(label_format = "%NAME% (%LABEL%)", max_label_length = MAX_NAME_LEN)
	. = ..()
	if(!isobj(parent_datum))
		. = FALSE
		CRASH("A renameable component was added to a non-object: [parent_datum.type]!")

	src.label_format = label_format
	src.max_label_length = max_label_length

/datum/component/renameable/get_examine_text(mob/user)
	return SPAN_INFO("It can be labelled with a pen.")

/datum/component/renameable/on_attack_by(obj/item/I, mob/user)
	if(!istype(I, /obj/item/pen) && !istype(I, /obj/item/flashlight/pen))
		return FALSE

	ask_for_label(I, user)
	return TRUE

/datum/component/renameable/proc/ask_for_label(obj/item/pen, mob/user)
	var/obj/parent = parent_datum
	var/new_label = input(user, "What would you like the label to be? Leave it blank to remove it.", "Label \the [parent]", html_decode(label)) as null | text
	if(isnull(new_label)) // They cancelled it.
		return
	if(GC_DESTROYED(src) || GC_DESTROYED(parent)) // We might have been destroyed while they were typing.
		return
	if(user.stat || user.restrained() || user.get_active_hand() != pen || !in_range(GET_TURF(parent), user))
		return

	if(length(new_label) > max_label_length)
		to_chat(user, SPAN_WARNING("The label can be at most [max_label_length] characters long."))
		return

	new_label = sanitize(new_label)
	parent.add_fingerprint(user)
	if(!length(new_label))
		if(remove_label())
			user.visible_message(
				SPAN_INFO("[user] removes the label from \the [parent]."),
				SPAN_INFO("You remove the label from \the [parent].")
			)
		return

	user.visible_message(
		SPAN_INFO("[user] labels \the [parent] as \"[new_label]\"."),
		SPAN_INFO("You label \the [parent] as \"[new_label]\".")
	)
	set_label(new_label)

// Labels the parent, which replaces any label that it already has.
/datum/component/renameable/proc/set_label(new_label)
	var/obj/parent = parent_datum
	if(isnull(label)) // This isn't saved any earlier, as some things are named after they're created.
		original_name = parent.name
	label = new_label
	parent.name = replacetext(replacetext(label_format, "%NAME%", original_name), "%LABEL%", label)
	parent.on_labelled(label)

// Returns TRUE if there was a label to remove, FALSE if not.
/datum/component/renameable/proc/remove_label()
	if(isnull(label))
		return FALSE

	var/obj/parent = parent_datum
	label = null
	parent.name = original_name
	parent.on_labelled(null)
	return TRUE