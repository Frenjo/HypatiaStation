/*
 * Admin Topics
 *
 * Each subtype is one kind of link or button in the admin panels.
 * These are picked by /datum/admins/Topic() using the keys of the link's href.
 */
/decl/admin_topic
	// The href key which uses this.
	var/href_key = null
	// The admin rights needed to use this. Having any one of them is enough.
	var/required_rights = 0
	// If this is set, the href value has to be a reference to something of this type. It then gets passed to execute().
	var/target_type = null

// Called when the link is pressed.
/decl/admin_topic/proc/handle(mob/user, datum/admins/admin, list/href_list)
	SHOULD_NOT_OVERRIDE(TRUE)

	if(!check_rights(required_rights))
		return

	var/datum/target = null
	if(isnotnull(target_type))
		target = locate(href_list[href_key])
		if(!istype(target, target_type))
			to_chat(user, SPAN_WARNING("This can only be used on instances of type [target_type]."))
			return

	execute(user, admin, href_list, target)

// Does whatever the link is for. The target is only passed if there's a target type.
/decl/admin_topic/proc/execute(mob/user, datum/admins/admin, list/href_list, datum/target)
	return