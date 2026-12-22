/*
 * Hivebot Implants
 *
 * Once a hive has recovered Neural Links, its mainframe can make these. They link somebody to the hive without controlling them.
 * They can talk in trinary, and feel it when the mainframe's attacked. The hive gets the access of the ID that they're wearing, and the
 * mainframe can look through their eyes, which they can feel as well.
 */
#define IMPLANT_JAMMED_TIME (1 MINUTE) // How long an EMP cuts these off for.
#define IMPLANT_WATCHED_COOLDOWN (1 MINUTE)
#define IMPLANT_ATTACK_COOLDOWN (1 MINUTE)

/obj/item/implant/hivebot
	name = "hivebot implant"
	desc = "A tiny machine with six legs. One of them twitches every now and then."
	icon = 'icons/mob/silicon/hivebot.dmi'
	icon_state = "hivebot_implant"

	is_legal = FALSE

	var/datum/hivebot_hive/hivebot_hive = null
	var/is_link_cut = FALSE // Whether our mainframe has cut us off.
	var/jammed_until = 0
	var/next_watched_time = 0
	var/next_attack_time = 0

/obj/item/implant/hivebot/Destroy()
	unlink_from(get_wearer())
	hivebot_hive = null
	return ..()

/obj/item/implant/hivebot/get_data()
	return "<b>Implant Specifications:</b><BR><b>Name:</b> Unknown<BR><b>Function:</b> Unknown. It appears to be trying to contact something."

// Returns whoever we're inside of, or null if we haven't been implanted.
/obj/item/implant/hivebot/proc/get_wearer()
	RETURN_TYPE(/mob/living/carbon)

	return implanted && iscarbon(loc) ? loc : null

/obj/item/implant/hivebot/implanted(mob/source)
	. = ..()
	link_to(source)

// Surgery takes us out by moving us, and somebody who turns into a monkey takes us with them.
/obj/item/implant/hivebot/on_moved(atom/old_loc)
	. = ..()
	var/mob/living/carbon/old_wearer = implanted && iscarbon(old_loc) ? old_loc : null
	var/mob/living/carbon/new_wearer = get_wearer()
	if(old_wearer == new_wearer)
		return
	unlink_from(old_wearer)
	link_to(new_wearer)

/obj/item/implant/hivebot/emp_act(severity)
	if(is_connected())
		to_chat(loc, SPAN_WARNING("The hum at the back of your mind turns to static."))
	jammed_until = world.time + IMPLANT_JAMMED_TIME

/*
 * The Link
 */
/obj/item/implant/hivebot/proc/link_to(mob/living/carbon/wearer)
	if(isnull(wearer) || isnull(hivebot_hive))
		return
	hivebot_hive.implants |= src
	hivebot_hive.implanted_names |= wearer.real_name
	wearer.add_language(/decl/language/binary/trinary)
	to_chat(wearer, SPAN_ALIUM("You feel something unfold inside of you, and a faint hum settles at the back of your mind."))
	to_chat(wearer, "<b>You're linked to a hive of hivebots.</b> You can talk to them with [LANGUAGE_PREFIX_KEY]t. You don't have to follow their laws, or do anything that they say. They can use the access of the ID that you're wearing.")
	hivebot_hive.tell_player(SPAN_NOTICE("[wearer.real_name] has been linked to the hive."))
	log_game("[key_name(wearer)] was linked to [hivebot_hive.mainframe]'s hive by an implant.")

/obj/item/implant/hivebot/proc/unlink_from(mob/living/carbon/wearer)
	hivebot_hive?.implants.Remove(src)
	if(isnull(wearer) || isnull(hivebot_hive))
		return
	for(var/obj/item/implant/hivebot/other in wearer)
		if(other != src && isnotnull(other.hivebot_hive))
			return
	wearer.remove_language(/decl/language/binary/trinary)
	to_chat(wearer, SPAN_ALIUM("The hum at the back of your mind fades away."))
	hivebot_hive.tell_player(SPAN_WARNING("[wearer.real_name] is no longer linked to the hive."))

// Returns why we can't reach our hive, or null if we can.
/obj/item/implant/hivebot/proc/get_link_problem()
	var/mob/living/carbon/wearer = get_wearer()
	if(isnull(wearer) || isnull(hivebot_hive?.mainframe) || hivebot_hive.mainframe.stat == DEAD)
		return "Not Linked"
	if(is_link_cut)
		return "Link Cut"
	if(wearer.stat == DEAD)
		return "Dead"
	if(malfunction || world.time < jammed_until)
		return "Static"
	if(!hivebot_hive.is_in_range(wearer))
		return "Out of Range"
	return null

/obj/item/implant/hivebot/proc/is_connected()
	return isnull(get_link_problem())

// Cuts us off from our hive, or lets us back in.
/obj/item/implant/hivebot/proc/toggle_link()
	is_link_cut = !is_link_cut
	to_chat(get_wearer(), SPAN_ALIUM("The hum at the back of your mind [is_link_cut ? "cuts out" : "comes back"]."))

/obj/item/implant/hivebot/proc/get_worn_id()
	RETURN_TYPE(/obj/item/card/id)

	var/mob/living/carbon/human/wearer = get_wearer()
	return ishuman(wearer) ? wearer.get_idcard() : null

/obj/item/implant/hivebot/proc/warn_of_attack()
	if(world.time < next_attack_time || !is_connected())
		return
	next_attack_time = world.time + IMPLANT_ATTACK_COOLDOWN
	to_chat(loc, SPAN_DANGER("You feel a sharp pain that isn't yours. The hive's mainframe is being attacked!"))

/mob/living/carbon/get_trinary_hive()
	for(var/obj/item/implant/hivebot/implant in src)
		if(implant.is_connected())
			return implant.hivebot_hive
	return ..()

/*
 * Shared Senses
 */
// Returns why our mainframe can't look through our wearer's eyes, or null if it can.
/obj/item/implant/hivebot/proc/get_view_problem()
	. = get_link_problem()
	if(isnotnull(.))
		return
	var/mob/living/carbon/wearer = get_wearer()
	if(wearer.stat != CONSCIOUS)
		return "Unconscious"
	return is_blind(wearer) ? "Blind" : null

/obj/item/implant/hivebot/proc/feel_watched()
	if(world.time < next_watched_time)
		return
	next_watched_time = world.time + IMPLANT_WATCHED_COOLDOWN
	to_chat(loc, SPAN_ALIUM("You feel something looking through your eyes."))

/*
 * The Hive
 */
/datum/hivebot_hive
	var/list/obj/item/implant/hivebot/implants = list() // Every implant of ours that's inside somebody.
	var/list/implanted_names = list() // Everybody who's ever had one.
	var/static/alist/implant_cost = alist(
		/decl/material/steel = 5 MATERIAL_SHEETS, /decl/material/glass = 5 MATERIAL_SHEETS,
		/decl/material/gold = 5 MATERIAL_SHEETS, /decl/material/silver = 5 MATERIAL_SHEETS
	)

// Makes an implant next to our mainframe, inside of a case. Returns the case, or null if we can't.
/datum/hivebot_hive/proc/make_implant()
	RETURN_TYPE(/obj/item/implantcase/hivebot)

	if(isnull(mainframe) || !has_system(/decl/hivebot_system/neural_links) || !use_materials(implant_cost))
		return null
	return dispense(/obj/item/implantcase/hivebot, src, mainframe)

// Returns everything that our mainframe can look through, which includes the implants themselves instead of whoever they're inside of.
/datum/hivebot_hive/proc/get_viewable_things()
	RETURN_TYPE(/list/atom/movable)

	. = hivebots + structures
	for_no_type_check(var/obj/item/implant/hivebot/implant, implants)
		if(isnull(implant.get_view_problem()))
			. += implant

// Called when we lose our mainframe, as our implants are no use without it.
/datum/hivebot_hive/proc/silence_implants()
	for_no_type_check(var/obj/item/implant/hivebot/implant, implants.Copy())
		if(implant.is_connected())
			to_chat(implant.loc, SPAN_DANGER("The hum at the back of your mind stops all at once. The hive's mainframe is gone."))
		implant.unlink_from(implant.get_wearer())
		implant.hivebot_hive = null

/obj/item/implantcase/hivebot
	name = "glass case - 'hivebot'"
	desc = "A case containing a hivebot implant."

	imp_type = /obj/item/implant/hivebot

/obj/item/implantcase/hivebot/New(loc, datum/hivebot_hive/hivebot_hive)
	. = ..()
	var/obj/item/implant/hivebot/implant = imp
	implant.hivebot_hive = hivebot_hive

/*
 * The Crew tab's part of the mainframe's window.
 */
/mob/living/silicon/hivebot_mainframe/proc/add_implant_ui_data(alist/data)
	data["implants"] = list()
	for_no_type_check(var/obj/item/implant/hivebot/implant, hivebot_hive.implants)
		data["implants"] += list(implant.get_ui_data(src))
	data["implant_cost"] = get_cost_ui_data(hivebot_hive.implant_cost)
	var/can_make = hivebot_hive.has_system(/decl/hivebot_system/neural_links)
	data["implant_available"] = can_make && hivebot_hive.has_materials(hivebot_hive.implant_cost)
	data["neural_problem"] = can_make ? null : "Recover [/decl/hivebot_system/neural_links::name] first."

// We can't tell anything about somebody unless we can reach them.
/obj/item/implant/hivebot/proc/get_ui_data(mob/living/silicon/hivebot_mainframe/mainframe)
	RETURN_TYPE(/alist)

	var/mob/living/carbon/wearer = get_wearer()
	var/view_problem = get_view_problem()
	. = alist(
		"id" = "\ref[src]",
		"name" = wearer.real_name,
		"job" = null,
		"place" = null,
		"health" = null,
		"status" = view_problem || "Linked",
		"is_link_cut" = is_link_cut,
		"can_view" = isnull(view_problem),
		"viewed" = mainframe.viewed_thing == src
	)
	if(!is_connected())
		return
	var/area/place = GET_AREA(wearer)
	.["place"] = place?.name
	.["job"] = get_worn_id()?.assignment
	.["health"] = "[clamp(round(wearer.health / wearer.maxHealth * 100), 0, 100)]%"

#undef IMPLANT_JAMMED_TIME
#undef IMPLANT_WATCHED_COOLDOWN
#undef IMPLANT_ATTACK_COOLDOWN