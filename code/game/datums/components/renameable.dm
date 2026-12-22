/*
 * Renameable
 *
 * Lets something be labelled with a pen, and says so when it's examined.
 * The name from before it was labelled is kept, so that a new label replaces the old one and a blank one removes it.
 * The parent's on_labelled() is called whenever its label changes.
 */
/datum/component/renameable
	VAR_PROTECTED/noun = "label"		// What to call the text that's being written.
	VAR_PRIVATE/label_format		// What the name becomes, where %NAME% is the original name and %LABEL% is the label.
	VAR_PROTECTED/max_label_length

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

	if(user.can_write())
		ask_for_label(I, user)
	return TRUE

/datum/component/renameable/proc/ask_for_label(obj/item/pen, mob/user)
	var/obj/parent = parent_datum
	var/new_label = input(user, "What would you like the [noun] to be? Leave it blank to remove it.", "[capitalize(noun)] \the [parent]", html_decode(get_label())) as null | text
	if(isnull(new_label)) // They cancelled it.
		return
	if(GC_DESTROYED(src) || GC_DESTROYED(parent)) // We might have been destroyed while they were typing.
		return
	if(user.stat || user.restrained() || user.get_active_hand() != pen || !in_range(GET_TURF(parent), user))
		return

	if(length(new_label) > max_label_length)
		to_chat(user, SPAN_WARNING("The [noun] can be at most [max_label_length] characters long."))
		return

	new_label = sanitize(new_label)
	parent.add_fingerprint(user)
	if(!length(new_label))
		if(remove_label())
			user.visible_message(
				SPAN_INFO("[user] removes the [noun] from \the [parent]."),
				SPAN_INFO("You remove the [noun] from \the [parent].")
			)
		return

	user.visible_message(
		SPAN_INFO("[user] [noun]s \the [parent] \"[new_label]\"."),
		SPAN_INFO("You [noun] \the [parent] \"[new_label]\".")
	)
	set_label(new_label)

// Returns the current label, or null if there isn't one.
/datum/component/renameable/proc/get_label()
	return label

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

/*
 * Renameable (Unfinished)
 *
 * Lets something that's still being built be given a name for when it's finished.
 * The name is kept in one of the parent's own vars, as that's also set when something is taken apart.
 */
/datum/component/renameable/unfinished
	noun = "name"

	VAR_PRIVATE/name_var // The name of the parent's var, use nameof() for this.

/datum/component/renameable/unfinished/initialise(name_var, max_label_length = MAX_NAME_LEN)
	. = ..(null, max_label_length)
	src.name_var = name_var

/datum/component/renameable/unfinished/get_examine_text(mob/user)
	return SPAN_INFO("It can be named with a pen.")

/datum/component/renameable/unfinished/get_label()
	return parent_datum.vars[name_var]

/datum/component/renameable/unfinished/set_label(new_label)
	parent_datum.vars[name_var] = new_label

// This goes back to the default name, if it has one.
/datum/component/renameable/unfinished/remove_label()
	var/default_name = initial(parent_datum.vars[name_var])
	if(parent_datum.vars[name_var] == default_name)
		return FALSE

	parent_datum.vars[name_var] = default_name
	return TRUE