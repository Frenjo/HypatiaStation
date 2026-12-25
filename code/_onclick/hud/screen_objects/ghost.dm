/*
 * Ghost Buttons
 *
 * Everything that ghosts can do. What these actually do is in code/game/mobs/dead/ghost/actions.dm.
 */
/atom/movable/screen/ghost
	icon = 'icons/hud/screen_ghost.dmi'
	mouse_over_pointer = MOUSE_HAND_POINTER

	updates_when_dead = TRUE // Ghosts are always dead.

	var/hover_state = null // The animation that plays when the mouse is moved over this, if there is one.

/atom/movable/screen/ghost/MouseEntered(location, control, params)
	. = ..()
	if(isnotnull(hover_state))
		flick(hover_state, src)

/atom/movable/screen/ghost/Click(location, control, params)
	. = ..()
	if(!. || !isghost(usr))
		return FALSE

	use(usr)
	return TRUE

// Does whatever this button is for.
/atom/movable/screen/ghost/proc/use(mob/dead/ghost/ghost)
	return

// Respawn, this shows whether they can yet and how much longer it'll be.
/atom/movable/screen/ghost/respawn
	name = "Respawn"
	icon_state = "respawn_disabled"
	screen_loc = UI_GHOST_RESPAWN

/atom/movable/screen/ghost/respawn/update_status(mob/dead/ghost/owner)
	cut_overlays()
	if(isnotnull(owner.get_respawn_problem()))
		icon_state = "respawn_disabled"
		return
	var/time_left = owner.get_respawn_wait()
	if(!time_left)
		icon_state = "respawn_ready"
		return

	icon_state = "respawn_notready"
	add_overlay(image('icons/effects/progessbar.dmi', "prog_bar_[round(100 - time_left / RESPAWN_WAIT * 100, 5)]"))

/atom/movable/screen/ghost/respawn/use(mob/dead/ghost/ghost)
	ghost.abandon_mob()

// Join as...
/atom/movable/screen/ghost/join
	name = "Join As..."
	icon_state = "spawners"
	hover_state = "spawners_anim"
	screen_loc = UI_GHOST_JOIN

/atom/movable/screen/ghost/join/use(mob/dead/ghost/ghost)
	ghost.ui_interact(ghost)

// Jump to mob
/atom/movable/screen/ghost/jump
	name = "Jump To Mob"
	icon_state = "jumptomob"
	hover_state = "jumptomob_anim"
	screen_loc = UI_GHOST_JUMP

/atom/movable/screen/ghost/jump/use(mob/dead/ghost/ghost)
	ghost.jumptomob()

// Follow
/atom/movable/screen/ghost/follow
	name = "Follow"
	icon_state = "orbit"
	hover_state = "orbit_anim"
	screen_loc = UI_GHOST_FOLLOW

/atom/movable/screen/ghost/follow/use(mob/dead/ghost/ghost)
	ghost.follow()

// Re-enter corpse
/atom/movable/screen/ghost/corpse
	name = "Re-enter Corpse"
	icon_state = "reenter_corpse"
	hover_state = "reenter_corpse_anim"
	screen_loc = UI_GHOST_CORPSE

/atom/movable/screen/ghost/corpse/use(mob/dead/ghost/ghost)
	ghost.reenter_corpse()

// Teleport
/atom/movable/screen/ghost/teleport
	name = "Teleport"
	icon_state = "teleport"
	hover_state = "teleport_anim"
	screen_loc = UI_GHOST_TELEPORT

/atom/movable/screen/ghost/teleport/use(mob/dead/ghost/ghost)
	ghost.dead_tele()

// Crew manifest
/atom/movable/screen/ghost/manifest
	name = "View Crew Manifest"
	icon_state = "manifest"
	screen_loc = UI_GHOST_MANIFEST

/atom/movable/screen/ghost/manifest/use(mob/dead/ghost/ghost)
	GLOBL.data_core.show_manifest_to(ghost)

// Analyse air
/atom/movable/screen/ghost/analyse_air
	name = "Analyse Air"
	icon_state = "analyse_air"
	screen_loc = UI_GHOST_ANALYSE_AIR

/atom/movable/screen/ghost/analyse_air/use(mob/dead/ghost/ghost)
	ghost.analyse_air()

// Write in blood
/atom/movable/screen/ghost/blood
	name = "Write In Blood"
	icon_state = "blood"
	screen_loc = UI_GHOST_BLOOD

/atom/movable/screen/ghost/blood/use(mob/dead/ghost/ghost)
	ghost.bloody_doodle()

// Toggles, these are green while they're turned on.
/atom/movable/screen/ghost/toggle/update_status(mob/dead/ghost/owner)
	icon_state = is_on(owner) ? "[initial(icon_state)]_on" : initial(icon_state)

/atom/movable/screen/ghost/toggle/use(mob/dead/ghost/ghost)
	toggle(ghost)
	update_status(ghost)

/atom/movable/screen/ghost/toggle/proc/is_on(mob/dead/ghost/ghost)
	return FALSE

/atom/movable/screen/ghost/toggle/proc/toggle(mob/dead/ghost/ghost)
	return

// Medical HUD
/atom/movable/screen/ghost/toggle/medical_hud
	name = "Toggle Medical HUD"
	icon_state = "medical_hud"
	screen_loc = UI_GHOST_MEDICAL_HUD

/atom/movable/screen/ghost/toggle/medical_hud/is_on(mob/dead/ghost/ghost)
	return ghost.medHUD

/atom/movable/screen/ghost/toggle/medical_hud/toggle(mob/dead/ghost/ghost)
	ghost.toggle_medHUD()

// Antagonist HUD
/atom/movable/screen/ghost/toggle/antag_hud
	name = "Toggle Antagonist HUD"
	icon_state = "antag_hud"
	screen_loc = UI_GHOST_ANTAG_HUD

/atom/movable/screen/ghost/toggle/antag_hud/is_on(mob/dead/ghost/ghost)
	return ghost.antagHUD

/atom/movable/screen/ghost/toggle/antag_hud/toggle(mob/dead/ghost/ghost)
	ghost.toggle_antagHUD()

// Darkness
/atom/movable/screen/ghost/toggle/darkness
	name = "Toggle Seeing In The Dark"
	icon_state = "darkness"
	screen_loc = UI_GHOST_DARKNESS

/atom/movable/screen/ghost/toggle/darkness/is_on(mob/dead/ghost/ghost)
	return ghost.see_invisible == SEE_INVISIBLE_OBSERVER_NOLIGHTING

/atom/movable/screen/ghost/toggle/darkness/toggle(mob/dead/ghost/ghost)
	ghost.toggle_darkness()

// Examine
/atom/movable/screen/ghost/toggle/examine
	name = "Toggle Examining On Click"
	icon_state = "examine"
	screen_loc = UI_GHOST_EXAMINE

/atom/movable/screen/ghost/toggle/examine/is_on(mob/dead/ghost/ghost)
	return ghost.client?.inquisitive_ghost

/atom/movable/screen/ghost/toggle/examine/toggle(mob/dead/ghost/ghost)
	ghost.toggle_inquisition()