/atom/movable/screen/swarmer
	icon = 'icons/hud/swarmer.dmi'
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/swarmer/Click(location, control, params)
	if(!isswarmer(usr))
		return FALSE
	return TRUE

// Contact
/atom/movable/screen/swarmer/contact
	name = "Contact Swarmers"
	desc = "Sends a message to all other swarmers, should they exist."
	icon_state = "contact"
	screen_loc = UI_INVENTORY_TOGGLE

/atom/movable/screen/swarmer/contact/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE

	var/mob/living/simple/hostile/swarmer/sammy = usr
	sammy.contact_swarmers()
	return TRUE

// Lights
/atom/movable/screen/swarmer/toggle_lights
	name = "Toggle Lights"
	desc = "Toggles our inbuilt lights on or off."
	icon_state = "light"
	screen_loc = UI_BACK

/atom/movable/screen/swarmer/toggle_lights/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE

	var/mob/living/simple/hostile/swarmer/sammy = usr
	sammy.toggle_lights()
	return TRUE

// Self repair
/atom/movable/screen/swarmer/self_repair
	name = "Repair Self"
	desc = "Repairs damage to our body."
	icon_state = "self_repair"
	screen_loc = UI_STORAGE1

/atom/movable/screen/swarmer/self_repair/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE

	var/mob/living/simple/hostile/swarmer/sammy = usr
	sammy.repair_self()
	return TRUE

// Replicate
/atom/movable/screen/swarmer/replicate
	name = "Replicate"
	desc = "Creates another of our kind. (Costs 50 resources)"
	icon_state = "replicate"
	screen_loc = UI_ZONESEL

/atom/movable/screen/swarmer/replicate/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE

	var/mob/living/simple/hostile/swarmer/sammy = usr
	sammy.replicate()
	return TRUE

// Trap
/atom/movable/screen/swarmer/trap
	name = "Fabricate Trap"
	desc = "Creates a trap that will nonlethally shock any non-swarmer that attempts to cross it. (Costs 5 resources)"
	icon_state = "trap"
	screen_loc = UI_RHAND

/atom/movable/screen/swarmer/trap/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE

	var/mob/living/simple/hostile/swarmer/sammy = usr
	if(sammy.fabricate(/obj/structure/swarmer/trap, 5))
		to_chat(sammy, SPAN_INFO("We successfully fabricate a trap."))
	return TRUE

// Barricade
/atom/movable/screen/swarmer/barricade
	name = "Fabricate Barricade"
	desc = "Creates a destructible barricade that will stop any non swarmer from passing it. Also allows disabler beams to pass through. (Costs 5 resources)"
	icon_state = "barricade"
	screen_loc = UI_LHAND

/atom/movable/screen/swarmer/barricade/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE

	var/mob/living/simple/hostile/swarmer/sammy = usr
	if(sammy.fabricate(/obj/structure/swarmer/barricade, 5))
		to_chat(sammy, SPAN_INFO("We successfully fabricate a barricade."))
	return TRUE

/datum/hud/swarmer
	layout = /decl/hud_data/swarmer

/decl/hud_data/swarmer
	elements = list(
		/decl/hud_element/swarmer/contact,
		/decl/hud_element/swarmer/toggle_lights,
		/decl/hud_element/swarmer/self_repair,
		/decl/hud_element/swarmer/replicate,
		/decl/hud_element/swarmer/trap,
		/decl/hud_element/swarmer/barricade,
		/decl/hud_element/languages/swarmer,
		/decl/hud_element/notes/swarmer
	)

/decl/hud_element/swarmer
	uses_style = FALSE

/decl/hud_element/swarmer/contact
	screen_type = /atom/movable/screen/swarmer/contact

/decl/hud_element/swarmer/toggle_lights
	screen_type = /atom/movable/screen/swarmer/toggle_lights

/decl/hud_element/swarmer/self_repair
	screen_type = /atom/movable/screen/swarmer/self_repair

/decl/hud_element/swarmer/replicate
	screen_type = /atom/movable/screen/swarmer/replicate

/decl/hud_element/swarmer/trap
	screen_type = /atom/movable/screen/swarmer/trap

/decl/hud_element/swarmer/barricade
	screen_type = /atom/movable/screen/swarmer/barricade