/*
 * Hivebot Radar
 *
 * Picks up anybody outside of the hive who moves near it, and warns the mainframe when they first turn up. It can't tell who they are.
 * The mainframe can also anchor its camera here to see the ground behind rock and walls, with a blip on everybody that it's picked up.
 */
#define RADAR_MOVEMENT_TIME (5 SECONDS) // How long somebody has to stay still for to stop being picked up.
#define RADAR_MEMORY_TIME (1 MINUTE) // How long somebody has to be gone for before we warn about them again.
#define RADAR_WARNING_COOLDOWN (30 SECONDS)
#define RADAR_VIEW_RANGE 7 // Blips further away than this are shown at the edge of the mainframe's view.

/decl/hivebot_blueprint/radar
	structure_type = /obj/machinery/hivebot/radar
	description = "Warns us when somebody moves nearby, even behind rock. We can keep our camera there to see through walls, with a blip on whoever's moving."

	kit_cost = alist(/decl/material/steel = 20 MATERIAL_SHEETS, /decl/material/glass = 10 MATERIAL_SHEETS, /decl/material/silver = 2 MATERIAL_SHEETS)
	required_system = /decl/hivebot_system/expansion

/obj/machinery/hivebot/radar
	name = "hivebot radar"
	desc = "A large metal dome, with a green light sweeping around it. It's looking for something."
	icon_state = "def_radar"

	part_types = list(/obj/item/stock_part/scanning_module)

	var/detection_range = 30
	var/list/atom/movable/contacts = list() // Everybody that we picked up in our last scan.
	var/alist/last_detected = alist() // When we last picked each of them up.
	var/list/unreported_directions = list() // Where anybody new is, until we can warn about them.
	var/next_warning_time = 0
	var/was_online = FALSE

/obj/machinery/hivebot/radar/Destroy()
	contacts.Cut()
	last_detected = alist()
	var/mob/living/silicon/hivebot_mainframe/mainframe = hivebot_hive?.mainframe
	. = ..()
	if(mainframe?.anchored_radar == src)
		mainframe.anchor_to_radar(null)
	mainframe?.update_action_buttons()

/obj/machinery/hivebot/radar/refresh_parts()
	. = ..()
	var/static/list/range_by_rating = list(30, 35, 40, 45)
	detection_range = get_value_by_rating(/obj/item/stock_part/scanning_module, range_by_rating)

/obj/machinery/hivebot/radar/update_icon()
	icon_state = is_working() ? "def_radar" : "def_radar-off"

/obj/machinery/hivebot/radar/get_part_effect(part_type, rating)
	return "Picks up movement within [detection_range] tiles"

/obj/machinery/hivebot/radar/process()
	..()
	scan()

/obj/machinery/hivebot/radar/get_ui_data(mob/living/silicon/hivebot_mainframe/mainframe)
	. = ..()
	.["radar"] = TRUE
	.["online"] = can_scan()
	.["viewed"] = mainframe.get_camera_radar() == src

/*
 * Detecting
 */
// Returns TRUE if we're working and our mainframe can reach us.
/obj/machinery/hivebot/radar/proc/can_scan()
	return is_working() && hivebot_hive?.is_in_range(src)

/obj/machinery/hivebot/radar/proc/scan()
	contacts.Cut()
	var/is_online = can_scan()
	if(is_online)
		for(var/mob/living/target in GLOBL.living_mob_list)
			if(can_detect(target) && !is_small_animal(target) && target.get_trinary_hive() != hivebot_hive)
				contacts.Add(target)
		for_no_type_check(var/obj/mecha/mecha, GLOBL.mechas_list)
			if(can_detect(mecha) && mecha.occupant?.get_trinary_hive() != hivebot_hive)
				contacts.Add(mecha)
	remember_contacts()
	warn_of_contacts()
	var/mob/living/silicon/hivebot_mainframe/mainframe = hivebot_hive?.mainframe
	if(is_online == was_online)
		mainframe?.update_radar_view()
		return
	was_online = is_online
	mainframe?.check_viewed_thing() // Its camera might need to come here, or go back.
	mainframe?.update_action_buttons()

// Returns TRUE if something is close enough, out in the open and has moved recently.
/obj/machinery/hivebot/radar/proc/can_detect(atom/movable/target)
	var/turf/place = target.loc
	if(!isturf(place) || place.z != z || get_dist(src, place) > detection_range)
		return FALSE
	return world.time - target.l_move_time <= RADAR_MOVEMENT_TIME

// Mice and the like aren't worth a warning, unless they're dangerous.
/obj/machinery/hivebot/radar/proc/is_small_animal(mob/living/target)
	return istype(target, /mob/living/simple) && !istype(target, /mob/living/simple/hostile) && (target.pass_flags & PASS_FLAG_TABLE)

// Notes where anybody new is, and forgets anybody who's been gone for long enough.
/obj/machinery/hivebot/radar/proc/remember_contacts()
	var/alist/remembered = alist()
	for(var/atom/movable/contact, detected_time in last_detected)
		if(!GC_DESTROYED(contact) && world.time - detected_time < RADAR_MEMORY_TIME)
			remembered[contact] = detected_time
	for_no_type_check(var/atom/movable/contact, contacts)
		if(isnull(remembered[contact]))
			unreported_directions |= get_direction_text(contact)
		remembered[contact] = world.time
	last_detected = remembered

/obj/machinery/hivebot/radar/proc/warn_of_contacts()
	if(!length(unreported_directions) || world.time < next_warning_time)
		return
	hivebot_hive?.tell_player(SPAN_WARNING("Your [lowertext(get_label())] has picked up movement to the [english_list(unreported_directions)]."))
	unreported_directions.Cut()
	next_warning_time = world.time + RADAR_WARNING_COOLDOWN

// Returns which way something is from us, such as "north-west".
/obj/machinery/hivebot/radar/proc/get_direction_text(atom/target)
	var/x_offset = target.x - x
	var/y_offset = target.y - y
	var/list/words = list()
	if(y_offset && abs(y_offset) * 2 >= abs(x_offset))
		words.Add(y_offset > 0 ? "north" : "south")
	if(x_offset && abs(x_offset) * 2 >= abs(y_offset))
		words.Add(x_offset > 0 ? "east" : "west")
	return jointext(words, "-")

/*
 * Viewing
 */
// Returns a blip for somebody that we've picked up, or null if they've gone since. It's fainter at the edge of the view if they're further away.
/obj/machinery/hivebot/radar/proc/get_blip(atom/movable/contact)
	RETURN_TYPE(/image)

	var/turf/place = contact.loc
	if(!isturf(place) || place.z != z)
		return null
	var/distance = get_dist(src, place)
	if(distance > RADAR_VIEW_RANGE)
		var/scale = RADAR_VIEW_RANGE / distance
		place = locate(x + round((place.x - x) * scale, 1), y + round((place.y - y) * scale, 1), z)
	var/image/blip = image('icons/mob/silicon/hivebot.dmi', place, "radar_blip")
	blip.plane = UNLIT_EFFECTS_PLANE
	if(distance > RADAR_VIEW_RANGE)
		blip.alpha = 130
	return blip

/mob/living/silicon/hivebot_mainframe
	var/obj/machinery/hivebot/radar/anchored_radar = null // Where our camera belongs, or null if it's with us. It's only there while the radar's working.
	var/list/image/radar_blips = list()
	var/client/blip_viewer = null // Whoever can see our blips, as our player might have left since.

// Moves our camera to a radar, where it stays until it's moved back. If it's null then our camera comes back to us.
/mob/living/silicon/hivebot_mainframe/proc/anchor_to_radar(obj/machinery/hivebot/radar/radar)
	anchored_radar = radar
	view_thing(null)
	update_action_buttons()

// Asks our player which radar they want their camera to be at, if there's more than one.
/mob/living/silicon/hivebot_mainframe/proc/select_radar()
	var/list/obj/machinery/hivebot/radars = hivebot_hive.get_online_structures(/obj/machinery/hivebot/radar)
	var/obj/machinery/hivebot/radar/radar = hivebot_hive.ask_for_structure(src, radars, "Which radar do you want to jump to?")
	if(radar?.can_scan())
		anchor_to_radar(radar)

// Returns the radar that our camera's at, or null if it isn't at one.
/mob/living/silicon/hivebot_mainframe/proc/get_camera_radar()
	RETURN_TYPE(/obj/machinery/hivebot/radar)

	return anchored_radar?.can_scan() ? anchored_radar : null

// Returns a radar that's working and that our mainframe can reach, or null if there isn't one.
/datum/hivebot_hive/proc/get_online_radar()
	RETURN_TYPE(/obj/machinery/hivebot/radar)

	for(var/obj/machinery/hivebot/radar/radar in structures)
		if(radar.can_scan())
			return radar
	return null

// Lets us see through walls while our camera's at our radar, and moves its blips.
/mob/living/silicon/hivebot_mainframe/proc/update_radar_view()
	clear_radar_blips()
	var/obj/machinery/hivebot/radar/radar = isnull(viewed_thing) ? get_camera_radar() : null
	if(isnull(radar))
		sight &= ~SEE_TURFS
		see_invisible = initial(see_invisible)
		return

	sight |= SEE_TURFS
	see_invisible = SEE_INVISIBLE_MINIMUM // This shows the ground in the dark, in the same way as a mesonic scanner.
	if(isnull(client))
		return
	for_no_type_check(var/atom/movable/contact, radar.contacts)
		var/image/blip = radar.get_blip(contact)
		if(isnotnull(blip))
			radar_blips.Add(blip)
	blip_viewer = client
	blip_viewer.images.Add(radar_blips)

/mob/living/silicon/hivebot_mainframe/proc/clear_radar_blips()
	blip_viewer?.images.Remove(radar_blips)
	blip_viewer = null
	radar_blips.Cut()

// The button which moves our camera to the radar, or back to us.
/datum/action/jump_to_radar
	name = "Jump to Radar"
	check_flags = ACTION_CHECK_CONSCIOUS
	button_icon = 'icons/hud/silicon_action.dmi'
	button_icon_state = "hivebot_radar_jump"

/datum/action/jump_to_radar/get_problem()
	var/mob/living/silicon/hivebot_mainframe/mainframe = owner
	return isnull(mainframe.hivebot_hive?.get_online_radar()) ? "You don't have a working radar." : null

/datum/action/jump_to_radar/trigger()
	. = ..()
	if(!.)
		return
	var/mob/living/silicon/hivebot_mainframe/mainframe = owner
	if(is_at_radar())
		mainframe.anchor_to_radar(null)
	else
		mainframe.select_radar()

/datum/action/jump_to_radar/get_button_name()
	return is_at_radar() ? "Return to Mainframe" : name

/datum/action/jump_to_radar/update_button()
	button_icon_state = is_at_radar() ? "hivebot_radar_return" : "hivebot_radar_jump"
	. = ..()

/datum/action/jump_to_radar/proc/is_at_radar()
	var/mob/living/silicon/hivebot_mainframe/mainframe = owner
	return isnotnull(mainframe?.get_camera_radar())

#undef RADAR_MOVEMENT_TIME
#undef RADAR_MEMORY_TIME
#undef RADAR_WARNING_COOLDOWN
#undef RADAR_VIEW_RANGE