/*
 * Hivebot Orders
 *
 * What a mainframe can tell its summoned hivebots to do. Its player clicks on them to pick them, then on something else to open a radial
 * menu there, which has whichever orders make sense for it.
 */
#define PICKED_OUTLINE_COLOUR "#412e7c" // The main colour of the mainframe's sprite.

/decl/hivebot_order
	var/name
	var/icon = null // Our picture in the radial menu.
	var/icon_state = null
	var/icon_offset = 0

	var/needs_target = TRUE // Whether this is about whatever our player clicked on.
	var/can_chase = FALSE // Whether hivebots with this go after anybody who attacks the hive nearby, instead of only fighting whoever's beside them.
	var/travel_distance = 0 // How close hivebots walk to our target.
	var/stay_distance = 0 // How far they can be from it before they walk back.

	var/list/replies = list() // What hivebots can say when they're given this, see hivebot_replies.dm.

// Returns TRUE if a hive can give this.
/decl/hivebot_order/proc/is_offered(datum/hivebot_hive/hivebot_hive)
	return TRUE

// Returns TRUE if this makes sense for whatever our player clicked on, which is a turf unless it's somebody or something of the hive's.
/decl/hivebot_order/proc/can_target(datum/hivebot_hive/hivebot_hive, atom/target)
	return !isturf(target) || isopenturf(target)

/decl/hivebot_order/proc/get_menu_image()
	RETURN_TYPE(/image)

	var/image/picture = image(icon, icon_state = icon_state)
	picture.pixel_y = icon_offset
	return picture

// Returns FALSE if a hivebot has to stop following this, such as when its target's gone.
/decl/hivebot_order/proc/is_still_valid(mob/living/simple/hostile/hivebot/summoned/hivebot)
	return !needs_target || (isnotnull(hivebot.order_target) && !GC_DESTROYED(hivebot.order_target))

// Returns TRUE if a hivebot is able to do this.
/decl/hivebot_order/proc/can_give_to(mob/living/simple/hostile/hivebot/summoned/hivebot)
	return TRUE

// Called every couple of seconds while a hivebot isn't fighting.
/decl/hivebot_order/proc/carry_out(mob/living/simple/hostile/hivebot/summoned/hivebot)
	if(is_done(hivebot))
		hivebot.path.Cut()
		hivebot.is_stuck = FALSE
	else
		hivebot.travel_to(GET_TURF(hivebot.order_target), travel_distance)

// Returns TRUE if a hivebot is already where it should be.
/decl/hivebot_order/proc/is_done(mob/living/simple/hostile/hivebot/summoned/hivebot)
	if(!needs_target)
		return TRUE
	var/turf/place = GET_TURF(hivebot.order_target)
	return place?.z == hivebot.z && get_dist(hivebot, place) <= stay_distance && (!stay_distance || can_see(hivebot, place, stay_distance))

// Called when somebody's standing in a hivebot's way.
/decl/hivebot_order/proc/on_blocked(mob/living/simple/hostile/hivebot/summoned/hivebot)
	return

// Returns whoever a hivebot's been told to attack, or null if there's nobody.
/decl/hivebot_order/proc/get_ordered_enemy(mob/living/simple/hostile/hivebot/summoned/hivebot)
	return null

/decl/hivebot_order/proc/get_ui_status(mob/living/simple/hostile/hivebot/summoned/hivebot)
	return name

// Returns the name of our target for the mainframe's window.
/decl/hivebot_order/proc/get_target_name(atom/target)
	var/obj/machinery/hivebot/structure = target
	if(istype(structure))
		return structure.get_label()
	var/mob/living/simple/hostile/hivebot/summoned/hivebot = target
	if(istype(hivebot))
		return hivebot.get_label()
	return get_title_text(replacetext(target.name, "hivebot ", ""))

/decl/hivebot_order/move
	name = "Move"
	icon = 'icons/hud/screen1.dmi'
	icon_state = "arrow"
	icon_offset = -10

	replies = list(
		"Moving.",
		"Route: calculated.",
		"Destination: set.",
		"Position: changing.",
		"Relocating."
	)

/decl/hivebot_order/move/can_target(datum/hivebot_hive/hivebot_hive, atom/target)
	return isopenturf(target)

// Being nearly there is close enough if the others have filled in around its place.
/decl/hivebot_order/move/on_blocked(mob/living/simple/hostile/hivebot/summoned/hivebot)
	if(isnull(hivebot.enemy) && get_dist(hivebot, hivebot.order_target) <= 2)
		hivebot.order_target = hivebot.loc

/decl/hivebot_order/move/get_ui_status(mob/living/simple/hostile/hivebot/summoned/hivebot)
	return is_done(hivebot) ? "Waiting" : "Moving"

/decl/hivebot_order/guard
	name = "Guard"
	icon = 'icons/obj/weapons/shields.dmi'
	icon_state = "riot"

	can_chase = TRUE
	travel_distance = 1
	stay_distance = 2

	replies = list(
		"Guarding.",
		"Perimeter: set.",
		"Area: assigned.",
		"Sensors: active.",
		"Movement: monitored."
	)

/decl/hivebot_order/guard/get_ui_status(mob/living/simple/hostile/hivebot/summoned/hivebot)
	return isturf(hivebot.order_target) ? "Guarding" : "Guarding [get_target_name(hivebot.order_target)]"

/decl/hivebot_order/follow
	name = "Follow"
	icon = 'icons/obj/items/clothing/shoes.dmi'
	icon_state = "boots"

	can_chase = TRUE
	travel_distance = 1
	stay_distance = 2

	replies = list(
		"Following.",
		"Leader: assigned.",
		"Distance: maintained.",
		"Tracking: active.",
		"Route: shared."
	)

/decl/hivebot_order/follow/can_target(datum/hivebot_hive/hivebot_hive, atom/target)
	return (isliving(target) || ismecha(target)) && !istype(target, /mob/living/silicon/hivebot_mainframe) // Mainframes don't go anywhere.

/decl/hivebot_order/follow/get_ui_status(mob/living/simple/hostile/hivebot/summoned/hivebot)
	return "Following [get_target_name(hivebot.order_target)]"

// Only hostile hives can give this. Peaceful ones can only fight back.
/decl/hivebot_order/attack
	name = "Attack"
	icon = 'icons/effects/Targeted.dmi'
	icon_state = "locked"

	travel_distance = 1
	stay_distance = 1

	replies = list(
		"Obstruction: identified.",
		"Removing obstruction.",
		"Target: assigned.",
		"Clearance: started.",
		"Obstruction: logged."
	)

/decl/hivebot_order/attack/is_offered(datum/hivebot_hive/hivebot_hive)
	return hivebot_hive?.is_hostile

/decl/hivebot_order/attack/can_target(datum/hivebot_hive/hivebot_hive, atom/target)
	var/obj/mecha/mecha = target
	var/mob/living/victim = istype(mecha) ? mecha.occupant : target
	return istype(victim) && victim.stat == CONSCIOUS && hivebot_hive.is_outsider(victim)

// They stop once whoever they're attacking has fallen.
/decl/hivebot_order/attack/is_still_valid(mob/living/simple/hostile/hivebot/summoned/hivebot)
	return ..() && is_offered(hivebot.hivebot_hive) && can_target(hivebot.hivebot_hive, hivebot.order_target)

/decl/hivebot_order/attack/get_ordered_enemy(mob/living/simple/hostile/hivebot/summoned/hivebot)
	return hivebot.can_attack(hivebot.order_target) && isturf(hivebot.order_target.loc) ? hivebot.order_target : null

/decl/hivebot_order/attack/get_ui_status(mob/living/simple/hostile/hivebot/summoned/hivebot)
	return "Attacking [get_target_name(hivebot.order_target)]"

/decl/hivebot_order/hold
	name = "Hold"
	icon = 'icons/hud/screen1.dmi'
	icon_state = "no_walk0"

	needs_target = FALSE

	replies = list(
		"Holding.",
		"Position: fixed.",
		"Movement: disabled.",
		"Standby: active.",
		"Route: cleared."
	)

/decl/hivebot_order/hold/get_ui_status(mob/living/simple/hostile/hivebot/summoned/hivebot)
	return "Waiting"

/*
 * Picking hivebots
 */
/mob/living/silicon/hivebot_mainframe
	var/list/mob/living/simple/hostile/hivebot/summoned/picked_summoned = list()
	var/datum/radial_menu/hivebot_order/order_menu = null // The menu that's open at the moment.

	var/list/image/pick_images = list() // The outlines around whichever hivebots are picked.
	var/client/pick_viewer = null // Whoever can see them, as our player might have left since.

/mob/living/silicon/hivebot_mainframe/proc/toggle_picked(mob/living/simple/hostile/hivebot/summoned/hivebot)
	picked_summoned ^= hivebot
	update_picked_summoned()

// Returns every summoned hivebot that's on our player's screen, but isn't picked.
/mob/living/silicon/hivebot_mainframe/proc/get_unpicked_in_view()
	RETURN_TYPE(/list/mob/living/simple/hostile/hivebot/summoned)

	. = list()
	var/turf/centre = GET_TURF(client?.eye || src)
	for_no_type_check(var/mob/living/simple/hostile/hivebot/summoned/hivebot, hivebot_hive.summoned - picked_summoned)
		if(hivebot.z == centre?.z && get_dist(hivebot, centre) <= world.view)
			. += hivebot

// Shows our player which hivebots are picked.
/mob/living/silicon/hivebot_mainframe/proc/update_picked_summoned()
	clear_pick_images()
	if(isnotnull(client))
		for_no_type_check(var/mob/living/simple/hostile/hivebot/summoned/hivebot, picked_summoned)
			pick_images.Add(hivebot.get_outline(PICKED_OUTLINE_COLOUR))
		pick_viewer = client
		pick_viewer.images.Add(pick_images)

// Returns an outline which follows our shape, even when we turn around. It's only seen by clients that it's given to.
/mob/living/simple/hostile/hivebot/summoned/proc/get_outline(colour)
	RETURN_TYPE(/image)

	render_target = "\ref[src]"
	appearance_flags |= KEEP_TOGETHER // Our eyes and tools are part of our shape.
	var/image/outline = image(loc = src)
	outline.render_source = render_target
	outline.plane = UNLIT_EFFECTS_PLANE
	outline.mouse_opacity = FALSE
	outline.appearance_flags |= KEEP_APART // We'd be part of the shape that we're outlining otherwise.
	outline.filters = list(
		filter(type = "outline", size = 1, color = colour),
		filter(type = "alpha", render_source = render_target, flags = MASK_INVERSE) // This leaves us out, so that we aren't drawn twice.
	)
	return outline

/mob/living/silicon/hivebot_mainframe/proc/clear_pick_images()
	pick_viewer?.images.Remove(pick_images)
	pick_viewer = null
	pick_images.Cut()

/*
 * Giving orders
 */
// Everything that can be in the menu, clockwise from the top. Hold is only for clicking on a hivebot that's picked.
/mob/living/silicon/hivebot_mainframe/var/static/list/order_types = list(
	/decl/hivebot_order/hold,
	/decl/hivebot_order/move,
	/decl/hivebot_order/follow,
	/decl/hivebot_order/attack,
	/decl/hivebot_order/guard,
	/decl/hivebot_order/mine
)

/mob/living/silicon/hivebot_mainframe/proc/can_give_orders()
	return !incapacitated() && length(picked_summoned)

// Opens a menu on whatever our player clicked on. This closes the last one, even if there's nothing to put in the new one.
/mob/living/silicon/hivebot_mainframe/proc/open_order_menu(atom/clicked)
	set waitfor = FALSE

	order_menu = null
	var/atom/order_target = get_order_target(clicked)
	var/list/choices = get_order_choices(order_target)
	if(!length(choices))
		return

	var/datum/radial_menu/hivebot_order/menu = new /datum/radial_menu/hivebot_order()
	order_menu = menu
	var/choice = menu.ask(src, order_target, choices)
	if(order_menu == menu)
		order_menu = null
	qdel(menu)
	if(isnotnull(choice))
		use_order_choice(order_target, choice)

// Returns whatever an order would be about. Anything that's just lying around counts as the floor below it.
/mob/living/silicon/hivebot_mainframe/proc/get_order_target(atom/clicked)
	RETURN_TYPE(/atom)

	if(isliving(clicked) || ismecha(clicked) || istype(clicked, /obj/machinery/hivebot))
		return clicked
	return GET_TURF(clicked)

// Returns the name of everything in the menu for something, and their pictures.
/mob/living/silicon/hivebot_mainframe/proc/get_order_choices(atom/order_target)
	RETURN_TYPE(/list)

	. = list()
	if(GC_DESTROYED(order_target))
		return
	var/is_picked = (order_target in picked_summoned)
	for(var/order_type in order_types)
		var/decl/hivebot_order/order = GET_DECL_INSTANCE(order_type)
		if(order.needs_target != is_picked && order.is_offered(hivebot_hive) && order.can_target(hivebot_hive, order_target))
			.[order.name] = order.get_menu_image()
	if(!is_picked)
		return

	if(length(get_unpicked_in_view()))
		.["Pick All"] = get_pick_image(TRUE, TRUE)
	else if(length(picked_summoned) > 1)
		.["Unpick All"] = get_pick_image(FALSE, TRUE)
	.["Unpick"] = get_pick_image(FALSE, FALSE)

// Returns a picture of a hivebot, which is turned on and has an outline if this is for picking them. There's another behind it if it's for all of them.
/mob/living/silicon/hivebot_mainframe/proc/get_pick_image(is_picking, is_for_all)
	RETURN_TYPE(/image)

	var/image/picture = image('icons/mob/silicon/hivebot.dmi', icon_state = "basic")
	if(is_picking)
		picture.overlays.Add("eyes-basic", "tools-basic")
	if(is_for_all)
		var/image/other = image(picture)
		other.color = "#737373"
		other.pixel_x = -10
		other.pixel_y = 7
		picture.underlays.Add(other)
		picture.pixel_x = 4
		picture.pixel_y = -3
	if(is_picking)
		picture.appearance_flags |= KEEP_TOGETHER // The outline goes around both of them.
		picture.filters = filter(type = "outline", size = 1, color = PICKED_OUTLINE_COLOUR)
	return picture

// Does whatever our player chose from the menu, as long as it still makes sense. They could have had it open for a while.
/mob/living/silicon/hivebot_mainframe/proc/use_order_choice(atom/order_target, choice)
	if(!can_give_orders() || !(choice in get_order_choices(order_target)))
		return
	switch(choice)
		if("Pick All")
			picked_summoned |= get_unpicked_in_view()
			update_picked_summoned()
			var/mob/living/simple/hostile/hivebot/summoned/speaker = pick(picked_summoned)
			speaker.answer_pick()
		if("Unpick All")
			picked_summoned = list()
			update_picked_summoned()
		if("Unpick")
			toggle_picked(order_target)
		else
			for(var/order_type in order_types)
				var/decl/hivebot_order/order = GET_DECL_INSTANCE(order_type)
				if(order.name == choice)
					give_order(order, order.needs_target ? order_target : null)
					return

// Closes if our player clicks on something else, or can't give orders any more.
/datum/radial_menu/hivebot_order/can_stay_open(mob/user)
	var/mob/living/silicon/hivebot_mainframe/mainframe = user
	return istype(mainframe) && mainframe.order_menu == src && mainframe.can_give_orders() && !GC_DESTROYED(anchor)

// Gives an order to every hivebot that's picked and in range. One of them answers for all of them.
/mob/living/silicon/hivebot_mainframe/proc/give_order(decl/hivebot_order/order, atom/order_target = null)
	var/list/turf/places = null
	if(isopenturf(order_target)) // They'd all try to stand in the same place otherwise.
		places = get_places_around(order_target, length(picked_summoned))
	var/given = 0
	var/list/mob/living/simple/hostile/hivebot/summoned/speakers = list()
	for_no_type_check(var/mob/living/simple/hostile/hivebot/summoned/hivebot, picked_summoned)
		if(hivebot == order_target || !hivebot_hive.is_in_range(hivebot) || !order.can_give_to(hivebot))
			continue
		given++
		hivebot.give_order(order, length(places) >= given ? places[given] : order_target)
		if(hivebot.can_act())
			speakers.Add(hivebot)
	if(!given)
		to_chat(src, SPAN_WARNING("None of them can follow that order."))
		return
	if(istype(order, /decl/hivebot_order/attack))
		log_attack("[key_name(src)] ordered [given] summoned hivebot\s to attack [ismob(order_target) ? key_name(order_target) : order_target].")
	if(!length(speakers)) // They'll follow it once they're able to.
		to_chat(src, SPAN_INFO("You order [given] hivebot\s to [lowertext(order.name)]."))
		return
	var/mob/living/simple/hostile/hivebot/summoned/speaker = pick(speakers)
	speaker.answer_order(order)

// Returns some free turfs, starting with a turf itself and then whichever ones are closest to it.
/mob/living/silicon/hivebot_mainframe/proc/get_places_around(turf/centre, amount)
	RETURN_TYPE(/list/turf)

	. = list(centre)
	for(var/distance in 1 to 2)
		for(var/turf/open/place in orange(distance, centre))
			if(length(.) >= amount)
				return
			if(get_dist(centre, place) == distance && !place.density && !TurfBlockedNonWindow(place) && can_see(centre, place, distance))
				. += place

#undef PICKED_OUTLINE_COLOUR