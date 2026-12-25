 // This file contains all Nano procs/definitions for external classes/objects

 // Associative list of lists of /datum/nanoui UIs opened on this object, indexed by ui_key.
/datum/var/tmp/alist/open_uis = null
// Used by the NanoUI Process (/datum/process/nanoui) to track UIs opened by this mob.
/mob/var/list/datum/nanoui/opened_uis = list()

 /**
  * Called when a Nano UI window is closed
  * This is how Nano handles closed windows
  * It must be a verb so that it can be called using winset
  *
  * @return nothing
  */
/client/verb/nanoclose(uiref as text)
	set hidden = TRUE	// hide this verb from the user's panel
	set name = "nanoclose"

	var/datum/nanoui/ui = locate(uiref)

	if(istype(ui))
		ui.close()

		if(isnotnull(ui.ref))
			var/href = "close=1"
			src.Topic(href, params2list(href), ui.ref)	// this will direct to the atom's Topic() proc via client.Topic()
		else if(ui.on_close_logic)
			// no atomref specified (or not found)
			// so just reset the user mob's machine var
			if(src?.mob)
				src.mob.unset_machine()

 /**
  * The ui_interact proc is used to open and update Nano UIs
  * If ui_interact is not used then the UI will not update correctly
  * ui_interact is currently defined for /datum
  *
  * @param user /mob The mob who is interacting with this ui
  * @param ui_key string A string key to use for this ui. Allows for multiple unique uis on one obj/mob (defaut value "main")
  * @param ui /datum/nanoui This parameter is passed by the nanoui process() proc when updating an open ui
  *
  * @return nothing
  */
/datum/proc/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null)
	return

 /**
  * Lets an object decide how usable its Nano UIs are for conscious users who are close enough to it.
  * Datums which aren't objects or mobs don't have any other checks, so nobody can use their Nano UIs unless this is overridden.
  * This should be overridden if the normal checks don't work, for instance if the user is inside of the object.
  *
  * @param user /mob The mob who is interacting with the ui
  *
  * @return one of the STATUS_* defines, or null to use the normal checks
  */
/datum/proc/get_nanoui_status(mob/user)
	return null

// Returns the data for one of the window's bars, which show a percentage unless they're given some text. The amount goes on the right.
/proc/get_ui_bar(label, percent, text = null, amount = null, bar_class = null)
	RETURN_TYPE(/alist)

	percent = clamp(round(percent), 0, 100)
	if(isnull(bar_class))
		bar_class = percent > 60 ? "good" : (percent > 25 ? "average" : "bad")
	text ||= "[percent]%"
	if(isnotnull(amount))
		text += "<span class='exoAmount'>[amount]</span>"
	return alist(
		"label" = label,
		"percent" = percent,
		"text" = text,
		"bar_class" = bar_class
	)