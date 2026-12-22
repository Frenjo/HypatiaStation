/*
 * Shared Access
 *
 * Hives don't have any access to the station, but hivebots can get some by scanning IDs. Using an ID on any hivebot takes it away.
 * This follows the ID itself, so changing or destroying it also changes what the hive can use.
 * They also get the access of whatever ID an implanted person is wearing, see hivebot_implant.dm.
 */
#define ID_SCAN_TIME (3 SECONDS)

/datum/hivebot_hive
	VAR_PRIVATE/list/obj/item/card/id/shared_ids = list()

// Returns every ID that's being shared with us.
/datum/hivebot_hive/proc/get_shared_ids()
	RETURN_TYPE(/list/obj/item/card/id)

	for_no_type_check(var/obj/item/card/id/id_card, shared_ids.Copy())
		if(GC_DESTROYED(id_card))
			shared_ids.Remove(id_card)
	return shared_ids

// Returns TRUE if the access that's been shared with us is enough to use something.
/datum/hivebot_hive/proc/has_access(atom/movable/thing)
	var/list/access = list()
	for_no_type_check(var/obj/item/card/id/id_card, get_shared_ids())
		access |= id_card.get_access()
	for_no_type_check(var/obj/item/implant/hivebot/implant, implants)
		var/obj/item/card/id/id_card = implant.is_connected() ? implant.get_worn_id() : null
		if(isnotnull(id_card))
			access |= id_card.get_access()
	return thing.check_access_list(access)

/datum/hivebot_hive/proc/share_id(obj/item/card/id/id_card, mob/living/silicon/robot/hivebot/scanner)
	shared_ids |= id_card
	tell_player(SPAN_NOTICE("[scanner] has scanned [id_card.registered_name]'s ID. Your hivebots now have its access."))

/datum/hivebot_hive/proc/stop_sharing_id(obj/item/card/id/id_card, mob/user)
	shared_ids.Remove(id_card)
	to_chat(user, SPAN_NOTICE("You stop sharing your access with the hive."))
	tell_player(SPAN_WARNING("[user] has taken away the access of [id_card.registered_name]'s ID."))

/*
 * Scanning
 */
/mob/living/silicon/robot/hivebot
	var/is_scanning = FALSE

// Scans an ID that's been left lying around, or asks somebody if we can scan theirs. Returns TRUE if there was anything to scan.
/mob/living/silicon/robot/hivebot/proc/try_scan(atom/A)
	var/mob/living/carbon/person = iscarbon(A) ? A : null
	var/obj/item/card/id/id_card = get_scannable_id(A)
	if(isnull(id_card) || isnull(hivebot_hive))
		return FALSE
	if(!A.Adjacent(src))
		to_chat(src, SPAN_WARNING("You need to be next to \the [A] to scan an ID."))
		return TRUE
	if(is_scanning)
		to_chat(src, SPAN_WARNING("You're already scanning an ID."))
		return TRUE
	if(id_card in hivebot_hive.get_shared_ids())
		to_chat(src, SPAN_WARNING("The hive already has the access of [id_card.registered_name]'s ID."))
		return TRUE

	is_scanning = TRUE
	if(isnull(person) || ask_to_scan(person, id_card))
		scan_id(A, id_card)
	is_scanning = FALSE
	return TRUE

// Asks somebody if we can scan their ID. Returns TRUE if they agree.
/mob/living/silicon/robot/hivebot/proc/ask_to_scan(mob/living/carbon/person, obj/item/card/id/id_card)
	if(isnull(person.client) || person.incapacitated())
		to_chat(src, SPAN_WARNING("[person] isn't able to answer you."))
		return FALSE
	to_chat(src, SPAN_NOTICE("You ask [person] if you can scan their ID."))
	if(alert(person, "[src] wants to scan your ID. This gives all of its hive's hivebots the same access as you.", "Scan ID", "Allow", "Refuse") != "Allow")
		to_chat(src, SPAN_WARNING("[person] hasn't let you scan their ID."))
		return FALSE
	return TRUE

/mob/living/silicon/robot/hivebot/proc/scan_id(atom/A, obj/item/card/id/id_card)
	// Anything could have happened while they were answering.
	if(GC_DESTROYED(src) || GC_DESTROYED(A) || incapacitated() || !A.Adjacent(src))
		return
	visible_message(SPAN_NOTICE("[src] starts scanning [id_card.registered_name]'s ID."))
	var/finished = do_after(src, ID_SCAN_TIME, A)
	if(GC_DESTROYED(src) || isnull(hivebot_hive))
		return
	if(!finished || GC_DESTROYED(id_card) || id_card != get_scannable_id(A))
		to_chat(src, SPAN_WARNING("The scan has failed."))
		return
	hivebot_hive.share_id(id_card, src)
	if(iscarbon(A))
		to_chat(A, SPAN_NOTICE("[src] has scanned your ID. Use it on any hivebot to take your access away again."))

/mob/living/silicon/robot/hivebot/proc/get_scannable_id(atom/A)
	RETURN_TYPE(/obj/item/card/id)

	return iscarbon(A) ? get_persons_id(A) : get_loose_id(A)

// Returns the ID that somebody is holding, or otherwise the one that they're wearing.
/mob/living/silicon/robot/hivebot/proc/get_persons_id(mob/living/carbon/person)
	RETURN_TYPE(/obj/item/card/id)

	. = person.get_active_hand()?.get_id()
	if(isnull(.) && ishuman(person))
		var/mob/living/carbon/human/human = person
		. = human.get_idcard()

// Returns the ID from something that's been left lying around, including a PDA with one inside.
/mob/living/silicon/robot/hivebot/proc/get_loose_id(atom/movable/thing)
	RETURN_TYPE(/obj/item/card/id)

	return (isitem(thing) && isturf(thing.loc)) ? thing.get_id() : null

// Using an ID on any hivebot takes away the access that it gave.
/mob/living/silicon/robot/hivebot/attack_by(obj/item/I, mob/user)
	var/obj/item/card/id/id_card = I.get_id()
	if(isnull(id_card) || isnull(hivebot_hive) || stat == DEAD || user.a_intent == INTENT_HARM)
		return ..()
	if(id_card in hivebot_hive.get_shared_ids())
		hivebot_hive.stop_sharing_id(id_card, user)
	else
		to_chat(user, SPAN_WARNING("You aren't sharing your access with the hive. A hivebot has to scan your ID first."))
	return TRUE

// Returns the names of the departments that an ID can get into.
/proc/get_id_departments(obj/item/card/id/id_card)
	RETURN_TYPE(/list)

	. = list()
	var/list/access_datums = get_all_access_datums_assoc()
	for(var/access_id in id_card.get_access())
		var/decl/access/access = access_datums["[access_id]"]
		var/department = isnull(access) ? null : get_region_accesses_name(access.region)
		if(isnotnull(department))
			. |= department

#undef ID_SCAN_TIME