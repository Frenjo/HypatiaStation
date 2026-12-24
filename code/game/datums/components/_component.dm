/datum/component
	VAR_PROTECTED/datum/parent_datum = null // The datum that this component is attached to.

/datum/component/New(list/raw_arguments)
	SHOULD_NOT_OVERRIDE(TRUE)

	. = ..()
	// This filters out the parent datum as the first argument.
	parent_datum = raw_arguments[1]
	// Then forwards the rest to initialise().
	var/result = initialise(arglist(raw_arguments.Copy(2)))
	if(!result)
		qdel(src)
		return

	// Duplicates currently aren't allowed!
	var/datum/component/existing_component = parent_datum.get_exact_component(type)
	if(isnotnull(existing_component))
		qdel(src)
		return

	LAZYADD(parent_datum.datum_components, src)

// This basically acts as New() for components.
// Returns TRUE if successful, FALSE if not.
/datum/component/proc/initialise(...)
	return TRUE

// Called when something moves onto the same turf as the parent, if the parent is an /atom/movable.
// If the parent has its own Crossed(), that has to call ..() for this to work.
/datum/component/proc/on_crossed(atom/movable/mover)
	return

// Called when somebody speaks near the parent, if the parent is an /obj.
// If the parent has its own hear_talk(), that has to call ..() for this to work.
/datum/component/proc/on_hear_talk(mob/speaker, message, decl/language/speaking)
	return

// Called when somebody uses an item on the parent, if the parent is an /atom.
// If the parent has its own attack_by(), that has to call ..() for this to work.
// Returns TRUE if the interaction was handled, FALSE if not.
/datum/component/proc/on_attack_by(obj/item/I, mob/user)
	return FALSE

// Called when somebody examines the parent, if the parent is an /atom.
// Returns a line to show after everything else, or null.
/datum/component/proc/get_examine_text(mob/user)
	return null

/datum/component/Destroy()
	// Ensures that components remove themselves from their parents when Destroy()'d.
	if(isnotnull(parent_datum))
		LAZYREMOVE(parent_datum.datum_components, src)
		parent_datum = null
	return ..()